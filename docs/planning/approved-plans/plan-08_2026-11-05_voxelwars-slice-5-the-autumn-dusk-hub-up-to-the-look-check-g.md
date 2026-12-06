# VoxelWars Slice 5: the autumn dusk hub, up to the look check (Gate B)

## Context
You chose "Start the world". This is the plan's next slice and the biggest part of your note that other games' assets and environments look more fleshed out. The hub is 2,011 parts, only 4 of them meshes, lit by one golden-hour setting shared with matches.

This plan has two stops. You first see a Blender style check of 4 modelled pieces. Then I build a sample in the game, the plaza, a PLAY sign and one stall at dusk, and stop for your yes. The rest of the hub waits for that yes.

**What mapping the hub changed from the first plan:**
- **There is no PLAY sign today.** PLAY exists only as a HUD button. The new one goes above the arena portal, which stands in the middle of the plaza and faces the spawn, so it's the first thing you see.
- **Dressing the old map instead of replacing it.** The first plan swapped in a whole new map. Many scripts bind to `Workspace.Map` once at start and find things by exact name and tag, and tagged parts stored in ServerStorage could feed those scripts by mistake. So `Workspace.Map` stays and keeps every working part. The new art sits in `ServerStorage.MapV2`, which has no gameplay tags. At server start, only with the Polish switch on, it moves into the map and the old decoration in finished zones is removed.
- **The world chunks no longer match the live map.** Positions and keeper looks have drifted (the Shop prompt, for one), so anything kept is read from the live place, not from the old chunks.
- **First stall: Locker.** It's beside the spawn, visible straight away, and has the least to break: only its keeper spot and prompt are read by code.

## Rules
- **Publish stays safe.** With Polish off nothing here runs. The kit's templates live in `ServerStorage.WorldKit`, not `ReplicatedStorage`, so live clients download nothing new.
- **Old map stays saved.** Removal happens at run time only, so the switch restores today's look, and sign-off decides when old parts can go.
- **Gameplay doesn't change.** Prompts, keeper spots, waypoints, spawn, boards, class bays and the portal keep their names, tags and attributes. Keepers and the Training gate stay at their current positions. Match rules and combat numbers are untouched.
- **Own art, modelled in Blender.** You chose hand-modelled, smoother assets. They're rounder low-poly shapes with painted textures, made through the open Blender, with every script kept in the repo so they can be rebuilt. `make_voxels.py` and the frozen item meshes aren't touched. No Meshy or ForgeGUI credits.
- **Studio clicks.** You've OK'd me pressing Import 3D and File > Save, never Publish. The dialog will ask once more. If a game is in front, I leave Studio alone.

## Steps

### 0. Save what's waiting
The shop scroll and generator fixes aren't saved in Studio yet (last save line 17:11 UTC; fixes came after). The grant names Studio's old build, so I ask for the new OK first, then save and confirm from the log.

### 1. Style check in Blender: you see it first (experience-designer)
Smoother assets are the one real look risk, because your items and characters are blocky. So before the full kit:
- Model 4 pieces: an autumn tree, a timber wall section with a roof, a lantern with a glowing pane, and the PLAY word in our own lettering.
- Stand them beside your existing blocky character and sword, imported from `art/blender/` and `art/models/`, in a dusk Blender scene.
- Render 2 stills and send them to your phone. **I stop for one reply: yes, or what to change.**

### 2. Asset kit, Gate B pieces only (experience-designer)
After your yes, about 35 meshes, modelled through Blender and rebuilt from a new `tools/world/make_world_kit.py`:
- **Nature:** 3 autumn trees (trunk plus layered leaf clusters in orange, red and yellow), rocks, grass tufts, flowers, pumpkins, hay.
- **Buildings:** timber-frame kit with bevelled posts and beams, plaster panels, shingled roof slopes, gable, window, plus stairs, fence, awning, banner, carpet with gold trim.
- **Light:** lantern post, hanging lantern, brazier. Glowing panes are separate Neon meshes, because a tinted textured mesh renders black.
- **Big 3D words:** PLAY and LOCKER.

**Budgets, which the script enforces:** one shared painted atlas of up to 2048 px (`art/world/world_atlas.png`); about 1,500 triangles for a tree or word, about 500 for a building piece; 60,000 triangles for the whole sample as placed.

Objects export as named FBX batches with a manifest. A generated filing chunk puts templates in `ServerStorage.WorldKit`. The designer also writes the `AutumnDusk` numbers and the effects spec. Canopies keep the `_CanopyLow` name so the falling leaves find them. I look at the contact sheet before importing.

### 3. Skybox and imports (me)
- Render a 6-face dusk sky with low sun and clouds in Blender, as our own art, with no credits.
- Upload the 6 faces and the atlas to your account with the Studio upload tool.
- Import the FBX by Import 3D, run the filing chunk, and check that existing items and meshes are unchanged.

### 4. Dusk and dressing code (a fresh luau-scripter)
- **`AutumnDusk` preset** in `MetaConfig.luau`, beside `GoldenHour`, with sky and thicker fog.
- **New `Controllers/HubLighting`**, client only, Polish only, following the `Mode` attribute: dusk in the hub, `BrightNoon` in matches and Training. `GoldenHour` during the chest cutscene (`CutsceneHidden`), because the Vault was tuned for it. The swap happens under the wipe. The server keeps writing today's preset, so check C43 and the off path stand.
- **New `Services/HubDress`**, server only, required in `Main.server.luau` before `LobbyService.Init` under Polish. A Theme row lists finished zones (`Plaza`, `LockerBooth`). For each one it removes decoration except a keep-list of working parts, then moves in `MapV2.<Zone>`. Zones not listed stay exactly as they are.
- **Effects** added to `HubFx.luau`: fire on braziers (tagged `AudioFire`, so their crackle needs no audio code), embers, ground fog, fireflies, banner sway. Hub only, with counts in Config and fewer on low-end devices. Open bug V9 stays open: phones on Automatic still count as not low-end.
- At this touch: T35, moving C110's expectations into the probe and rerunning on real fires. T34 too if `UIKit.luau` is touched.

