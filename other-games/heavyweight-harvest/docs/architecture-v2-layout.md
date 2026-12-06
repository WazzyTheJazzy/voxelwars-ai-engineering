# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2, the layout pass before the Drop 5 build: the layout plan (report 192) | Studio: not provided (no Studio call made; the live game is v586, universe 10770294697, place 94361761899405) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/192-roblox-architect-layout.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md with GM decisions 1-26 and the rebase reports/v2/185. It was named in the prompt's reading list; the prompt had no separate Architecture line. It sits on drop4-1, drop4, drop3, v2 and v1. | Task: TYPE B, a major content area: the fair grounds' layout: the play area, its edge, the game spaces, the paths and the fate of every piece of clutter. The live game is Giant Pumpkin Weigh-Off, universe 10770294697, place 94361761899405, live v586.
Task type: B | Genre: the live game (cozy giant-pumpkin growing; a fair). It is not a new genre. | Kits: T-Interactive/kits/README.md (none expected here) | Content label target: Minimal
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: online (rowatcher.com/charts live chart and web search, 2026-10-20), on top of the Drop 1-5 checks
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 882 (hard limit 1200; actual before this cycle 827)

## How to read this document

- **What it is.** This is the layout plan for the fair grounds. It covers:
  - the play area and its edge;
  - what happens to every class of clutter;
  - one rule (open or closed) for every place;
  - the five game spaces;
  - the path network;
  - the part budget, the build pieces and the proofs.
- **What it touches.** The world only. No script, remote, Balance row, schema field, product or UI changes.
  - The sections Service Architecture, Data Flow, Config, Player Data, Monetization and UI Brief say "unchanged".
  - For those, architecture-v2-drop5.md plus rebase 185 stay the source.
- **Why TYPE B is a full document.** The World Layout below is the full, updated layout of the grounds, as one source of truth. It wins wherever it disagrees with:
  - the World Layout, Part Budget and Timeline of architecture-v2-drop5.md;
  - the drafted pieces of report 187 (with 187b-187d).
- **Coordinates.** Units are studs.
  - x runs east and z runs south, so north is −z, as on report 191's maps. y is up.
  - Terrain ground is y 0; the walk floors' tops are y 1.
  - A **band** is the footprint of a boundary run: its x range by its z range.
  - The **inner face** is the run's face toward the play area.
- **Numbers.**
  - Report 191's numbers are measured, and I use them as they are.
  - My own numbers come from the d5-02 parts dump, d3-12-terrain.luau, d3-plan.json and the drafts.
  - Items marked UNVERIFIED are listed in Risk Areas and are measured by the world-builder before the piece that relies on them.

**The nine asks, answered in one screen**

| Ask | Decision |
|---|---|
| 1. Edge | One tall laid hedgerow, 8 studs high, rings everything the games and places need. It runs as 20 straight runs, 2,690 studs long, on flat ground and never on a hill face. An invisible cap above it (y 6-40) stops a player who jumps off another player's head. The road is closed by a tall gate at x −364, at the end of a poplar lane. The ±600 walls stay as an unreachable backstop. The enclosed area is 212,198 sq studs (14.8 % of today's). |
| 2. Clutter | All 131 long green blocks get a fate, listed by class. 13 near hedges and 2 garden pieces are removed. 4 field hedges become solid, re-skinned field edges. The 4 patch strips become 6-wide solid strips. The 4 corn rows move into the South corn field as crop rows. The Middle ring stays backdrop, with 2 segments clipped and 3 removed. |
| 3. Closed places | Every place is honestly open, except Plots 7-8: Aiden chooses, and I recommend open. All of X1-X18 are closed or opened on purpose. |
| 4. Game spaces | Each game has a footprint, a watch ground of 10 studs or more, an approach and a clear camera. Guess the Weight moves 13 studs east and 2 north. The other four stay, and their neighbours move. |
| 5. Paths | 19 main routes, each 8 studs wide or more, with no jump, no squeeze and nothing walk-through on them. Times run from 2.2 s to 25 s. Plots 7-8 move 6 studs west, so the farm lane is 12 wide (10 at its mouth). The Kite steps become 8 wide with top landings, so the trail agent can walk them. |
| 6. Budget | Today's Map is 827. The drafts' stages A+B come to 869. This plan reaches 882: the edge adds 41 and the clutter gives back 28. The Map line rises from 880 to 900, and Map plus client-local is 1,190, still under 1,200. |
| 7. Build | 9 new atomic pieces (A21-A29), edits to 13 drafted pieces, and A12 dropped. Recommended packaging: the layout as Drop 5's stage A, behind a hard layout gate before any stage B piece. |
| 8. Proofs | A reach check (0 ways out), the main routes walked by an agent sized to each path's width, 5 clear frames and the Kite trail agent, all written as the walkthrough. |
| 9. Board | The plan view is specified for the experience-designer, with 6 views and 3 before/after pairs. |

## Core Concept

The fair grounds get one edge you can see and believe: a tall autumn hedgerow round the fair, the farm, the fields and the windmill hill, with the country lane ending at a tall closed gate.
- Inside the edge, every long green block either bounds a field or is gone.
- Every game has room to stand and watch.
- Every place is a short, smooth walk: no jump, no squeeze, nothing walk-through in the way.

**The genre lens.** Players explore this cozy fair between tends and weigh-offs. Today that exploring ends at an invisible wall 37 s out, half-way up a hill. After this pass it ends at a hedge a real fair would have, 10-25 s out. Every game (Drop 5) sits in a space built for it before the content goes in, which is what Aiden asked for.

## Originality Check

Live chart, 2026-10-20 (rowatcher), current players:

| # | Game | Players |
|---|---|---|
| 1 | Steal An Egg | 791K |
| 2 | Murder Mystery 2 | 682K |
| 3 | Steal a Brainrot | 541K |
| 4 | Brookhaven | 313K |
| 5 | Adopt Me! | 154K |
| 9 | 99 Nights in the Forest | 118K |
| 19 | Huss Valley | 52K |

