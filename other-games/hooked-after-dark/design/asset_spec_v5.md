# v5 asset spec: The Drop, the Waterfall and the Raid (Group C, `assets/vertical/`)

Same rules as `design/asset_spec.md`:
- one mesh per asset, named exactly as below
- ≤ 8k tris
- 1 Blender unit = 1 stud
- origin at the bounding-box center unless noted
- front = Blender −Y (the pack merger turns everything 180° so the front becomes Roblox −Z)
- shared palette texture only
- GLB + preview + manifest + reproducible source

Sizes are in Roblox axes (X × Y-up × Z).

## The Drop: a sinkhole in the middle of the lake
The pier leads onto a circular dock around a bottomless glowing hole. Players drop their line straight down. The camera follows the lure down a 1,300-stud shaft through 6 depth layers, then the player steers the lure between 3 lanes to dodge hazards on the way up.

| Asset | Size | Design |
|---|---|---|
| DropRing | 92 × 2 × 92 | A circular plank dock (annulus): inner radius 34 (open hole), outer radius 46. Planks run radially. Low rope railing on the OUTER edge only (the inner edge stays open so players look down into the hole). A 10-wide gap in the railing at the −Z side where the pier joins. Origin at the ring centre, deck top at Y = +1. |
| Sinkhole_Rim | 76 × 6 × 76 | A ring of mossy jagged rocks around the hole at water level, with a few glowing cyan rune stones. Inner radius about 33. Ring centre = origin. |
| Kelp | 3 × 24 × 3 | Tall wavy kelp strand cluster (layer: Kelp Forest) |
| Coral_A | 6 × 5 × 6 | Branching coral, pink/orange (Twilight) |
| Coral_B | 6 × 4 × 6 | Brain/fan coral, purple/teal (Twilight) |
| GlowMushroom | 4 × 5 × 4 | Cluster of bioluminescent mushrooms, glow_cyan caps (Midnight) |
| Crystal_Abyss | 6 × 9 × 6 | Purple/dark crystal cluster (Abyss) |
| Crystal_Rainbow | 7 × 11 × 7 | Crystal cluster where each crystal is a different rainbow color (Brainrot Core) |
| Bones | 8 × 3 × 4 | Big fish skeleton lying on a ledge (Abyss) |
| Anchor | 4 × 7 × 2 | Old rusty ship anchor (Midnight) |
| Hazard_Jellyfish | 3 × 4.5 × 3 | Cute-but-dangerous pink jellyfish: dome bell, frilly rim, 6 dangling tentacles. Obstacle the lure dodges. |
| Hazard_SpikeRock | 4 × 4 × 4 | Spiky sea-urchin-like rock, dark with red tips |
| Lurker_Tentacle | 5 × 30 × 5 | A long monster tentacle (dark teal like the Lurker), curling at the tip, rows of pale suckers on one side (the front). Origin at its BASE centre (bottom of the bounding box), pointing up +Y. |

## The Waterfall: a +1 Jump climb
A huge rock pillar on the lake's east shore, 400 studs tall, with a waterfall pouring down one side. Ledges spiral up the pillar at heights 0, 22, 52, 102, 172, 262 and 382. Each ledge has a small fishing pool. Players climb by jumping, and their jump height grows with Power.

| Asset | Size | Design |
|---|---|---|
| Cliff_Ledge | 18 × 5 × 14 | A rock shelf platform (flat walkable top at Y = +2.5) with a small sunken pool basin on top: an 8 × 6 opening, 1 deep, lined with smooth stones. The code fills it with water. The back (+Z) edge is flat so it sits against the pillar. Mossy edges, a couple of reeds. |
| Cliff_Chunk_A | 20 × 16 × 18 | Big angular rock chunk to dress the pillar (grey with moss on top) |
| Cliff_Chunk_B | 14 × 22 × 14 | Tall rock column chunk |
| Waterfall_Lip | 16 × 6 × 10 | The rock lip at the top the waterfall pours over: a notch with a smooth channel facing −Z |
| Summit_Shrine | 10 × 12 × 10 | A small stone shrine at the summit with a rainbow crystal on top (the summit pool has the best Rainbow odds) |

## The Raid
| Asset | Size | Design |
|---|---|---|
| Raid_Chest | 5 × 4.5 × 3.5 | A treasure chest wrapped in seaweed with a Lurker-tooth lock, gold trim. Raid reward chest. |