### 5. Build the sample (world-builder)
New chunks in `world/`:
- `50_v2_lib.luau`: places kit clones in `MapV2`. Each chunk rebuilds its own zone.
- `51_v2_plaza.luau`: PLAY above the portal, trees, lanterns, carpets, braziers, banners.
- `52_v2_locker.luau`: timber stall with roof, awning, LOCKER word, lanterns. Keeper spot and prompt stay put.

Solid things get simple invisible collision boxes, and nothing blocks a walkway, prompt or waypoint.

**Assumption to confirm at the gate:** studs stay on ground and floors only.

### 6. Check, review, save (me, luau-reviewer)
Read the code and hashes through the MCP, mirror, run `mirror-gate`, get review to PASS, press File > Save, confirm from the log, record in `state.json` and `buglist.md`, then commit and push.

### 7. Gate B: you look
Dusk stills in play from the spawn, the plaza and the Locker go to your phone, then you play it in Studio. Only the plaza and Locker are new at this point, and the rest of the hub is the old build under dusk light. Mode statues aren't in this sample. **I stop here.**

## After your yes (a separate go-ahead, not in this approval's work)
- **The rest of the hub:** classes hall, library, garden, shop, upgrades, chest stage, yard, boards, spawn, walkways, island underside.
- **6 mode statues** with live player counts that join queues.
- Then Slices 6 and 7 and sign-off. You can stop after any gate and keep what's done.

## Critical files
Under `T-Interactive/games/voxelwars/`:
- New `tools/world/make_world_kit.py`, a sky tool and a sheet renderer; new `art/world/` (FBX batches, manifest, atlas, stills, sky faces); `content/assets.json`, `art/upload*.json`
- `world/49_file_worldkit.luau` (generated), `50_v2_lib.luau`, `51_v2_plaza.luau`, `52_v2_locker.luau`, `world/README.md`
- In Studio: `MetaConfig`, `Theme`, `Config`, `Main.server`, `ClientMain.client`, `HubFx`, new `HubDress`, new `HubLighting`, `MetaHarness`/`TrainingHarness`/probes
- Records: `state.json`, `buglist.md`, `reports/v1/`, `ui/CONTRACT-polish.md`

**Reused:** `HubFx`'s pick-up-as-it-streams pattern, `_CanopyLow`, the `AudioFire` tag, `AudioWorld`'s portal and fire seeds, `RewardFx.IsLowEnd`, `MatchService`'s `Mode` attribute, `CutsceneHidden`, `LobbyService`'s `setProps` and owned-effect pattern, the shape of `make_voxels.py`'s `write_filing_chunk` and manifest.

## Verification
New checks from C114, controls first where one can fail:
- **Switch off:** `Workspace.Map` byte-for-byte as saved, nothing moved, no `HubLighting`, no new effects, today's lighting. Plus a Voxel3D-off boot.
- **Contract:** after dressing, every tag, name and attribute from the mapped list is present with the same values, and the `MetaHarness` zone and tag counts hold. Control: remove a keep-list entry and it fails.
- **Walking:** real keys from spawn to the portal and Locker prompt, each prompt opening its panel; hub bots reach their waypoints; nobody is stuck on a collision box.
- **Lighting:** hub dusk, queue, match day, Training day, back to the hub, a cutscene and back, 20 quick flips ending right, a death and respawn. The server's Lighting never changes.
- **Effects and audio:** counts stay within budget, nothing runs in a match, the low-end path is lower. Brazier fire crackles via the tag, and portal hum and leaves still work.
- **Cost:** parts under 5,000 (aim under 3,000 at the end of the hub), GraphicsTexture under 160 MB, frame time at the plaza, before and after.
- **Regression in one session:** C43, C65, C83, C94, C100, C110, C111, C112 and the Training entry.
- Wallet and level the same, clean console, Studio ends in Edit.

**Only you can judge:** how dusk looks and feels. **Not proven at this gate:** a real phone, where dusk readability and cost can't be measured here, plus a live server and a second player.

## Risks
- **Dusk readability on phones** and the low-end path remain untested until a real phone test before the switch goes on.
- **Style mismatch:** smooth assets next to blocky items and characters. That's why you see the style check before the full kit is built.
- **Cost of smoother meshes:** more triangles and texture memory than voxel blocks. The kit has budgets, and the cost check measures them, but a phone can't be measured here.
- **Imports:** a smooth mesh needs its shading normals to survive Import 3D, and real collisions use invisible boxes. Both get checked on the first four pieces.
- **Vault under dusk:** the cutscene swaps back to `GoldenHour` to avoid retuning it.
- **Usage:** 49% of the week is used, with 3 days to reset. Agents run one at a time. The sample is modest, and the full rollout is the costly part, so I'd check usage again at the gate.
- **Rollback:** Polish off restores today's look, scripts revert with git, and `MapV2` and `WorldKit` can be removed from the place.
