# +1 CAST POWER: Hooked After Dark (v5.3)

**The pitch:** your Cast Power goes up by 1 every second. More power means longer casts, and longer casts reach farther zones of the lake, where rarer **brainrot fish** live. Display your catches in your aquarium, where they earn money every second. Rebirth to multiply your power. At night, the lake monster hunts the deep docks.

**Status:** 52/52 end-to-end tests pass in the headless test rig (`test/run.sh`), in both Immediate and Deferred signal modes. The source type-checks against the Roblox API with zero errors. Nothing has been run inside Roblox Studio itself: physics, rendering and the mesh import are untested there (see "Check in Studio" below).

## v5.3: hooked fish orientation and line attachment
- **Upside-down fish, the cause:** the reel-in pose used `CFrame.lookAt(fish, lure)` with the lure straight *above* the fish. A look direction parallel to the default up vector is degenerate, so Roblox picked an arbitrary roll, and the fish rendered belly-up or on its side (measured: up vector down to −0.38).
- **The fix (`src/shared/FishPose.luau`):** one module now decides every fish pose. It builds the frame from a horizontal heading, then pitches the nose by at most 60° and rolls by at most 25°, so the back always points up.
  - It's used for the dive bite, the climb, the flight to the player, the escape, pool fishing and the held fish.
  - The old pose also flipped the fish end over end on the way to the player (`Angles(p*8, …)`), and an escaping fish dove tail-first. Both are fixed.
- **Attached to the line:**
  - Every fish model has a clear `PrimaryPart` (the mesh, pivot at its centre) and a **`Mouth` attachment** at its front (−Z).
  - The fish is posed so the mouth sits exactly on the hook, every frame: 1.5 studs under the lure in the Drop, just under the bobber in pools. It hangs nose-up with its back up.
  - Lines are Beams: surface → lure → fish mouth in the Drop, and bobber → fish mouth in pools.
- **The yaw fix now sticks:** `Config.ASSET_YAW_DEGREES` is kept in the mesh's `PivotOffset`. Before, any later `PivotTo` on an asset silently dropped it.
- **Why not RopeConstraint/AlignPosition, and network ownership:** the hooked and pool fish are client-only, anchored visuals, re-posed every `RenderStepped` from the hook position. That gives no latency and no physics jitter; a physics rope would add both. Network ownership only applies to unanchored, server-side assemblies, so it doesn't apply to them. The one networked fish is the server-side held fish. It's welded (unanchored, massless) into the character, whose assembly the player's client owns; the server confirms that with `SetNetworkOwner(player)`.
- **Tests:** 2 new tests.
  - They sample every frame from bite to hand, and an escape: the back is always up, the mouth stays on the hook (to within 0.01 studs), the lines connect, and the held fish is upright, welded and owned by the player.
  - A maths sweep covers straight-up and straight-down directions.
  - With the old pose put back, the frame test fails (back down to −0.38, mouth 0.92 studs off the hook).

## v5.2: the story, the catch on screen, HD assets
### The story (why are the fish brainrot?)
- **First join:** a short, skippable intro. A meteor hits Hook Lake and digs the sinkhole, and the picnic junk people drop into the lake turns into brainrot fish. Casting skips it.
- **On the map:**
  - The **HOOK LAKE welcome sign** beside the spawn path carries the story, painted on its own board and facing the players.
  - **Picnic junk** (toast, sneakers, coffee cups, pizza boxes, donuts, rubber ducks, socks, trumpets) drifts across the lake and sinks into the sinkhole.
  - The **Brainrot Meteor** glows at the very bottom of the shaft.
- **Every fish has a lore line**, shown in the catch popup and in the Index.
### The catch on screen
- **Drop:** the hooked fish swims in at the bite, thrashes under the lure on the way up, then flies to you (or swims away if you lose it).
- **Everyone sees it:** after a catch, your character holds the fish up over their head for 3.5 seconds, visible to the whole server.
### HD assets (82 meshes)
- **Fish:** all 17 rebuilt at 15–18k triangles, with 1024px colour and normal maps.
- **Rods:** rebuilt with real reels (centre-pin, spinning, eye), guides, wrapped grips and reel seats.
- **Lurker:** a sculpted wet-skin head with fangs and crest fins, and glowing slit-pupil eyes.
- **Everything else:** the dock, stalls, the 19 sinkhole/waterfall props and nature props all got bevels, normal maps and baked shading.
- **Story group (new, 10 assets):** 8 debris pieces, the meteor and the lake sign.
- **Sheets:** `assets/*/preview/_sheet.png`.
### Fixed: the asset pack faced backwards
Every earlier `HookedAssets.glb` imported **facing +Z**, the opposite of Roblox's forward: fish swam tail-first, the Lurker faced away, and the stalls showed their backs. The merge script's 180° turn silently did nothing, because Blender's glTF importer uses quaternion rotation. It now really turns every asset and checks that it did. **Delete the old imported `Assets` model and re-import.**