No farming, garden or fair game is in the top 20. Grow a Garden, the 2025 record holder, has left it. This pass changes no loop and no metadata; it changes the place structure, so that column is the one checked.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Grow a Garden (2025 record, out of today's top 20) | Buy seeds, plant, harvest, sell, on a street of plots with the shops at its ends | Giant pumpkins weighed on a fair stage every 10 minutes, ribbons, a season race. This pass adds no loop | Unchanged title, description and icon ("Giant Pumpkin Weigh-Off"; no "garden" in the title) | A hedged fairground: a green ringed by two rows of patches, then districts, a farm, harvest fields, a windmill hill and one poplar lane. Not a plot street |
| Steal An Egg (#1, 791K) | Raid other players' bases set in rows | No stealing, no PvP | — | No base rows; one shared fair |
| 99 Nights in the Forest (118K) | Survival in a forest bounded by night and fog | No threat; Minimal label | — | A daylight fair whose edge is a hedge you can see, not darkness |
| Brookhaven (313K) | Free role-play in a town whose roads run to the map's edge | Goal-driven growing and games | — | Its one road ends at a closed gate inside a visible boundary |
| Huss Valley (52K) | A chase game in a folk valley | No chase | — | A fair and farm, not a valley arena |

Verdict: PASS. The loop and metadata are unchanged, and the new place structure (a fairground ringed by a hedge, with one lane) reads as none of the listed hits.

## Content Label

Minimal, unchanged. What we will not put in (questionnaire-tied):
- no blood or violence: the edge is a hedge and a gate, nothing hurts;
- no fear: no dark woods, no fog wall, the edge is in daylight;
- no gambling look;
- no romance;
- no crude humour;
- no free-form text or drawing: no sign carries player text, and the lane gate carries no words;
- no rewarded media feed.

PolicyService descriptors Aiden declares: none (unchanged).

## Kit Composition

Base: none (kits/README.md offers only petsim, which does not fit a farm world). Reused: nothing. Rewritten: nothing. Hazards honoured: the kit-hazard list is untouched by a world-only pass:
- one ProcessReceipt;
- no custom chat;
- no unauthorised audio, and this pass adds no Sound;
- the store name is unchanged.

## Retention Design

- **First 60 s (bounce):** unchanged. You arrive in your patch, plot 1 glows, the host waves. No boundary piece is in an arrival frame, because every run is 100 or more studs from every SpawnCameraMark and outside its frame.
- **Visible progress every 30 s:** unchanged (Drops 1-5).
- **D1 return reason:** unchanged (Drop 5: the daily card, the ducklings, the mystery pumpkin).
- **Weekly live-ops slot:** unchanged (Friday 16:00 UTC).
- **What the layout changes:**
  - A wandering player meets a believable edge in 10-25 s instead of an invisible wall at 37 s.
  - Every place a player is led to is reachable without a jump, which matters most on a phone.
  - The "is this broken?" moments go: walk-through hedges, gates beside open gaps, invisible stops on hill faces.

## Core Loop

Unchanged: buy, plant, grow, water, weigh, the weigh-off, the Prize season, and Drop 5's games. The layout serves the walks between those steps and adds no step.

## Service Architecture

Unchanged: rebase 185's 69 scripts (65 with S1 and S2 cut). This pass adds no script and changes none. The proof chunks below are Studio-only repo tools, like d5-73, and never ship.

### Scripts Detail
No game script is created or modified. The world chunks that change are listed under Script Modifications.

## Data Flow

Unchanged: 15 RemoteEvents, as in the Drop 5 blueprint and the rebase. This pass adds no remote and no server-to-client push.

## Config (Balance)

No new or changed key. The keys this plan relies on are read only:

| Key | Type | Default | Read by | Why it matters here |
|---|---|---|---|---|
| Cart.FadeSeconds | number | 0.5 | SeedCart | The cart fades in at Waypoint01 (−344, 0, 38), 18 studs inside the lane gate |
| Cart.ApproachSeconds | number | 60 | SeedCart | The cart route keeps its 301 studs, so its speed is unchanged |

Content tables: none changed.

## Player Data

Unchanged. Saves are v4 from Drop 4.2; this pass writes no saved field. Migration: none. Unsure: nothing.

## Monetization (design only)

Unchanged. No product, pass or price is touched.

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| (none added) | — | — | — | — |

## World Layout

**Ground, streaming, lighting.**
- **Terrain** stays the d3-12 recipe plus the drafted d5-12 regions (KiteTrack, PullTrack, MillPond), with four more regions in d5-12:

  | Region | Material | Where | Built in |
  |---|---|---|---|
  | FarmLane | Ground, 8 wide | (−69, −48) → (−66, −142), joining the farm track | stage A |
  | NestPath | Ground, 8 wide | (−69, −98) → (−5, −137) | B03 |
  | GuessSpur | Ground, 8 wide | (94, −82) → (110, −82) | B02 |
  | FieldEdgeTidy | LeafyGrass | x 72..188, z −212..−200 | stage A |

  FieldEdgeTidy repaints the striped Middle field that pokes inside the north run.
- **Ground plane:** Terrain y 0 everywhere a boundary run stands. No run stands on a slope.
- **Streaming:** StreamingEnabled stays off (Map 882 of the 1,200 rule).
- **Lighting:** unchanged.
  - ClockTime 16.5, Brightness 2.2, Atmosphere density 0.35, haze 1.8.
  - No new light and no Neon; the hedge casts shadows.

### 1. The play area and its edge

**1.1 Where the edge runs (decided once).** The edge encloses:
- the core and both patch rows;
- Plots 7-8, the Orchard / Market Lane, the arch and a poplar lane to x −362;
- the Prize Pumpkin Field;
- the Mill Pond garden;
- the farm (yard, paddock, duck pond) and the tractor field;
- all five near fields;
- the Kite approach and the whole windmill hill.

The extremes run x −366..448 and z −216..230. These cover 191's sites, which end at x 348, z −148, z 150 and x −212, plus the places those games need:
- the farm to z −212;
- the hill's foot to x 435 and z 216;
- the lane to the cart's start at x −344.

Inner-face polygon, clockwise (x, z): (−170, −212) (218, −212) (218, −62) (334, −62) (334, 84) (444, 84) (444, 226) (270, 226) (270, 164) (182, 164) (182, 150) (63, 150) (63, 203) (−161, 203) (−161, 64) (−362, 64) (−362, −6) (−198, −6) (−198, −38) (−170, −38).
- Enclosed area: 212,198 sq studs. Today's walls hold 1,430,416.
- The nearest edge to the spawn is K's corner (63, 150): 163 studs, 10.2 s.
- The farthest point is the hill's corner (444, 226): 31 s straight.

**1.2 The runs.** Each run has one visible hedge union and one invisible cap. Each 4 × 4 corner square is built once, by the run listed first going clockwise from N1. The next run starts at that square's far face.

| # | Run (BoundaryHedge_ / Cap_) | Band x | Band z | Inner side | Length | Replaces or meets | Notes |
|---|---|---|---|---|---|---|---|
| 1 | North | −174..222 | −216..−212 | south | 396 | Replaces Fence_YardNorth. Fence_PaddockNorth removed: the paddock grows to z −212. Fence_YardWest and Fence_YardEast end at z −202 | Behind the farm and the north meadow. HedgeSector_03 #10 is clipped to end at its outer face. AutumnTreeNew_09 moves to (120, 0, −200) |
| 2 | PrizeEast | 218..222 | −216..−62 | west | 154 | — | 10.75 studs from CornRing_East, a 5.5-stud perch. Inside the weigh-in cone for z −139..−62. HedgeSector_04 #1 is clipped to start at x 222 |
| 3 | PloughNorth | 218..338 | −66..−62 | south | 120 | Replaces Hedge_EastPlough_N | Inside the cone at x 218..~312. 11.75 studs from FieldFence_EastStubble_N |
| 4 | PloughEast | 334..338 | −66..84 | west | 150 | Replaces Hedge_EastPlough_E | 315 studs or more from the weigh-in eye, so backdrop: a hedge line on the weigh-in horizon |
| 5 | HillNorth | 334..448 | 80..84 | south | 114 | — | 10 studs from the hill's north foot (~z 94, UNVERIFIED) |
| 6 | HillEast | 444..448 | 80..230 | west | 150 | — | 9 from the hill's east foot (~x 435, UNVERIFIED). The far hill (582, 162) has its foot at x 485 or beyond |
| 7 | HillSouth | 266..448 | 226..230 | north | 182 | — | 10 from the hill's south foot (~z 216, UNVERIFIED) |
| 8 | HillWest | 266..270 | 164..230 | east | 66 | — | 15 from the hill's measured west foot (x 285). HedgeSector_05 #4 and #5 are removed |
| 9 | ApproachSouth | 178..270 | 164..168 | north | 92 | — | 9 south of the steps' south cheek (z 156). Inside the cone at x 256..268 |
| 10 | GardenCorner | 178..182 | 150..168 | east | 18 | — | The garden's FenceRun_East now ends at z 140 |
| 11 | GardenBack | 63..182 | 150..154 | north | 119 | Replaces GlasshouseGarden FenceRun_Back | 14 from the pond's south shore (z 136): the regatta's watch bank |
| 12 | CornEast | 63..67 | 150..207 | west | 57 | Replaces Hedge_SouthCorn_E (removed whole) | AutumnTreeNew_03 moves to (76, 0, 172), outside |
| 13 | South | −165..67 | 203..207 | north | 232 | Replaces Hedge_SouthCorn_S. Hedge_SouthStubble_S and Bales_05 removed | FieldFence_SouthCorn_W ends at z 193 |
| 14 | StubbleWest | −165..−161 | 64..207 | east | 143 | Replaces Hedge_SouthStubble_W. Hedge_SouthStubble_N ends at x −151 | CopseSector_11's tree at (−172.6, 176.9) has its canopy about 1 stud beyond the outer face (canopy width UNVERIFIED) |
| 15 | LaneSouth | −366..−161 | 64..68 | north | 205 | — | 4 south of Market Lane's Bounds. HedgeSector_08 #2 ends against its outer face |
| 16 | LaneGate | −366..−362 | −10..68 | east | 78 | The road: LaneGate stands in the gap z 34..50 | 18 studs west of the cart's Waypoint01 (−344, 0, 38) |
| 17 | LaneNorth | −366..−198 | −10..−6 | south | 168 | — | 8 north of the poplars' north canopies |
| 18 | OrchardWest | −202..−198 | −42..−6 | east | 36 | — | 8 west of Market Lane's Bounds (x −190) |
| 19 | OrchardNorth | −202..−170 | −42..−38 | south | 32 | — | 8 north of Market Lane's Bounds (z −30) |
| 20 | PaddockWest | −174..−170 | −216..−38 | east | 178 | Replaces Fence_PaddockWest. Fence_PaddockSouth ends at x −160 | HedgeSector_02 #11 is 6.5 beyond the outer face |

Total: 2,690 studs in 20 runs.

**1.3 What the edge is.** One look all round: a tall laid hedgerow. The look is Aiden's choice (WAITING ON AIDEN); this is the recommended one.
- **Visible run: BoundaryHedge_\<Run\>**, one voxel union per run.
  - **Grid and size:** 1-stud grid, 4 deep, 8 tall above ground. Its base row is sunk 1 stud (y −1..8).
  - **Tiling:** built from 8-stud modules (Straight, Corner, End).
  - **Silhouette:** the top line steps in and out by 1 stud in plan but never rises above y 8, because runs 2, 3 and 9 stand in the weigh-in cone. The faces billow out 1 stud every 4-8 studs, so no face runs flat for more than 8 studs. It must never read as a long green block.
  - **Palette:** base row #3f6b3a; body #4a8728, #5c9a3c, #6ead4f; autumn flecks #c8653a, #d9822b, #e2b53a on 10 % of face cells or fewer.
  - **Properties:** CanCollide true, CollisionFidelity Box (a straight run's box is its band), CanQuery true (so the camera pops in front of it rather than seeing through), CanTouch false, CastShadow true, Anchored.
  - **Triangles:** 10,000 or fewer per union. A run over that splits at a module seam into two unions: expected N1 only, at most 3 runs.
- **Invisible cap: Cap_\<Run\>**, one Part over the whole band, y 6..40.
  - **Properties:** Transparency 1, CanCollide true, CanQuery false, CanTouch false, CastShadow false, Anchored. Attribute Note = "layout cap: stops a jump from another player's head".
  - **Behaviour:** a jumper from the ground never touches it, because feet top out at 7.2 and the hedge's face stops the body first. It only stops stacked players, and nobody can stand on the hedge's top.
- **Why 8 studs.** JumpHeight is 7.2, and a jumper clears solids up to 6.5 above its footing (191). Eight leaves 1.5 studs of margin and is the weigh-in cone's limit.
- **LaneGate**, one union in the LaneGate run's gap, on the road at (−364, 0, 42).
  - Two pillars, 2 × 9 × 2, at z 34..36 and 48..50 (x −365..−363), #b9ab96 with #8a5a35 caps.
  - Two closed leaves of vertical boards (1 wide, with 1-stud gaps so the road beyond shows through), 12 × 8 overall at x −364.5..−363.5. Colour #a67c52 with a #6e4527 staircase brace.
  - CanCollide true, Box. The LaneGate run's union box covers the gap as well.
  - To author, on a 1-stud grid.

**1.4 The keep-clear rule (makes "zero ways out" true without a felt cap).**
- **No perches.** No collidable part taller than 1 stud stands within 10 studs of any inner face, except the boundary itself. From a 3-stud fence top, a jumper's feet stay above y 8 for 1.8-6.9 studs of travel, so a perch inside 10 studs would let a player reach the hedge's top.
- **Flat terrain.** Ground within 10 studs of an inner face stays at y 0 ± 0.5.
- **Seven fences and hedges stop 10 studs short of the boundary.** Each leaves a 10-wide opening into an open place:

  | Piece | New end |
  |---|---|
  | Fence_YardWest | z −202 |
  | Fence_YardEast | z −202 |
  | Fence_PaddockSouth | x −160 |
  | GlasshouseGarden FenceRun_East | z 140 |
  | GlasshouseGarden Hedge_West | z 140 |
  | FieldFence_SouthCorn_W | z 193 |
  | Hedge_SouthStubble_N | x −151 |

- **Checked exceptions:**
  - PumpkinPile_05 (−192, 0) stays walk-through: it is 5.7 studs from the LaneNorth/OrchardWest corner.
  - Bales_NorthPlot (A10, (−186, 1.5, −15)) is 10.0 from the OrchardWest run's inner face.
  - The Kite steps' lowest treads (1-2 studs tall) are 8.2-10 from the HillWest/ApproachSouth corner. That is safe for their height: a jump from y 2 is above y 8 only for 2.3-6.4 studs of travel.
- **Plants are fine.** Walk-through plants (trees, corn) may stand inside the 10 studs: they are not perches.

**1.5 The road, closed.** The road now runs from the arch (−200.5, 0, 15) through the poplar avenue (rows 3-6) to the closed LaneGate at x −364.
- The lane is x −362..−198, z −6..64, 70 wide. It has to be that wide, because the road climbs from z 15 to z 40 and the poplar canopies span z 2..55.
- The cart's whole route (Waypoint01 at −344 to CartStop at −46) stays inside.
  - It still fades in over 0.5 s at Waypoint01, now 18 studs inside the gate, the same behaviour as since Drop 3.
  - On its way out it fades at the same point, so it never needs the gate.
- Today the road runs to the invisible wall at x −596. From the gate west it is backdrop, running on into the haze.

**1.6 The four ±600 walls: kept behind the new edge.**
- They stay as an unreachable backstop (Countryside.Far.Boundary_*, 0 parts changed).
- No player ever meets them: the reachable set ends 156 studs or more before them (east 600 vs 448).
- Their hill-face problem disappears with them out of reach.
- No piece removes them, so any part-built state of this plan is no worse than v586.

**1.7 Outside: backdrop, out of reach.** These stay visible over the 8-stud hedge from the default camera (12.5 behind, 9 up) beyond about 60 studs, and in full from the windmill summit:
- **The Middle ring:**
  - 8 hedge sectors: 86 segments whole, 2 clipped;
  - 12 copse sectors with 335 trees;
  - 4 furniture sectors with 61 bales and 4 scarecrows (heads from A13);
  - the painted fields.
- **The far ring:** 30 hills and 8 crown sectors.
- **The rest:**
  - the 8 low mesas;
  - the balloon on its 650-stud lap;
  - the road west of the gate;
  - AutumnTreeNew_05 (−190, 110), _06 (−200, −70) and _10 (−20, −230), and the moved _03 (76, 172), as hedgerow-side trees just beyond the hedge.

### 2. The clutter: a fate for every class (report 191 section 2a)

| Class | Count | Fate |
|---|---|---|
| Near hedges | 16 | 13 removed. 5 of these have the boundary built on their line: SouthCorn_S, SouthStubble_W, EastPlough_N, EastPlough_E, and SouthCorn_E's southern part. SouthStubble_S is superseded by the South run 8 studs further out. EastPlough_W, EastPlough_S, SouthStubble_E and the four TractorField hedges go. 3 kept, made solid as field edges and re-skinned (FieldHedge model): EastStubble_W_N and _W_S (the stubble's west side with its gate), and SouthStubble_N (rebuilt at z 107, x −151..−80) |
| Glasshouse hedges | 2 | Hedge_West: made solid as the garden's west edge, rebuilt at x 81 from z 58.75 to 140 (FieldHedge, 3 tall). Hedge_InnerEast: removed, so the east bank is 9.25 wide and the 1.75 slit is gone |
| Patch HedgeStrips | 4 | Made solid edges of the patches: rebuilt 6 × 8.5 × 50 from fence to fence (x ±19..±25, z ±48..±98). No 1.5-stud slits are left, and they cannot be jumped. They keep d3-31's box pattern because they stand in every arrival frame (#92) |
| Prize Field corn ring | 4 | Kept: solid, the field's edge, 5.5 tall, inside the cone. The X2 slot beside the gate is closed (section 3) |
| Corn rows in the lanes | 4 | Reshaped into plantings: moved into the South corn field as four crop rows running along x. Corn_E1 (15.5, 0, 126), Corn_E2 (15.5, 0, 134), Corn_W1 (−30.5, 0, 184), Corn_W2 (−30.5, 0, 192). They still sway (CountryMover "Corn") |
| Middle-ring hedges and furniture | 91 segments, 65 pieces | Kept as backdrop outside the edge, with 5 hedge exceptions: HedgeSector_03 #10 clipped to z ≤ −216; HedgeSector_04 #1 clipped to x ≥ 222; HedgeSector_05 #3 (inside the Kite approach, on the track), #4 and #5 (in the way of runs 9 and 8) removed. Each sector is rebuilt from d3-plan.json (0 parts). All 65 furniture pieces stay backdrop |
| Trees and poplar rows | 34 near, 10 field, 6 poplar rows, 335 Middle | Trees read as plants, so they stay as plantings inside or backdrop outside. Parked: AutumnTree_01 (−60, −104) and _11 (−60, 104), whose canopies hang over the farm lane and the south lane (B5's 4-stud rule); this is on top of A01/A02's 13. Moved: AutumnTreeNew_09 (out of run 1's band) and _03 (out of run 12's band). The 6 poplar rows and all 335 Middle trees are unchanged |
| Bale rows and stacks | 5 rows, 5 district, 12 patch, 4 hub | Every bale inside the edge collides. Bales_01..04 made solid (in the two stubbles). Bales_05 removed (it stands in run 13's band). Border.Bales moved into the X2 slot (solid). MarketLane and Plot bales solid (A09, A10). Patch stacks solid (A11). Hub stacks solid already |
| Decor ghosts | 19 hub, 138 patch | Kept as small decor, with two exceptions that become solid props (Box) so routes stop cutting through them: the green's four pumpkin clusters (NW, West, South, SE) and PumpkinPile_01..04 at the district gates. Plants, flat pieces, signs, the patch FreeDecor, the minis, the leaf piles, the blankets, the spawn ring and PumpkinPile_05/06 at the arch stay walk-through. Nothing walk-through taller than 1 stud stands in a main-path corridor |
| Ambient props (191 §2a, for completeness) | 28 parts | Kept: cows, ducks, scarecrows, reeds. The big tractor's lap moves to the north headland (B04, section 4) |

**Every long green block (report 191 section 2b, 131 in all)**

| Class | Count | Fate | Exceptions |
|---|---|---|---|
| Near hedges | 16 | 13 removed | 3 solid field edges (EastStubble_W_N, _W_S, SouthStubble_N) |
| Glasshouse hedges | 2 | 1 solid edge, 1 removed | — |
| Patch HedgeStrips | 4 | Solid patch edges, 6 wide | — |
| Prize Field corn ring | 4 | Solid field edge, kept | — |
| Corn rows | 4 | Plantings in the corn field | — |
| Pumpkin rows | 2 | Kept as plantings (1.5-stud vines) | — |
| Hub flower borders and lawn slabs | 8 | Kept as flat edging (1 and 0.2 studs), not blocks | — |
| Middle hedge segments | 91 | 86 backdrop | 2 clipped at the boundary, 3 removed |
| **Total** | **131** | Each one now either collides and bounds something, or stops being a block | Plus A12's drafted EdgeHedge_East (the 132nd): dropped |

### 3. The closed places: one rule each

| Place | Rule | How it holds |
|---|---|---|
| Prize Pumpkin Field | **Open** (in season) | The 9-wide gate (90, −58.5) is open at runtime. The corn ring is its edge. The X2 slot is closed by Border.Bales |
| Glasshouse Garden and Mill Pond | **Open** | The gate (A06, 10 wide), plus SW and SE openings, 10 wide each, at z 140..150. Hedge_West (3) and the east fence (3) are hoppable edges of an open place. The back is the boundary |
| Plots 7-8 | **Aiden's choice; default open** | Open: the full fence (A09) stays and the gate leaf stands open inside, so you can walk in to the hay wagon. Closed for real: a tall hedge and gate round each plot (+16 parts). A 3-stud fence keeps nobody out |
| The Orchard (Market Lane's plots) | **Open** | The A10 fence gaps at x −154..−146; open on three sides |
| Market Lane (the road through) | **Open** | The cart's road; its two fences line it |
| Farm yard | **Open** | South gap (13), east side (28.75, onto the pond), and the NW and NE openings (10 each) left by the fence cut-backs |
| Paddock | **Open** | The yard-side gap (A19, 8), its NE opening (through the yard's NW) and its SW opening (x −170..−160). The cows stay |
| East stubble | **Open, through its gates** | The west gate (A08, 10) and the south gap (A19, 10). Its fences (3) and west hedges (3, now solid) bound it, and its four corners are closed: the N and S fences run x 98.5..242 and the E fence runs z −50..50 |
| East plough | **Open** | No hedge left on its south and west. The boundary is its north and east |
| South corn | **Open** | Gaps in its north fence at x −58..−50 (new) and 36..44 (A19). Its east side is open for z 118..150. A 10-wide opening at z 193..203 leads to the stubble |
| South stubble | **Open** | Its north hedge (solid, z 107) has openings at x −161..−151 and −80..−62 |
| Tractor field | **Open** | Its south fence (3) with the 10-wide track gap. Its hedges are gone |
| Kite Hill | **Open** | The 8-wide steps (no jump). Jumpers can also climb the terraces, and the whole hill is inside |

**Ways out X1-X18 (report 191 section 1d), each closed or opened on purpose**

| Id | Where | Decision |
|---|---|---|
| X1 | Prize Field gate (90, −59.5) | Open on purpose: the field's entrance |
| X2 | Slot beside the gate (82.4, −59.5), 3.25 wide | **Closed.** Border.Bales moves to (82.5, 1.5, −63.7), covering x 80.5..84.5 and z −68.4..−59.0, flush with the ring and the arch post |
| X3 | Glasshouse gate (90, 58.5) | Open on purpose (A06) |
| X4 | Glasshouse NW slot, 3.25 | **Closed.** Hedge_West now runs from z 58.75 |
| X5 | Glasshouse SW gap, 7.25 | Widened to 10 (z 140..150) and **open on purpose**: the way from the corn-side strip to the regatta's south bank |
| X6, X7 | Plot gates (now (−94, ±48.5)) | Aiden's choice (default open) |
| X8 | Farm yard south gap | Open on purpose: the farm lane's arrival |
| X9 | Farm yard east side | Open on purpose: to the duck pond |
| X10 | Fence_YardWest gap (A19) | Open on purpose: the paddock |
| X11 | Tractor field south gap (68..78) | Open on purpose: the pull track |
| X12 | East stubble west gate (A08) | Open on purpose. Its hedges are now solid, so the gate means something |
| X13 | East stubble south gap (A19) | Open on purpose: the Kite track |
| X14 | South corn north gap (A19) | Open on purpose: DuckSpot 13 |
| X15, X16 | Orchard fence gaps (A10) | Open on purpose |
| X17 | Lane mouths beside Plots 7/8 | Widened from 3.75-4.0 to 10 by moving the plots 6 west. Open on purpose: the farm lane and the south lane |
| X18 | The road at the west wall | **Closed** by the LaneGate at x −364 |

### 4. The five game spaces

**G1 Pumpkin Regatta (GlasshouseGarden.MillPond)**
- **Footprint.** Dock x 90..96, z 70..134; water x 96..168, z 68..136; banner posts at x 166.5; benches at z 63..65. All unchanged from B01.
- **Watch ground (10 studs or more).** The south bank, z 136..150 (14 deep × 72 long), with the boundary hedge behind it. The east bank (finish view) is 9.25 wide with Hedge_InnerEast removed. The north benches are the seats.
- **Approach and arrival.** SouthWalk → GlasshousePath (x 86..94, 8 wide) → the gate (10) → the dock's north end (93, 1, 70). 124 studs, 7.7 s, as 191 measured. The south bank is reached by the west bank (7.5) or the SW/SE openings (10).
- **Camera.** GameCamera (80, 14, 102), looking +X, unchanged.
  - Nothing solid stands between it and the lanes.
  - Hedge_InnerEast leaves the frame.
  - The boundary (GardenBack, GardenCorner, ApproachSouth) is a green line 48 studs or more away on the right.
  - The windmill, at yaw +11, is not hidden: the line to it passes z 139 at x 274, north of run 9.
- **Fixed (191 item).** The pond's east bank: 4.5 → 9.25 studs.

**G2 Guess the Weight (FestivalField.GuessStand), moved**
- **Why move.** At (105, −82) the mystery pumpkin's footprint sits 2.5 studs from the week race board, and the board cannot move: it anchors the trips' crossing band at z −104.5 (rebase 1, A05). So the whole B02 unit is translated rigidly by (+13, 0, −2), which keeps 187d's proved sightlines exactly.

  | Piece | Position |
  |---|---|
  | Cart units | (116 or 120, 0, −85.5 or −82.5): bed x 114..122, z −87..−81, hay top y 1.5 |
  | PumpkinMark | (118, 1.5, −84) |
  | Pumpkin up to 11.4 | x 112.3..123.7, z −89.7..−78.3 |
  | Stake | (111.5, 0, −81), facing −X |
  | GuessAnchor | (110.5, 1, −84) |
  | GuessSign | (110, 2, −76), facing +Z, on the ground |
  | GameCamera | (103, 9, −72), looking at (118, 3, −84) |

- **Checks at the new site.**
  - The weigh-in cone: at the pumpkin's east edge (x 123.7) the cone's half-width is 73.3, against 78.3 for the pumpkin, so it is outside.
  - The cart is 16.9 studs from the nearest FolkRoute leg (rule: 4 or more).
  - The anchor is 30.8 from R1, the nearest stand-still mark (rule: 14 or more).
- **Watch ground.** West: the lawn between the FieldPath and the stand, x 94..112 (18). South: z −78..−62 (16). North: to the trips' band (10).
- **Approach.** FestivalPath → the gate (9 clear) → FieldPath north to z −82 → GuessSpur east (8 wide, z −86..−78) → the anchor. 157 studs, 9.8 s.
- **Camera.** The translated pose.
  - The card hides 0 of 441 samples, the pumpkin 0 % at every size (187d's proof, unchanged by translation).
  - The race board is 60° off the axis, outside even the 844×390 frame (±56.6°).
  - The bales are gone. The corn ring's south side is behind the camera.
- **Fixed (191 items).** The Guess bales and the race board: the bales are in X2, and the board is 12 studs away.

**G3 Lost Ducklings (Countryside.Near.DuckPond)**
- **Footprint.**
  - NestBox x −4.25..−1.75, z −144.25..−141.75.
  - MotherDuck x −2.5..0.5, z −148.9..−147.1.
  - HomeMark (−3, 0.5, −149); PondReactAnchor (6, 1, −146).
  - The pond x −19..13, z −166..−148. All unchanged (B03).
  - The 16 DuckSpots are unchanged and all inside the edge.
- **Watch ground.** The south bank, z −141..−128, x −13..7: 13 deep, open. Hedge_TractorField_W, 1.25 studs from the nest, is removed, and so is _N_W over the pond's NE.
- **Approach.** NorthWalk → the farm lane (12 wide) → NestPath (8) → the nest's south side (−5, 0, −137). 209 studs, 13.1 s, with no pinch: today's route needs 3.75-4.0 at the mouth, now 10.
- **Camera.** No GameCamera. The arrival view is the default camera from the south at the end of the NestPath. Within 10 studs there is only the nest, the mother and the water.
- **Fixed (191 item).** The nest's hedge.

**G4 Tractor Pull (Countryside.Near.PullLanes)**
- **Footprint.** Lanes x 12..74, z −147.5..−120, as B04.
- **Moved: the big tractor's lap.** It leaves the camera's near field for the north headland. Countryside.Near.Routes.TractorRoute W01 → (26, 0, −153), W02 → (68, 0, −153).
  - The tractor and trailer now span x ~19..71, z −155..−151: 3.5 from the bunting's north post and 6 from the pond's tip.
  - It is a background life piece behind lane 3, 39 studs or more from the camera.
- **Moved: the PullSign.** It goes to (78.8, 2, −134), facing −X (toward the lanes), on the ground and flush with the corn ring's west face (x 79.25; a 0.25 gap).
  - Lane2Exit (74, 1, −134) is now 4.6 studs west of it.
  - It is 8.8 studs from Lane2Start and 11.9 from Lanes 1 and 3. The blueprint's "within 9 of all three" is relaxed to 12: the lanes span 16, so 9 would force the sign onto the exits.
- **Watch ground.** The strip south of lane 1, z −120..−110 (10 deep × 58, free now the lap has gone), and the apron, x 70..78.6.
- **Approach.** NorthWalk east end → PullTrack (8) → the fence gap (10) → Lane2Start. 174 studs, 10.9 s.
- **Camera.** GameCamera (40, 12, −112), looking −Z, unchanged (the designer's frame).
  - Its near field, z −112..−122, is empty.
  - The fence 2 studs behind it stays out of frame, because the frame's bottom edge meets the ground 6.5 studs in front.
  - The tractor field's hedges are gone from the frame.
  - The PullSign is 60° right, outside the frame.
- **Fixed (191 items).** The pull camera's fence and lap, and Lane2Exit inside PullSign.

**G5 Kite Hill (Countryside.Middle.KiteHill)**
- **Footprint.** Stand, rack, bench and flyer line unchanged (B05): x 330..348, z 133..178.
- **Steps, re-specified** (one Precise union of Steps and one of StepCheeks; 0 extra parts):
  - treads 8 wide (z 147..155), with cheeks at z 146..147 and 155..156 standing 1 above each tread;
  - 8 rises of 1 stud on 2-stud runs per flight;
  - each flight ends in a landing slab 8 × 1 × 6 at its top height that overlaps the next level's flat ground by 2 or more.

  | Flight | x | y |
  |---|---|---|
  | 1 | 276..292 | 0 → 8 (onto tier 1's plateau at x 292) |
  | 2 | 296..312 | 8 → 16 |
  | 3 | 316..332 | 16 → 24 (the summit) |

  - Each flight is fitted to the measured terrain within ±4 studs: a first tread within 0.25 of the ground, a landing within 0.25 of the plateau.
  - Report 191 measured the drafted flight 1 ending 2 studs short of its plateau. The landings close that.
- **Moved: the KiteSign.** It leaves the summit for the hill's foot: (272, 2, 141), facing −X toward the arriving track, on the ground, 4.5 studs north-west of the first tread.
  - The summit corridor (x 330..336, z 147..155) stays 8 wide and empty.
  - The sign is out of the Kite camera's frame (behind it).
  - The stand's bubble greets you at the top.
- **Watch ground.** The plateau either side of the flyer line: east x 340..354 (14), west x 332..336.
- **Approach.** StageYard → the fair-edge opening (12) → the stubble gate (10) → KiteTrack (8; HedgeSector_05 #3 is gone from it) → the south gap (10) → the steps (8) → the stand. 407 studs, 25.4 s. The KiteSign at the foot is reached at about 21 s.
- **Camera.** GameCamera (326, 30, 166), looking +X and up, unchanged. The six flyer spots stay in frame. HillEast sits as a low green line at d 118, near the frame's bottom. No blocker.
- **Fixed (191 items).** The Kite sign corridor (the sign is gone from it). The trail agent's route: the 8-wide steps and their landings.

**The floating GameSigns (191 finding 10).** All four drafted boards stand on the ground: board y 0..4 (centre y 2), at no part cost. Stakes would add one part per sign.
- RegattaSign (96.5, 2, 66)
- GuessSign (110, 2, −76)
- PullSign (78.8, 2, −134)
- KiteSign (272, 2, 141)

### 5. The path network

**Main paths.** Smooth means no jump, no squeeze, and nothing walk-through. Main routes are at least 8 studs wide; side paths, where a player is led, at least 6. Times are from the spawn pad at 16 studs/s, as in 191.

| # | To | Arrival mark | Path | Narrowest | Length | Time | Target |
|---|---|---|---|---|---|---|---|
| R01 | Seed stall | CustomerMark (−35, 1.1, 0) | the green | 17 | 37 | 2.3 s | ≤ 3 |
| R02 | Stage | steps' foot (35, 1, 0) | the green | 16.7 | 35 | 2.2 s | ≤ 3 |
| R03 | Records Board | (−22, 1, −41.5) | green, NorthWalk | 13 | 48 | 3.0 s | ≤ 4 |
| R04 | Patch gates 1-6 | gate fronts (±44 / 0, 1, ±45) | green, walks | 11 | 45-64 | 2.8-4.0 s | ≤ 4.5 |
| R05 | Prize Field gate | (90, 1, −55) | NorthWalk, FestivalPath | 8 | 106 | 6.6 s | ≤ 7.5 |
| R06 | **Guess the Weight** | GuessAnchor (110.5, 1, −84) | + gate (9), FieldPath, GuessSpur | 8 | 157 | 9.8 s | ≤ 11 (limit 13) |
| R07 | Prize bed 1 | TendAnchor (116, 2.5, −142) | FieldPath, BedWalk | 8 | 213 | 13.3 s | ≤ 14 |
| R08 | **Mill Pond** | dock north end (93, 1, 70) | SouthWalk, GlasshousePath, gate | 8 | 124 | 7.7 s | ≤ 9 (limit 11) |
| R09 | **Tractor Pull** | Lane2Start (70, 1, −134) | NorthWalk, PullTrack, gap | 8 | 174 | 10.9 s | ≤ 12 (limit 13) |
| R10 | **Ducklings nest** | (−5, 0, −137) | NorthWalk, FarmLane, NestPath | 8 (mouth 10) | 209 | 13.1 s | ≤ 14 (limit 16) |
| R11 | Farm yard | south gap (−65, 0, −142) | FarmLane | 8 (mouth 10) | 178 | 11.1 s | ≤ 12 |
| R12 | Farmhouse door | (−36, 0, −159) | + farm track | 8 | 212 | 13.3 s | ≤ 14 |
| R13 | Barn front | (−80, 0, −166) | + farm track | 8 | 206 | 12.9 s | ≤ 14 |
| R14 | Paddock | yard-side gap (−112, 0, −169.5) | + the yard | 8 (A19 gap) | 232 | 14.5 s | ≤ 15.5 |
| R15 | Orchard | Picnic_North (−150, 0, −15) | WestYard, road, A10 gap | 8 | 176 | 11.0 s | ≤ 12 (limit 12) |
| R16 | Plots 7 and 8 | gate fronts (−94, 1, ±45) | walks | 13 | 104 | 6.5 s | ≤ 7.5 |
| R17 | **Kite Hill** | StartPromptAnchor (337, 25.5, 146) | opening, stubble gate, KiteTrack, steps | 8 | 407 | 25.4 s | ≤ 27 (limit 32) |
| R18 | The lane's end | gate front (−360, 0, 42) | WestYard, road, lane | 12 | 364 | 22.8 s | ≤ 24 |
| R19 | East stubble | its gate (97, 0, 0) | StageYard, opening | 10 | 97 | 6.1 s | ≤ 7 |

Times are string-pulled estimates. The world-builder measures each one with the agent below, and those measurements become the baseline.

**Side paths (6 wide or more):**
- **The south lane.** x −75..−63 between Plot 8 and Patch 4, 12 wide (10 at its mouth). It leads to the south stubble's NE opening (18) and the corn field's NW gap (8):
  - the south stubble scarecrow (−150, 0, 128): 220 studs, 13.8 s, target ≤ 15;
  - the south corn scarecrow (40, 0, 158), via the strip x 63..78 (15 wide): 210 studs, 13.1 s.
- **The summit.** The windmill door (DuckSpot 16, (353, 24, 153)): about 418 studs, 26 s, via the steps.
- **The open fields.** Each DuckSpot by a no-jump route; the plough, the tractor field and the stubbles are open fields.

**Junctions and signposts:**
- **J1, the green's signpost (A16).** Seven boards: Stall, Stage, Patches, Records, Mill Pond, Tractor Pull, Kite Hill. The 12-stud post is full.
- **J2, the NorthWalk's east end** (FestivalPath, PullTrack). The Prize Field's arch and the Ground track are the signs.
- **J3, the farm lane's mouth** (−69, 1, −48). The FarmLane's Ground track runs north from the walk, and the silo (26 tall) and the barn stand straight ahead.
  - There is no new post: any post here enters Patch 4's arrival frame, which breaks the "no new union in an arrival frame" rule (#92).
  - The Fair Card's Show me leads to the nest.
- **J4, the stubble gate** (97, 0, 0). The Kite track leads, and Board_Kite points here.
- **J5, the SouthWalk's east end** (GlasshousePath). Board_Regatta points here.

**Rules that hold on every route:**
- **The farm lane pinch, fixed.**
  - Plots 7 and 8 move 6 studs west (Bounds x −113..−75).
  - The lane between Plot 7 and Patch 1 is 12 wide (x −75..−63). Its mouth beside TrailFence_North's corner box (x −65..−61) is 10.
  - AutumnTree_01 and Corn_W1 leave it. The same holds for the south lane (AutumnTree_11, Corn_W2).
- **Kite Hill's no-jump route.** The studio's trail agent (radius 2, height 5, steps up to 1.25, terrain up to 0.55 per stud) plans Success with 0 Jump waypoints from the stubble gate front (97, 0, 0) to the KiteSign and to the StartPromptAnchor.
- **Bends.** No bend tighter than 90°. The sharpest planned turns are the FieldPath-to-GuessSpur turn (90°) and the steps'-top-to-stand turn (about 45° of deviation, an interior angle of 135°).
- **Slits.** No dead slit 1.5-6 studs wide and 3 or more long beside a long solid. The patch strips fill their gaps, Hedge_InnerEast goes, the plough's west hedge (1.25 from the stubble's fence) and the stubble's east hedge (1.25 from the corn's fence) go, the PullSign sits flush, and the boundary stands 6 or more from every fence or replaces it.
- **Nothing walk-through in a corridor.** No walk-through piece taller than 1 stud stands in a main-path corridor. The moving seed cart is life on its road, not clutter.

### 6. Zones (new and changed; the rest of the core as Drop 5)

### Boundary  (Workspace.Map.Boundary, new folder)
- Position: Vector3(41, 4, 7) centre of its extent | Dimensions: 814 × 9 × 446 studs (x −366..448, z −216..230)
- Floor / Walls / Accent: Walls #4a8728 / #5c9a3c / #6ead4f with base #3f6b3a; Accent flecks #c8653a / #d9822b / #e2b53a; gate #b9ab96 / #8a5a35 / #a67c52 / #6e4527. All SmoothPlastic, no Neon.
- Lighting: none.
- Part count: ~41 (20 hedge unions, 20 caps, 1 gate) | Voxel assets: to author BoundaryHedge (1-stud grid, 8 × 9 × 4 modules: Straight, Corner, End) and LaneGate (1-stud grid, 2 × 9 × 16) | Assets: none.
- Connections: none. The LaneGate (−364, 0, 42) is closed.
- Key objects: the 20 runs and caps of section 1.2; LaneGate.
- Character: a tall autumn hedgerow round the whole fair, the countryside's own edge.
- Life: ambient: the bird flock (BirdLoop) circles over the north run behind the farm. Reactive: none by design; the hedge stops you with its visible face.

### The Lane  (FairPaths.CartRoute, Countryside.Near.PoplarRows; no new folder)
- Position: Vector3(−280, 0, 29) | Dimensions: 164 × — × 70 (x −362..−198, z −6..64)
- Floor / Walls / Accent: the road in Terrain Ground #b39468, 12 wide; verges LeafyGrass #7da34a; poplars as built.
- Lighting: none.
- Part count: 0 new (the gate is in Boundary) | Voxel assets: existing Poplar rows | Assets: none.
- Connections: the main area through the FairArch opening (−200.5, 0, 15), 16 wide. West: the closed LaneGate.
- Key objects: PoplarRow_03..06 (unchanged); Waypoint01 (−344, 0, 38); the gate.
- Character: a poplar avenue that ends at the fair's closed west gate.
- Life: ambient: the seed cart rolls up the lane out of the haze before each restock. Reactive: none; a quiet dead end.

### The Farm Lane and the north meadow  (Countryside.Near, MorePatches)
- Position: the lane Vector3(−69, 0, −73), 12 × — × 50 (x −75..−63, z −98..−48); the meadow x −63..218, z −212..−151.
- Floor: the FarmLane and NestPath tracks in Terrain Ground #b39468, 8 wide, over LeafyGrass.
- Part count: −8 here (AutumnTree_01 −2, the four TractorField hedges −4, Fence_YardNorth and Fence_PaddockNorth −2). Fence_YardEast is rebuilt (0). | Voxel assets: none new.
- Connections:
  - the NorthWalk at (−69, 1, −48): mouth 10 wide;
  - the yard's south gap (−65, 0, −142): 13 wide;
  - the nest's bank (−5, 0, −137);
  - the yard's NE opening (−18, 0, −207): 10 wide.
- Key objects: Plot 7's east fence (x −75); Patch 1's west fence (x −63); AutumnTreeNew_08 (60, 0, −200); AutumnTreeNew_09 (120, 0, −200); the big tractor's new lap (z −153).
- Character: a straight farm lane from the fair to the barn and silo.
- Life: ambient: the big tractor works the headland at z −153. Reactive: the ducks scatter when you splash at the pond (B03).

### The Kite approach and the hill's headlands  (Countryside.Middle and Near)
- Position: Vector3(300, 0, 140) | Dimensions: x 178..444, z 50..226 around the windmill hill (x 285..435, z 94..216).
- Floor: the KiteTrack in Ground; Middle field paint [244,124,276,152] crossed by the track.
- Part count: 0 (HedgeSector_05 rebuilt without #3, #4 and #5) | Voxel assets: StepFlight re-authored 8 wide with landings.
- Connections:
  - the stubble's south gap (155, 0, 50): 10;
  - the garden's SE opening (177.5, 0, 145): 10;
  - the steps' foot (276, 0, 151): 8.
- Key objects: the steps; the KiteSign (272, 2, 141); the headlands (west 15, north 10, east 9, south 10).
- Character: an open meadow climbing to the windmill.
- Life: ambient: the sails turn. Reactive: the sails spin up and kites climb when someone flies (Drop 5).

### The south lane and the south fields  (Countryside.Near)
- Position: the lane x −75..−63, z 48..98; the stubble x −161..−65, z 107..203; the corn x −62..63, z 118..203.
- Floor: Sand and Mud, as the recipe.
- Part count: −6 here (AutumnTree_11 −2, Hedge_SouthStubble_S, Hedge_SouthStubble_E, Hedge_SouthCorn_S and Bales_05 −4). Rebuilt at 0: Hedge_SouthStubble_N, FieldFence_SouthCorn_W and _N. The corn rows move in.
- Connections:
  - the SouthWalk (−69, 1, 48): mouth 10;
  - the stubble's NE opening (x −80..−62 at z 107): 18;
  - the stubble's W opening (x −161..−151): 10;
  - the corn's NW gap (−54, 0, 118) and A19's gap (40, 0, 118): 8 each;
  - the corn/stubble opening (−62, 0, 198): 10.
- Key objects: Bales_04 (solid); the scarecrows (−150, 0, 130) and (40, 0, 160); the four corn rows; AutumnTreeNew_01, _02 and _04.
- Character: harvest fields: stubble with bales, corn in rows.
- Life: ambient: the corn rows sway on gusts. Reactive: the scarecrows tip their hats as you pass (Drop 5).

### The Mill Pond garden  (GlasshouseGarden; Bounds unchanged x 78..178, z 58..150)
- Changes:
  - Hedge_West rebuilt solid, z 58.75..140;
  - Hedge_InnerEast removed;
  - FenceRun_Back replaced by GardenBack;
  - FenceRun_East rebuilt z 58..140;
  - RegattaSign on the ground.
- Part count: 17 (from the drafted 19).
- Openings: the gate (90, 0, 58.5); SW (81, 0, 145), 10 wide; SE (177.5, 0, 145), 10 wide.

### The Prize Field entrance  (FestivalField; Bounds unchanged)
- Changes:
  - Border.Bales moves to (82.5, 1.5, −63.7), closing X2;
  - the GuessStand is translated by (+13, 0, −2);
  - the GuessSpur is painted.
- Part count: 61 (unchanged).

### Plots 7 and 8  (MorePatches; Status stays "Reserved")
Every child moves −6 in x:
- Bounds to (−94, 30, ∓73), covering x −113..−75;
- Connection to (−94, 1.1, ∓45);
- FarmGate Posts (x −100..−88) and Gate;
- FenceRun_FrontLeft (x −113..−100) and FenceRun_FrontRight (x −88..−75);
- Bale (−106, 1.5, ∓53.5);
- A09's FenceRun_Left at x −113, FenceRun_Right at x −75 and FenceRun_Back at z ∓98;
- HayWagon (−94, 0, ∓76).

Gate by Aiden's choice. The default is open: the leaf swings to lie inside along x −99.5, and the Posts become PreciseConvexDecomposition (W5's pattern). Part count: 25 (unchanged).

### SpawnLocation
Workspace.Map.Hub.SpawnLocation at Vector3(0, 1.5, 0), unchanged. It faces +X, toward the stage, with A15's pumpkin mark on top. Players still arrive at their patch's ArrivalPoint.

### Tags  (unchanged: this pass adds no tag; boundary parts carry none)

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| GameStart, GameSign, DuckSpot, DuckHome, PropReaction, SitSpot, RideSpot | as the Drop 5 blueprint / rebase | unchanged | 6 / 5 / 16 / 1 / 5 / 21 / 1 | unchanged | unchanged | world-builder |
| Patch, PatchSlot, FreePatchDecor, FairNpc, GrowerPumpkin, CameraPoint, CountryMover, PrizeBed, SeasonalDecor | as Drop 4 / 5 | unchanged (CountryMover keeps the 4 corn rows, moved) | unchanged | unchanged | unchanged | — |

## UI Brief

Unchanged: no ScreenGui, label or button is added or changed. The board for Aiden is the experience-designer's (see "The plan view for Aiden's board").

## Signature Moments

1. **The summit look-back (Kite Hill).**
   - Trigger: stepping off the third flight's landing.
   - What happens: the whole fair lies inside its hedge ring, the countryside rolls on beyond it, and the sails turn overhead.
   - Duration: as long as you look.
   - Builders: world-builder (the steps, the boundary).
2. **The farm lane.**
   - Trigger: turning north off the North Walk at x −69.
   - What happens: a straight 12-wide lane between the last patch and Plot 7 opens onto the meadow, with the barn and silo dead ahead.
   - Builders: world-builder (the plots' move, FarmLane, the parked tree).
3. **The lane's end.**
   - Trigger: walking west through the arch.
   - What happens: the poplar avenue runs to a tall closed gate in the hedge, and the road goes on into the haze. At a restock the seed cart rolls up the lane toward the fair.
   - Builders: world-builder (the lane's runs, LaneGate).

## Connection Point

1. **The NorthWalk to the farm.**
   - From: FairPaths.NorthWalk at (−69, 1, −48), the walk's north edge between Plot 7's FenceRun_FrontRight (east end x −75) and Patch 1's west fence (x −63); 10 wide at TrailFence_North's corner.
   - To: the farm yard's south gap at (−65, 0, −142), 13 wide (x −71.5..−58.5), along FarmLane.
   - Mechanism: walking. Trigger: none.
2. **The farm lane to the nest.** From (−69, 0, −98) to (−5, 0, −137) on NestPath (8 wide). Walking.
3. **The SouthWalk to the south fields.** From (−69, 1, 48) south to (−69, 0, 98), then to the stubble's NE opening (x −80..−62 at z 107) and the corn's NW gap (−54, 0, 118). Walking.
4. **The road to the lane's end.** From the FairArch opening (−200.5, 0, 15), 16 wide, west on the 12-wide road to the LaneGate at (−364, 0, 42). The gate never opens.
5. **The stubble to Kite Hill.** From the stubble's south gap (155, 0, 50) along the KiteTrack to the steps' foot (276, 0, 151). Walking, no jump. (Erratum, GM decision 41, report 197: the track leaves the gap along the 8-wide lane north of the Glasshouse Garden's front fence, (160, 54) > (182, 54), then crosses the meadow. The straight draft ran through the garden's two north-east fences.)
6. **The garden's south bank.** The SW (81, 0, 145) and SE (177.5, 0, 145) openings, 10 wide each. Walking.

## Script Modifications

**Game scripts: none.** All 69 scripts keep their bytes. No code holds an absolute world position (Drop 5 Test 2), and every moved mark is read from the world:
- TractorRoute W01/W02, by RouteIndex (CountrysideLife);
- the GuessStand's Attachments, by name under GuessStand (GuessService/GuessStand);
- the GameSigns, by tag;
- the corn rows' pose, read at init;
- the plots' Bounds and Connection: nothing reads them.

**World chunks**, all under T-Interactive/games/giant-pumpkin/world/:

- **d5-21-pieces-a.luau**
  - CURRENTLY: A01-A20 (41.5 KB).
  - CHANGE:
    - A01 also parks AutumnTree_01 and _11 (12 trees, Near −24).
    - A06 parks Hedge_InnerEast instead of making it solid, and rebuilds Hedge_West solid at x 81, z 58.75..140 from FieldHedge.
    - A08 rebuilds the two west hedge runs solid from FieldHedge; rebuilds FieldFence_EastStubble_N to x 98.5..242; rebuilds FieldFence_EastStubble_E to z −50..50.
    - A09 moves Plots 7-8 6 studs west, with a gate flag PLOT_GATE = "open" | "closedTall" (default "open").
    - A11 also makes solid Bales_01..04, the 4 green pumpkin clusters and PumpkinPile_01..04.
    - A12 leaves the registry (FAR_HEDGES and setFarHedges retired; scanWall kept as a read-only status line).
    - A14 builds strips 6 wide (boxes x −3..3).
    - A19 cuts Fence_YardWest to z −202..−133.5 (keeping its paddock gap); adds the corn north fence's gap at x −58..−50; builds FieldFence_EastStubble_S at x 98.5..242 with its gap.
    - A20 adds FarmLane and FieldEdgeTidy.
  - READS: d3-plan.json data (embedded) and the VoxelKit models.
  - EDGE CASES: A09's moves run before its new fence runs, so the asserts read the moved stubs.
  - INTERACTION: d5-90 status, d5-74 lines.
- **d5-24-pieces-layout.luau** (new; loaded after d5-21, before d5-23). Stage A pieces A21-A29, each atomic: rows with OLD/NEW asserts and an undo.
  - A21 North + cap. Parks Fence_YardNorth and Fence_PaddockNorth. SWAP Fence_YardEast (z −202..−171). SWAP HedgeSector_03 (#10 clipped). POS AutumnTreeNew_09.
  - A22 PrizeEast, PloughNorth, PloughEast + caps. Parks Hedge_EastPlough_N, _E, _W and _S. SWAP HedgeSector_04 (#1 clipped).
  - A23 HillNorth, HillEast, HillSouth, HillWest + caps. SWAP HedgeSector_05 (without #3, #4 and #5).
  - A24 ApproachSouth, GardenCorner, GardenBack + caps. Parks Border.FenceRun_Back. SWAP Border.FenceRun_East (z 58..140). Needs A06.
  - A25 CornEast, South + caps. Parks Hedge_SouthCorn_E, Hedge_SouthCorn_S, Hedge_SouthStubble_S and Rows.Bales_05. SWAP FieldFence_SouthCorn_W (z 118..193). POS AutumnTreeNew_03.
  - A26 StubbleWest, LaneSouth + caps. Parks Hedge_SouthStubble_W and _E. SWAP Hedge_SouthStubble_N (FieldHedge, z 107, x −151..−80, solid).
  - A27 LaneNorth, LaneGate + caps, plus the LaneGate union.
  - A28 OrchardWest, OrchardNorth, PaddockWest + caps. Parks Fence_PaddockWest. SWAP Fence_PaddockSouth (x −160..−113).
  - A29 field clutter. Parks the four Hedge_TractorField_*. POS the four corn rows (yaw 0, along x). POS FestivalField.Border.Bales.
- **d5-23-pieces-b.luau**
  - CHANGE:
    - B01: RegattaSign y 2.
    - B02: the whole unit translated by (+13, 0, −2); GuessSign y 2; the GuessSpur terrain row.
    - B03: the NestPath terrain row.
    - B04: PullSign at (78.8, 2, −134), facing −X; TractorRoute W01/W02 moved (marks rows).
    - B05: StepFlight 8 wide with landings at the fitted x; KiteSign at (272, 2, 141), facing −X.
  - EDGE CASES: B05's fit offsets come from the terrain scan.
- **d5-22-models.luau.** Re-packed with BoundaryHedge, FieldHedge (3-tall member of the same family; module 8 × 3 × 3) and LaneGate. StepFlight re-authored 8 wide.
- **d5-12-terrain.luau.** Adds FarmLane, NestPath, GuessSpur and FieldEdgeTidy; each "clear" is proved by its cell-sample hash.
- **d5-90-install.luau.** Registers A21-A29. Status prints "BOUNDARY n/20" and "LAYOUT GATE: PASS/FAIL" from the last proof run.
- **d5-73 and d5-74.** The moved points are re-run under the interaction rule. New lines: Boundary 41/45, Near 149/230, GlasshouseGarden 17/25, Far 17/30, Map 882/900.
- **New proofs, Studio-only, read-only, write only ServerStorage.LayoutProof:**
  - **d5-75-layout-reach.luau:**
    - per-run face rays at y 0.5..7.5 every 2 studs;
    - cap coverage at y 9..39;
    - the keep-clear scan, the slit scan and the terrain flatness;
    - the offline jumper reach on a fresh dump (191's method).
  - **d5-76-layout-routes.luau:**
    - PathfindingService with AgentRadius 3.5 for main routes (they need 7 clear; they are 8 or more), 2.5 for side paths and 2 for the trail agent, AgentHeight 5, AgentCanJump false;
    - the d4-98 centre-line crossing test;
    - a corridor scan for walk-through parts over 1 stud;
    - times;
    - a Server-side Humanoid.StateChanged counter (JumpsSeen) for play sessions.

## Progression Arc

| Area | What carries the player | Walk from the spawn |
|---|---|---|
| The green, stall, stage, Records Board | Unchanged | 0-3 s |
| Your patch (the two rows) | Unchanged; the strips between patches close cleanly | 3-4 s |
| The districts: Prize Field, Mill Pond garden, Plots 7-8, Orchard | The Prize beds; the regatta (Drop 5); a hay field; an orchard to sit in | 6-11 s |
| The farm and the fields | The farm lane to the barn, the ducklings' pond, the pull lanes, the harvest fields | 11-15 s |
| Kite Hill | The high point: the steps, the kites, the view back over the whole fair | 25 s |
| The lane's end | A quiet dead end: the avenue, the cart, the closed gate | 23 s |

The arc widens outward and ends at a believable edge. Only the hill climbs.

## Build Order

**Proposal for Aiden (WAITING ON AIDEN): option A, the layout inside Drop 5.**

| | A (recommended): Drop 5's stage A | B: a "fair grounds" world-only update first |
|---|---|---|
| Players get it | Thu 5 Nov, with the games | Mon 26 Oct (fallback Tue 27) |
| Drop 5's date | Thu 5 Nov holds. Stage A grows ~1.5 days, and Drop 5's slack falls from ~1 day to ~0.5 | Drop 5's code and games stay out of Studio until the update ships, so its Studio work starts ~2 days late. Thu 5 Nov holds only with no slip; Fri 6 Nov morning is the last slot before the event's 16:00 UTC start |
| Aiden's work | One board, one Alt+P | Two boards, two Alt+Ps |
| Risk | One release carries more change. The layout gate before stage B proves the layout first | The interim garden is an empty open meadow for ~10 days; the signposts and tracks to the games wait for Drop 5 |
| The featuring frame (due Thu 29 Oct) | B01 built Tue 27 → frame Wed 28 | B01 built Tue 27-Wed 28 → frame Wed 28-Thu 29 |

Both options build and prove the layout before any game goes in, which is what Aiden asked for. Option A also keeps the event date.

**The order (option A).** Every write chunk asserts GameId 10770294697 and PlaceId 94361761899405. Never publish; Alt+P is Aiden's. Each piece is atomic, and the ±600 walls stay throughout, so an Alt+P between pieces ships a valid world no worse than v586.

1. **Wed 21-Fri 23 Oct, repo only.**
   - World-builder: draft d5-24, the 13 edits and the 3 new models plus StepFlight-8. Run the offline reach and route planner on the dump plus the drafts' geometry: 0 ways out, the targets met.
   - Experience-designer: the board.
   - Aiden: his three choices.
2. **Fri 23 Oct.** GM step 0 in Studio (finalize41, D17 part 1, the d5-01 baseline, audio). Drop 4.2 is written. **Sat 24 Oct:** Drop 4.2's Alt+P.
3. **Sat 24-Tue 27 Oct (morning), stage A:**
   1. the terrain scan of the hill's feet (fixes runs 5-8 and B05's offsets);
   2. the boundary A28 → A21 → A22 → A23 → A06 → A24 → A25 → A26 → A27;
   3. A29;
   4. the fixes A01-A03, A07, A11, A13-A15, A17, A18;
   5. the places A08, A09, A10, A19, A20;
   6. A04, A05, A16.
4. **The layout gate. It must PASS before any stage B piece is applied:**
   - d5-75 and d5-76;
   - d41-36 over the 132 legs (0 failures);
   - the d5-91 round trip;
   - #92's arrival frames;
   - the weigh-in capture with runs 3-5 in its backdrop;
   - the computer-player's edge tests and walks of the stage A routes.
5. **Tue 27-Thu 29 Oct, stage B:**
   - B01 first: the GM takes the Mill Pond frame for the featuring request on Wed 28;
   - then B02-B06;
   - then d5-75, d5-76 and d5-73 again (game routes and frames).
6. **Afterward:** rebase 185's order, unchanged. Drop 5's Alt+P is Thu 5 Nov.

**Option B:** the same pieces.
- The update is stage A minus A04, A05 and A16 (they stay in Drop 5), with A06 opening the garden early.
- Built Sat 24-Sun 25 Oct, gated Mon 26, then Aiden's Alt+P.
- Meanwhile the scripter drafts Drop 5's step 1 on paper; it lands in Studio after the publish.
- Map at the update: 841, plus up to 11 for the Halloween set at runtime, within 880.

## Part Budget

| Folder | Live today (191) | Drafts A+B (187d) | This plan | Line | Notes |
|---|---|---|---|---|---|
| Hub | 199 | 203 | 203 | 205 | — |
| Patches | 269 | 269 | 269 | 270 | strips 6 wide (0) |
| FairPaths | 34 | 34 | 34 | 35 | no new signpost |
| Ground | 1 | 1 | 1 | 1 | — |
| MorePatches | 15 | 25 | 25 | 30 | moved 6 west (0) |
| MarketLane | 7 | 17 | 17 | 20 | — |
| GlasshouseGarden | 11 | 19 | 17 | 25 | −FenceRun_Back, −Hedge_InnerEast |
| FestivalField | 55 | 61 | 61 | 75 | bales and stand moved (0) |
| Countryside.Near | 177 | 170 | 149 | 230 | −21: 3 farm fences, 13 hedges, Bales_05, 2 trees (4 parts) |
| Countryside.Middle | 42 | 48 | 48 | 70 | 3 sector rebuilds (0) |
| Countryside.Far | 17 | 22 | 17 | 30 | A12 dropped (−5) |
| Boundary (new) | — | — | 41 | 45 | 20 hedge unions, 20 caps, 1 gate |
| **Map** | **827** | **869** | **882** | **880 → 900** | |
| Planner guards and union splits | | | ≤ +9 | (in reserve) | 3-stud guards wherever a route meets a 0.5-stud fence (≤ 6); second unions for long runs (≤ 3) |
| Client-local | ≤ 290 | ≤ 290 | ≤ 290 | 290 | unchanged |

Report 191 quotes 867 for the drafts' A+B; that figure predates 187c's four-unit Guess cart (+2), which gives 869.

- **Given back by the clutter:** 28 (Near 21, GlasshouseGarden 2, Far 5).
- **Added by the edge:** 41.
- **Net:** +13 on the drafts, +55 on live.
- **The Map line rises by 20 (880 → 900).** The edge is new infrastructure that the old line never priced. 900 is within the hard limit of 1,200. Map 900 plus client-local 290 is 1,190, so rebase 185's "under B8's 1,200 even counted together" still holds.
- **Reserve:** 18 at the new line (≥ 9 after guards and splits).
- **The voxel rule holds.** Every visible new piece is a 1-stud voxel union. The caps are invisible colliders, like Bounds and the walls. No mesh, no Meshy shape, no generation tool.

Total 882 of 900; reserve 18.

## PLAY-TEST WALKTHROUGH

Goal: prove the fair grounds' layout:
- a jumper cannot leave;
- every main route is walked with no jump, no squeeze and nothing walk-through, within its time;
- the five game frames are clear;
- Kite Hill is reached by the trail agent.

Proof: two parts, both read with execute_luau, datamodel_type "Server":
- **`ServerStorage.LayoutProof` attributes** (a Folder written by the Studio-only chunks world/d5-75 and d5-76 in the playtester's run; no game script makes them, because this pass is world-only). Expected values: `WaysOut` 0, `CapGaps` 0, `FaceGaps` 0, `KeepClearHits` 0, `Slits` 0, `RoutesOk` 19, `RouteSqueezes` 0, `RouteCrossings` 0, `RouteWalkThrough` 0, `SlowestRouteRatio` ≤ 1.0, `KiteTrail` "Success", `KiteJumps` 0, `FramesClear` 5.
- **In the computer-player's session:** all 12 edge tests read `Players.<name>.Character.HumanoidRootPart.Position` at least 0.5 stud inside its run's inner face with Y ≤ 9.5, and `LayoutProof.JumpsSeen` stays 0 over the walked routes. Each read is within 2 seconds of the last jump of its test.

Controls:
- walking by character_navigation at speed 1;
- Space (user_keyboard_input) to jump at the edge tests only;
- no prompt, no key E, no StarterGui button.

Hazards per zone:
- Workspace.Map.Countryside.Near (DuckPond): the duck pond is wadeable water; nothing hurts.
- Workspace.Map.GlasshouseGarden: the Mill Pond (after B01) is swimmable water; walk on the dock or the banks.
- Workspace.Map.Countryside.Middle: the windmill terraces. A fall from a terrace is harmless; dying is not expected.
- Workspace.Map.Boundary: the hedge stops you. The stop is expected.
- All other zones: none.

Steps:
1. **Prep (playtester, Edit, after stage A plus the layout; again after stage B).** Load d5-75 and d5-76 and run them. Expect:
   - `Workspace.Map.Boundary` with 20 `BoundaryHedge_*`, 20 `Cap_*` and `LaneGate`;
   - `Countryside.Far.Boundary_North/South/East/West` present;
   - the LayoutProof values above (the play-only values come later);
   - the farm lane's narrowest clear width at its mouth 10 or more.
2. **GM.** Install the helpers. Start play. Run d5-76's Server hook so `LayoutProof.JumpsSeen` = 0.
3. **Spawn** at `Workspace.Map.Hub.SpawnLocation`. Expect the character within 60 studs of its patch's ArrivalPoint.
4. **Guess.** Navigate to `Workspace.Map.FestivalField.GuessStand` (GuessAnchor (110.5, 1, −84)). Expect arrival within 11 s, JumpsSeen 0, and the character never more than 1.5 above the floor beneath it.
5. **Mill Pond.** Navigate to `Workspace.Map.GlasshouseGarden.MillPond.Dock` (north end (93, 1, 70)). Expect ≤ 9 s and JumpsSeen 0.
6. **Pull.** Navigate to `Workspace.Map.Countryside.Near.PullLanes.PullSign`, then to Lane2Start (70, 1, −134). Expect ≤ 12 s and JumpsSeen 0.
7. **Nest.** Navigate to `Workspace.Map.Countryside.Near.DuckPond.NestBox` (bank (−5, 0, −137)) by way of the farm lane. Expect ≤ 14 s and JumpsSeen 0.
8. **Farm.** Navigate to the farm yard's south gap (−65, 0, −142), then the farmhouse door (−36, 0, −159). Expect ≤ 12 s and ≤ 14 s.
9. **Orchard.** Navigate to `Workspace.Map.MarketLane.Orchard.Picnic_North`. Expect ≤ 12 s.
10. **Kite Hill.** Navigate to `Workspace.Map.Countryside.Middle.KiteHill.KiteSign`, then up the steps to the StartPromptAnchor (337, 25.5, 146). Expect ≤ 27 s from the spawn and JumpsSeen still 0.
11. **The lane's end.** Navigate to the gate front (−360, 0, 42). Expect ≤ 24 s.
12. **Edge tests.** At each point below, stand 3 studs inside the run, face out, hold forward and press Space three times. Then read the HumanoidRootPart: inside the inner face by ≥ 0.5 and Y ≤ 9.5.

    | Test | Run | Point |
    |---|---|---|
    | E1 | North (behind the barn) | (−80, 0, −209) |
    | E2 | North (the meadow) | (100, 0, −209) |
    | E3 | PrizeEast | (215, 0, −120) |
    | E4 | PloughNorth | (280, 0, −59) |
    | E5 | PloughEast | (331, 0, 0) |
    | E6 | HillEast | (441, 0, 150) |
    | E7 | HillSouth | (360, 0, 223) |
    | E8 | GardenBack | (130, 0, 147) |
    | E9 | South | (0, 0, 200) |
    | E10 | StubbleWest | (−158, 0, 150) |
    | E11 | LaneGate, on the road | (−359, 0, 42) |
    | E12 | PaddockWest | (−167, 0, −170) |

13. **Stop play.** Report every time, every JumpsSeen value, the 12 edge-test reads and screen captures of the 6 board views.

Abort if:
- `Workspace.Map.Boundary` holds fewer than 20 hedges or 20 caps;
- a main route returns NoPath from character_navigation;
- the character falls below y −20;
- the server logs an error from any game script;
- the ±600 walls are missing.

A character that ends up outside the edge is a FAIL of the layout, reported with its position, not an abort.

**Playtester manifest deltas (Test 4, world).**
- `LayoutProof` as above.
- The cone: runs 2, 3 and 9 top at y 8 or lower.
- The hill-foot terrain scan behind runs 5-8.
- #92: no boundary union in any arrival frame. A09's FenceRun_Right is measured in Patch 1 and Patch 4's frames.
- d41-36 (132 legs) and d5-73 re-run.
- Per-folder counts against the lines, including Boundary 41/45.

## Risk Areas

- **[MEDIUM] Hedge lines in the weigh-in backdrop.** PloughNorth stands 207-300 studs out at 12-18° left; PloughEast and HillNorth stand 315-430 out. Mitigation: the designer checks the A3 weigh-in capture. If PloughNorth reads as a wall, its top row darkens to sink into the horizon, with no geometry change.
- **[MEDIUM] The hill's ramps on its north, east and south sides are UNVERIFIED.** They are assumed equal to the west profile 191 measured (foot about 5 studs outside each tier-1 edge, steepness per 191's 0.55-per-stud scan). Mitigation: the terrain scan is step 3.1. Runs 5-7 move out by up to 6 studs if the foot is wider; each has 9-10 studs of slack before the backdrop.
- **[MEDIUM] Stage A grows by ~1.5 days under option A.** Mitigation: the pieces are drafted repo-only Wed 21-Fri 23, and the runs are one repeated builder.
- **[MEDIUM] A09's FenceRun_Right (x −75) enters the right edge of Patch 1 and Patch 4's arrival frames (#92).** Mitigation: Test 4 c's frame series. A split-rail run is light; accept it unless the fill-in at Done + 3 s is worse than run 178's.
- **[LOW] Stacked players meet the invisible cap above the hedge.** Accepted: this is the one place an invisible part is felt, and a solo jumper never reaches it.
- **[LOW] The cart still appears at Waypoint01, now 18 studs inside a closed gate.** Unchanged since Drop 3 (a 0.5-s fade), and it sits in the haze from the fair.
- **[LOW] The play area shrinks to 14.8 % of today's reach.** The far hills and mesas leave play; the summit stays the high place, and the backdrop stays in view.
- **[LOW] A sector rebuild from d3-plan.json could fail its assertSameBox.** Mitigation: the piece then errors before writing (atomic). The fallback for HedgeSector_05 is to park the whole sector (−1 part), so no ghost hedge stays on the Kite track.
- **[LOW] The Middle canopy widths near StubbleWest and PaddockWest are UNVERIFIED.** Mitigation: d5-75's overlap check. A tree that overlaps a band is dropped from its copse union in a rebuild.
- **[LOW] Planner guards.** PathfindingService ignores obstacles under about 3 studs, so a route beside a 0.5-stud fence may cut it. Mitigation: 3-stud invisible guards (≤ 6 parts, from the reserve), as report 125 used.
- **[LOW] The Prize Field after the season.** On Mon 30 Nov SeasonService closes its gate and the 5.5-stud ring leaks again. Decided with the post-season drop.
- **[LOW] Corn rows turned to run along x.** CountrysideLife leans each row about its pivot from the pose it reads at init. Mitigation: a visual check in play.
- **[LOW] A WIP Alt+P mid-layout.** Mitigation: atomic pieces, and the ±600 walls stay. A partial boundary is no worse than v586.

## Mobile Checklist

- [x] Every action has a touch path. The layout adds only walking, and no route needs a jump.
- [x] UI unchanged: Scale-based, 44 px targets.
- [x] Parts within budget: 882 of 900 (hard limit 1,200); client-local 290 or fewer. The longest main walk is 25 s.

## The plan view for Aiden's board (experience-designer)

**One plan drawing.**
- **Frame:** x −380..460, z −230..240, north (−z) up, in the style of report 191's map-core.
- **The edge:** a 4-stud dark-green band along the 20 runs of section 1.2.
  - LaneGate as a brown bar at (−364, 34..50).
  - The old ±600 walls noted in the margin as "backstop, unreachable".
- **Zones in fills:**
  - core and patches;
  - districts: Plots 7-8 shown 6 west, Orchard, Prize Field, Mill Pond garden;
  - farm: yard, paddock, pond;
  - fields: tractor, two stubbles, plough, corn;
  - the Kite approach;
  - the windmill hill with contours at 8, 16 and 24;
  - the lane, with its road and poplars.
- **Game spaces:** five orange footprints with hatched watch grounds and camera cones.

  | Game | Footprint | Watch ground | Camera |
  |---|---|---|---|
  | Regatta | x 90..168, z 63..136 | south bank z 136..150 | (80, 14, 102), +X |
  | Guess | x 112..124, z −90..−78 | west x 94..112, south to z −62 | (103, 9, −72) |
  | Pull | x 12..74, z −147.5..−120 | strip z −120..−110 and the apron | (40, 12, −112), −Z; the tractor's lap at z −153 |
  | Ducklings | nest (−3, −143); the 16 spots as yellow dots | south bank | none |
  | Kite | x 330..348, z 133..178; steps x 276..332, z 147..155 | plateau either side of the flyer line | (326, 30, 166), +X |

- **Paths:** main routes solid, labelled with width and seconds from section 5; side paths dashed; junction dots J1-J5.
- **Removed:** grey crossed-out outlines for the 13 near hedges, the garden's back fence and inner hedge, the 3 farm fences, Bales_05, AutumnTree_01 and _11, and HedgeSector_05 #3-#5.
- **Clipped:** HedgeSector_03 #10 and HedgeSector_04 #1.
- **Moved, with arrows:** Plots 7-8, the corn rows, Border.Bales, the Guess stand, the tractor's lap, the PullSign, the KiteSign and 2 trees.
- **X1-X18:** red × where closed, green ○ where open on purpose.

**Six views, as Studio captures (camera → look-at):**

| View | What it shows | Camera | Look-at |
|---|---|---|---|
| V1 The whole grounds from above | The edge, zones and paths | (40, 820, 7), straight down, FOV 70 | — |
| V2 The lane's end | The poplar avenue to the closed LaneGate in the hedge, the road running on into the haze | (−300, 6, 30) | (−364, 4, 42) |
| V3 The farm lane | The 12-wide lane, the FarmLane track, the barn and silo ahead | (−69, 6, −40) | (−66, 8, −160) |
| V4 The Mill Pond garden | The pond, the clear east bank, the boundary hedge at the back | (90, 7, 55) | (130, 2, 140) |
| V5 Kite Hill's approach | The track across the stubble to the 8-wide steps and the windmill, the hedge beyond | (104, 6, 6) | (300, 14, 150) |
| V6 The summit look-back | The whole fair inside its ring | (345, 32, 152) | (0, 0, 0) |

**Before/after pairs:**
- P1 the tractor field from the pull camera: today's hedges and the big tractor in the foreground, then the clean lanes;
- P2 a patch hedge strip: today's 1.5-stud slit, then the 6-wide strip;
- P3 the Guess frame at the old site and the new.

## Proposals for the Game Master (defaults, not gates)

1. The Map line rises from 880 to 900, and a Boundary folder line of 45 is added.
2. Guess the Weight moves by (+13, 0, −2), a rigid translation of B02.
3. The four corn rows move into the South corn field.
4. The big tractor's lap moves to the north headland (z −153).
5. Seven fences and hedges end 10 studs before the boundary, leaving 10-wide openings.
6. No new signpost: the farm is found by its track and its silo.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Layout packaging (recommended A): (A) build and prove the layout as Drop 5's stage A, behind its own gate before any game is built, and ship it with Drop 5 on Thu 5 Nov (unchanged; it costs about 1.5 days inside the build and halves Drop 5's slack); or (B) ship it first as a world-only 'fair grounds' update (Alt+P Mon 26 Oct, fallback Tue 27), which keeps Drop 5's code out of Studio until then and puts Drop 5 at risk of Fri 6 Nov, the Regatta event's start day.", "since": "2026-10-20" }
- { "gate": "live_publish", "ask": "The edge's look on the layout board (recommended a): (a) one tall laid hedgerow (8 studs, voxel, autumn-flecked) all the way round, with one tall closed gate where the lane meets the road; (b) the same hedge plus stacked straw-bale walls on the stretches facing the fair (about 12 more parts); (c) a tall timber paling fence instead of the hedge (heavier to draw on phones).", "since": "2026-10-20" }
- { "gate": "live_publish", "ask": "Plots 7-8 must either stop a jumper or be honestly open (recommended a): (a) honestly open: the full fence stays, the gate stands open and you can walk in to the hay wagon; (b) truly closed: a tall hedge and a tall closed gate round each plot (about 16 more parts, and tall hedges at the edge of Patches 1 and 4's arrival views). Your 16 Oct pick was a closed gate, but a 3-stud fence keeps nobody out.", "since": "2026-10-20" }

Sources (originality check):
- [Live Roblox charts (rowatcher)](https://rowatcher.com/charts)
- [Grow a Garden's record (Kotaku)](https://kotaku.com/grow-a-garden-roblox-5-million-active-users-record-pc-1851781824)
- [Grow a Garden's loop (Yahoo Tech)](https://tech.yahoo.com/gaming/articles/millions-flocking-grow-virtual-gardens-160456564.html)
- [Huss Valley beginner's guide (Beebom)](https://beebom.com/huss-valley-beginners-guide/)

Files this plan was built from (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\):
- reports\v2\191-world-builder-layout-audit.md, with 191-layout-audit\map-all.png and map-core.png
- reports\v2\120-world-audit-drop5.md, with 120-world-captures\map-plan-all-annotated.png and map-plan-core-annotated.png
- architecture-v2-drop5.md (including decisions 1-26), architecture-v2-drop3.md (B1-B8), reports\v2\185-roblox-architect-drop5-rebase.md
- reports\v2\187, 187b, 187c and 187d world-builder reports; world\d5-21-pieces-a.luau, d5-23-pieces-b.luau, d5-02-parts-dump-page1/2.txt, d3-12-terrain.luau, d3-plan.json, d41-35-marks-data.luau
- reports\v2\123-experience-designer-board-drop5.md, 124-experience-spec-drop5.md, 125-world-builder-drop4-trail-fences.md
- src-mirror\ (SeedCart, CountrysideLife, GardenService, Balance)

ARCHITECTURE COMPLETE