## v5.1: environment fixes ("no water under the dock")
- **Root cause (also behind v3's "the pond is just sand"):** Roblox's terrain keeps water separately from solid material (the 2024 Shorelines update), so `FillBlock(Water)` only fills *empty* space. The old code laid solid ground and then "filled water" into it, which did nothing. Only a 4-stud dip was carved, and the fallback sheet sat just under the ground. **Now every body of water is shaped, carved out with Air, then filled.** The test rig models Roblox's behavior and checks the pond under both the Shorelines and the older water rules.
- **The lake:**
  - It's a bowl: shallow at the edges, 36 deep in the middle, with a mud bed.
  - A sand beach slopes down to the waterline.
  - The near end is a rounded cove.
  - The shoreline wobbles naturally instead of running ruler-straight.
- **The land:**
  - Rolling hills toward the edges.
  - Cobblestone paths linking spawn → pier, the stalls, all 8 plots and the waterfall.
  - About 45 bushes.
  - Trees and bushes sit on the real ground height.
  - Dynamic clouds.
- **The waterfall:**
  - An organic rock spire (rocky foot, tapering and bulging) instead of a perfect cylinder.
  - Every ledge is anchored into the rock at its height, and none are buried.
  - Falling-water streaks, a mist plume and a real **plunge pool** at its foot.
- **Small fixes:**
  - A ring lamp no longer stands in the pier walkway.
  - The "THE DROP" sign now sits on a post.
  - The sinkhole glow is subtler.
- **Tests:** 46 in both signal modes. The new environment tests check:
  - water under the pier and in the sinkhole
  - the beach slope and the bowl shape
  - the plunge pool
  - every ledge anchored and clear
  - spawn, counters, pads and beacons not buried
- **See it without Studio:** `test/tools/dump_scene.luau` + `test/tools/render_scene.py` rebuild the exact layout in Blender with the real meshes (`art/env/_environment_sheet.png`). It's a layout check, not Roblox's renderer.

## v5: the game goes vertical
Everything runs on one stat, **+1 Power every second**, which now pushes you **down** and **up**:

### ⬇ THE DROP: dive for species
- **Where:** the pier ends at a ring dock around a glowing **sinkhole** that's 1,300+ studs deep.
- **The dive:** click to drop your line. The camera rides the lure down through **6 layers**: Sunlit Shallows → Kelp Forest → Twilight Reef → Midnight Zone → The Abyss → Brainrot Core. Each layer has its own decor, light color and resident fish swimming past. Power sets how deep you go, and depth sets which fish can bite.
- **The climb:** once a fish bites, you **reel up through everything you passed**, switching between 3 lanes (A/D, arrow keys, tapping the left/right half of the screen, or the ◀ ▶ buttons) to dodge jellyfish, spike-rock walls and Lurker tentacles. 3 hits and it's gone.
- **It gets dark down there:** hazards appear later the deeper you are. A rod's 🔦 **light** stat lets you see them sooner.
- **Measured with bot players:**

| Depth | Fast reactions (0.15s) | Average (0.30s) | Slow (0.45s) |
|---|---|---|---|
| Midnight Zone (330m) | 100% | 100% | 100% |
| The Abyss (700m) | 100% | 63% | 13% |
| Brainrot Core (1100m) | 100% | 0% | 0% |

  An average player in the Core goes from **0% to 100% with the Abyss Rod's light**.

### ⬆ THE WATERFALL: climb for mutations
- **Where:** a 400-stud rock pillar with a waterfall on the east shore. Seven ledges spiral up it, each with a fishing pool (these use the reel-bar minigame).
- **+1 Jump:** your jump height grows with Power, and the gaps get bigger the higher you go (22 → 31 → 51 → 71 → 91 → 121 studs).
- **Better mutations higher up:** each ledge multiplies the Gold, Diamond and Glowing chances, with ×4 at the summit, and Rainbow by up to ×8 (Rainbow goes from about 1 in 450 on the ground to about 1 in 55 at the Rainbow Summit).

### 🦑 LURKER RAID: the whole server vs. the monster
- **When:** near the end of every night, the Lurker bites every line at once. It rises out of the sinkhole with four tentacles.
- **Pulling:** everyone taps **PULL!** (or clicks or presses Space). Each pull does 1 + log10(1 + Power) damage, and the HP scales with the number of players.
- **Thrashing:** at 66% and 33% HP it **thrashes**, and the screen shows **LET GO!**. Pulling during a thrash heals it.
- **Win:** everyone who pulled at least 10 times gets coins (2 minutes of their aquarium income), 3 Golden Bait and a chance at a **Lurkerino Larvissimo** (Brainrot God).
- **Lose:** it eats every unsold bag.
- **Autoclickers** are capped at 12 pulls per second on the server.

### Other v5 changes
- **19 new Blender assets:** the ring dock, sinkhole rim, kelp, corals, glowing mushrooms, crystals, bones, anchor, jellyfish, spike rock, Lurker tentacle, cliff ledges, rock chunks, waterfall lip, summit shrine and raid chest. The pack now has 72 meshes.
- **DEV panel:** new buttons for "Jump → next ledge" and "Start a Lurker Raid".
- **Fixed during v5 testing:**
  - Double-clicking during a drop no longer cancels it. A stray "already fishing" reply used to wipe the dive and lose the fish.
  - The camera and drop effects are always handed back afterwards.

## What changed in v4
| v3 problem | v4 |
|---|---|
| "The deck glitches in the ground" | The deck is 2 studs above the grass with a ramp up. Every deck, floor and spawn pad is tested to clear the terrain by at least 0.5 studs. Posts only stand in water. |
| "The pond is just sand" | A real basin: grass banks 4 studs above the water, water 36 deep over a mud bed, and much more visible water (opaque blue-teal, bigger waves). On start, the server **reads the voxels back**. If the water isn't there, it builds a part-based water surface automatically and says so on screen in Studio. |
| A thin core loop | **+1 Cast Power every second** → 6 distance zones (Shallows 0m → Lily Pads 60m → Reed Maze 150m → The Deep 300m → The Abyss 600m → Brainrot Rift 1000m). Plus **17 brainrot fish** in 7 tiers (up to Brainrot God and Secret) and **aquarium plots** that earn $/sec with offline earnings. |
| No flash | **Rainbow everything:** an animated Rainbow mutation (×10), rainbow tier names, a rainbow Rift zone, "+N ⚡" popping over your head every second, a spinning 3D fish in the catch popup, and fish that bob in their tanks. Also Gold ×2, Diamond ×4 and Glowing ×3 (night). |
| Primitive art | 54 Blender assets (17 fish, 6 rods, the Lurker, dock, stalls, aquarium set, pond plants, trees, rocks, buoys…) in `assets/`. |

## Assets
- **The pack:** `assets/HookedAssets.glb` has 82 meshes (17 fish, 36 world, 19 vertical, 10 story). Each is a single MeshPart under Roblox's 20k-triangle limit, with its own embedded colour texture and normal map.
  - The file is about 33 MB (textures are stored as JPEG to keep it small).
  - The same meshes are also split into 4 smaller packs in `assets/packs/` (`HookedAssets_fish/world/vertical/story.glb`) in case one import is too heavy.
- **Previews:** `assets/fish/preview/_sheet.png`, `assets/world/preview/_sheet.png`, `assets/vertical/preview/_sheet.png`, `assets/story/preview/_sheet.png`.
- **Rebuilding:** every asset can be regenerated:
  - fish: `blender -b -P assets/fish/src/build_fish.py`
  - world: `assets/world/src/build_all.sh`
  - pack: `blender -b -P assets/merge_pack.py`. Set `MERGE_GROUPS=story MERGE_OUT=...` for a partial pack.

  On a fresh machine, Blender's Python first needs numpy: `python3.12 -m pip install --target /tmp/blender_py312 numpy`.
- **Store art:** `art/icon_512.png`, `art/thumb_A.png`, `art/thumb_B.png`. These are rendered from the real fish (`art/render_heroes.py` then `art/make_store_art.py`).

## Import the Blender assets (one-time, about 2 minutes)
1. In Studio: **Home → Import 3D** and pick `assets/HookedAssets.glb`. If it's too heavy, import the 4 files in `assets/packs/` instead.
2. In the import dialog, keep "Import as Model", leave World Forward/Up at their defaults, and set **file dimensions to studs** if asked.
3. **Rename** the imported Model to `Assets` and **move it into `ReplicatedStorage`**. With the split packs, create a Folder named `Assets` in ReplicatedStorage and put all 4 imported models inside it (assets are found by name at any depth).
4. Press Play. The output prints `assets loaded`, and the dock, stalls, trees, tanks, fish, rods and Lurker switch to the meshes.
5. **Check which way things face.** Fish should swim head-first in the tanks, the rod tip should point away from you, and the HOOK LAKE sign's words should face you as you walk from the spawn to the pier. If everything faces backwards, set `Config.ASSET_YAW_DEGREES = 180` (one line; it fixes every asset).
6. **Check the textures:** the meshes should be textured, not grey. If the normal maps came through, the fish scales and wood grain look bumpy up close. If a mesh is untextured, the importer dropped its embedded texture; re-import that group's pack.

**Known asset limits:**
- **No glow:** glowing details (toaster slots, the Lurkerino eye, the meteor's cracks, rocket flames) are painted bright, not emissive. The meteor and core get their glow from a PointLight and a neon core.
- **Chrome reads as plastic:** chrome looks like light-grey plastic.

Without step 3 the game still runs, using built-in stand-in shapes. The tests run that way.

## Get it running
- **Option A:** open `HookedAfterDark.rbxlx` and press **Play**. The map is built at runtime, so the edit view is empty.
- **Option B (recommended for development):** `rojo serve`, then connect from the Rojo plugin.
- Turn on **Game Settings → Security → Enable Studio Access to API Services** to test saving.
- Use the **DEV panel** (Studio only, bottom left): +coins, Power → next zone, give a Rainbow fish, put cash on your pad, skip night/day, a Lurker strike, light all beacons, reset your save. A red error bar appears at the top left if anything errors.

## Core loop and numbers (all in `src/shared/Config.luau`)
- **Power per second** = 1 × rod (×1/2/4/8/16/32) × (1 + rebirths) × 2 with the 2x Power pass.
- **Cast distance** = 15 + 4 × √Power, up to 1300 studs.
- **Income:** each fish earns $/s in a tank, from about $2/s for a Common to $250K/s for the Secret. Selling pays 20 seconds of its income.
- **Aquarium:** 6 base slots, +2 per upgrade, 16 max (20 with the pass). When it's full, **Display** swaps out your weakest fish.
- **Rebirth** needs 50K Power (×4 each time). It resets power, coins and rods, and keeps your fish, aquarium and Index.

**Measured by the 60-minute bot playthrough:**

| Time | Milestone |
|---|---|
| 3.4 min | Oak Rod; Lily Pads reached |
| 8 min | Reed Maze |
| 17 min | The Deep |
| 34 min | The Abyss |
| 54 min | First rebirth |

**Known tuning note:** late in the session, coins pile up faster than there's anything to buy (18.8M after an hour). The next content update should add coin sinks: more aquarium tiers, decorations, more rods.

## Testing
`test/run.sh` runs 45 tests in both Immediate and Deferred modes in about 2–3 minutes (see `test/README.md`). They cover:
- **Pond and terrain geometry:** water, bed, banks, clearance and posts, plus the water fallback.
- **Power and zones:** +1/s, rod multipliers, zone gating of fish and the zone-unlock banner.
- **Aquarium:** display through the UI, income, owner-only collect, slots, upgrades, swapping, visibility to visitors and offline earnings.
- **Mutations:** odds and the rainbow animation.
- **Everything from v3:** saving, session locks, purchases, quests, beacons, leaderboards, the Lurker, anti-exploit, Studio tools and layout on 4 screen sizes.
- **Asset loading:** a simulated imported pack is used by the world, tanks and Lurker.
- **A 60-minute bot economy run.**

## Monetization (IDs go in `Config.GamePasses` / `Config.Products`)
- **Passes:** 2x Power (299), 2x Money (299), Bigger Aquarium (199), Auto-Reel (249), Bigger Bag (99), VIP (199).
- **Products:** Power Surge (15 minutes of power, 99), Server Luck Boost (149), Golden Bait ×5 (79), coin packs scaled to your income (49/149/449), Bag Rescue (25).
- **No paid random items:** every odd, including mutations and minimum distances, is shown in the Index.

## Before you publish
- **Content maturity questionnaire:** fill in fear/jump-scare content.
- **Sounds:** paste sound IDs into `Config.Sounds` (empty = silent).
- **Icon and thumbnails:** upload `art/icon_512.png` plus `art/thumb_A.png` and `art/thumb_B.png`, and A/B test the two thumbnails.
- **Experience title:** use the +1 format, e.g. **"+1 Cast Power Every Second 🎣🌈"**, so it shows up next to the trending +1 games.
