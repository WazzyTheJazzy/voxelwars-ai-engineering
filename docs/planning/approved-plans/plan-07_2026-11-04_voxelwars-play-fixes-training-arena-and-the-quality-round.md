# VoxelWars: play fixes, Training arena, and the quality round

## Context
Aiden played the voxel build and sent 20 screenshots of BedWars and Blockverse (both 100+ CCU).

**His small notes:** he can only "auto" in the training grounds, the sword should be one swing, animations should work with jumping, crouching and sprinting, and a keeper's arm and hammer sometimes spin.

**His bigger note:** their assets look more fleshed out, UI and movement animations are high quality, and environments have high quality audio and visuals.

**What I found in the code and in Studio:**

| Area | Today |
|---|---|
| Training yard | Decoration. The hotbar is empty and every server action needs a live match, so all you can do is punch a dummy for -5 |
| Movement | No sprint or crouch exists at all. The Run clip needs speed 17.5 and players move at 16, so most classes never play it |
| Actions while moving | Actions take over the torso, so a swing pops him upright over bent or running legs |
| Keeper spin | Most likely a 160 degree arm twist in `Keeper_Beckon`, up to 69 degrees in one frame. It only plays after 8 s at a prompt, which is why it's "sometimes". Not yet reproduced in Studio |
| Hub | 2,035 parts, only 4 of them meshes, no particles, no sounds in the world. No 3D letters, fire, fog or lit windows |
| Match maps | One per mode, code-built, almost no decor |
| Audio | At most 31 flat one-shots. No music, ambience, swing, hit, block or scripted footstep sounds |
| UI motion | Panels and tabs snap. Only rewards animate. No hover motion |

**His decisions:**
- Hub mood is autumn dusk, not Halloween. Matches stay in bright daylight.
- Ctrl sprints and Shift crouches.
- Training is open to everyone, with every class free to try there.
- First person gets a visible hand.

## Rules for the whole round
- **Publish stays safe.** A new `Theme.Polish.Enabled` (Studio only until he says) gates all of this, like the two voxel switches. A publish at any time keeps today's live look. The new hub is built in `ServerStorage.MapV2` and swapped in at server start only with the switch on.
- **Combat numbers don't change.** Swing timing, hitboxes and damage stay as they are. Sprint and crouch are the only new gameplay.
- **Our own art, in our own style.** The references set the quality bar. We copy no assets or names.
- **Not in this plan:** events, battle pass, clans, daily tasks, extra maps per mode, new products or prices.

## Slice 1: Feel fixes
**One swing**
- Keep one entry in the swing list (`Config.luau:811`), using a clip other than the weak Swing_2. The designer picks it from the strips.
- Fast clicks restart the clip every 0.2 s, which the combo was hiding, so restarts blend from the current pose.

**Keeper spin**
- Reproduce it in Studio first.
- Remove the twist at `tools/anim/pack_clips.py:480,486` and hold the hammer steady from its grip instead.
- Soften the 78 degree roll in the Hammer loop (`pack_clips.py:560-561`).
- Make `KeeperAnswer` fade rather than pop (`AnimationPlayer.luau:1140`).
- Add a per-frame rotation limit to `tools/anim/check_pack.py`, so this can't return unseen.

**Sprint and crouch**
- **Sprint:** tap Ctrl and it stays on until you stop moving or crouch. About 1.3x speed. Tapping also avoids Ctrl+S and Ctrl+W firing Studio shortcuts during a test.
- **Crouch:** hold Shift. About 0.45x speed, lowered stance, and you can't walk off an edge, as in Minecraft. This edge guard is my addition, because it makes bridging work.
- **Phones:** two on-screen buttons.
- **Shift lock:** moves off Shift, to another key if the engine allows, otherwise off.
- **Server:** a new rate-limited `Move_Stance` remote. The server checks the player, sets WalkSpeed on top of the class speed (clamped as in `LoadoutService.luau:74-75`), and sets a `Stance` attribute other clients read. It resets on death and respawn. Bots don't sprint.

**Movement animation**
- New clips: Sprint, Crouch_Idle, Crouch_Walk (today's Sneak legs don't step), better Jump and Fall.
- Stride speed follows real speed, so feet don't slide.
- A light lean into turns and acceleration on every rig.
- `compose` (`AnimationPlayer.luau:352-372`): upper-body actions stop owning the root outright. They keep Base's height and lean and add their own turn on top, so a swing while crouching stays crouched.
- `AnimationData` goes in by .rbxmx and Insert from File, as last round.

**First-person hand**
- New `Controllers/ViewModel.luau`: a client-only arm and held item under the camera, shown when zoomed in. It follows the hotbar and the player's skin.
- About 8 small motions (idle sway, walk bob, swing, mine, place, eat, equip, bow) in a new small data module.

## Slice 2: Training arena
**Entry:** a clear TRAINING gate at the yard. A rate-limited `Training_Enter` calls `MatchService.Start` (`:621`) with a new private `Training` mode, left out of `MODE_ORDER` so it's never queued. One arena per player, up to 4 per server (a Balance value). Over that, you get a "Training is full" message. Leave with the existing `[L]`.

**In the arena:**
- 999 of every resource, unsaved.
- Item Shop and Upgrades keepers, generators, and a build and break area with a void edge.
- A bed, a Sky Wars chest, and a row of dummies by armour tier.
- A panel to give any of the 37 items directly, because the shop catalog lacks bow, knife, shovel and steak.
- CHANGE CLASS for all 8 classes, applied here only and never saved.
- RESET DUMMIES, a toggle for a bot that fights back, and a DPS meter (total, DPS, time) from the `Damage` event (`CombatService.luau:118`).
- **Studio only:** a clip viewer for all 70+ clips, and a sound board.

**Reused:** `Kit.Island`, `ShopService.CreateKiosk`, `InventoryService.Give`, `SpawnPlayer`, `SetBuildBounds`, `CanBuy` and `GrantPurchase` from `BedWars.luau`, and the generators once exported from `BedWars.luau:65,97`. Dummies are stand-still bots in their own pool, so they never use up the 16 that queues need.

**Nothing leaks into saves.** A `NoRewards` flag skips `RewardService.OnMatchEnded`, `Match.AddKill` and the Wins path in `Match.End`, and no bots-joining message plays. The class override never writes the profile. A check compares the whole profile before and after.

**Gate A: he plays Slices 1 and 2 and sends notes.**

## Slice 3: UI motion
New shared helpers in `UIKit` (`OpenPanel`, `ClosePanel`, `BindHover`, `Stagger`), using the `Theme.Motion` values that exist but go unused.
- **Panels:** scale and fade in over a dimmed background, and leave quickly.
- **Hover:** lift, glow and a tick sound.
- **Tabs:** sliding underline and a content cross-fade.
- **Lists:** cards pop in one after another, capped so long lists don't drag, and only on open or tab change, never on a refresh.
- **HUD:** PLAY pulses, badges bounce, toasts and kill feed lines slide, the XP bar fills smoothly.
- Applied across `MetaUI`, `ItemShop`, `MatchHud` and `WalletDisplay`. Reduced motion is respected.

## Slice 4: Audio
| Group | Sounds |
|---|---|
| Music | Hub dusk loop, match loop, smooth fades between them |
| World, in 3D | Wind and crickets, fire crackle, portal hum, generator hum, the upgrade keeper's hammer clinks on his clip |
| Character | Footsteps by material, jump, soft and hard landing, hurt, death |
| Combat | Swing, sword and fist hits, armour clink, bow draw and release, arrow hit |
| Blocks and items | Place, break and mining by material, eat, equip, generator pickup |
| UI | Hover, click, panel open and close |

- `SoundGroups` for mixing, plus music and sound toggles. The toggles last one session, because saving them would change the player data.
- Source: Roblox's free Creator Store library (APM, ProSoundEffects).
- **I can't hear anything,** so every pick is by listing until Aiden checks it. The sound board lets him audition every row and name the bad ones.
- ForgeGUI can generate and publish audio to his account, but it costs credits. I'd use it only for gaps, and only with his OK.

## Slice 5: The world, with a look gate first
**Asset kit:** voxel meshes from `tools/models/make_voxels.py`, using the same palette and import route as the items. Meshy stays unused, because its last blocky test showed little gain.
- **Nature:** autumn trees with chunky leaf clusters, rocks, grass tufts, flowers, pumpkins, hay.
- **Buildings:** timber-frame kit with roofs, gables and windows, plus stairs, fences, awnings, banners, carpets with gold trim.
- **Light:** lantern posts, hanging lanterns, braziers. Glowing panes are separate Neon meshes, because a tinted textured mesh renders black.
- **Signs and statues:** big 3D words (PLAY, SHOP, CHESTS, TRAINING and the rest), and 6 mode statues on pedestals with live player counts that join that mode's queue.

**Dusk lighting**
- A new `AutumnDusk` preset beside `GoldenHour` (`MetaConfig.luau:146-231`), with a real skybox and thicker fog.
- Hub and matches share one server, so lighting moves to the client (from `LobbyService.luau:294-300`): dusk in the hub, day in matches.

**Motion and effects:** fire, embers, ground fog, fireflies, swaying banners, all within a budget and reduced on low-end devices.

**Keep working:** prompts, `NpcSpot`, waypoints and spawn keep their names, so scripts don't change.

**Assumption to confirm at the gate:** studs stay on ground and floors only. On logs and walls the big rings look stamped, as the yard shows today.

**Gate B: the plaza, PLAY sign and one stall at dusk, in Studio.** The rest of the hub waits for his yes.

**Then:** classes hall, library, garden, shop, upgrades, locker, chest stage, yard, island underside.

## Slice 6: Match maps
A decor pass on all 6 modes from the same kit, around the play area: trees, lamps, flowers, banners, distant islands, Bed Wars generator shrines, Duels stands, Murder Mystery room dressing. Decor is never breakable and stays out of `BlockFolder`, and block rules and bot paths must not change.

## Slice 7: Class gear
Each of the 8 classes gets 2 or 3 voxel gear pieces (Knight helm and shield, Miner hard hat and lamp, Medic bag and so on), so they look as distinct as BedWars kits on cards, statues and in play.

**Gate C: full sign-off.** Then he decides on turning the switches on and publishing.

## Who does what
- **experience-designer:** clips, asset kit, audio picks.
- **luau-scripter:** the only script writer.
- **world-builder:** hub and map decor.
- **luau-reviewer:** reads each slice.
- **roblox-playtester and computer-player:** at sign-off.
- **Agents run one at a time,** because this is the largest round yet and parallel waves hit the weekly limit before.
- **Computer use:** the same grant as this session: Import 3D, Insert from File, File > Save. Never Publish. If a game is in front, I leave Studio alone.

## Critical files
Under `T-Interactive/games/voxelwars/`:
- **New in `src-mirror/`:** `Controllers/ViewModel`, a stance controller, a lighting controller, `Modes/Training`, `Services/TrainingService`, training panel and HUD scripts.
- **Edit in Shared:** `Config`, `MetaConfig`, `Theme`.
- **Edit in Controllers:** `AnimationPlayer`, `Interact`, `UIKit`, `MetaUI`, `ItemShop`, `MatchHud`, `Sfx`.
- **Edit in Services and Modes:** `MatchService`, `RewardService`, `LoadoutService`, `CombatService`, `BotService`, `LobbyService`, `ShopService`, `Modes/BedWars` and the other mode files.
- **Tools and world:** `tools/anim/pack_clips.py`, `check_pack.py`, `tools/models/make_voxels.py`, new chunks in `world/`, `art/`, `content/assets.json`.
- **Test and records:** `ServerStorage/VoxelTest/MetaHarness`, `state.json`, `buglist.md`.

## Verification
- **New harness checks, controls run first where they can fail:**
  - One swing, with damage and timing unchanged.
  - Stance speeds, clamps, reset on death, rate limit, edge guard.
  - All 5 actions across idle, walk, sprint, crouch, jump and fall: the torso keeps Base's height.
  - Clip rotation limit: the old Beckon must fail it, the new one pass.
  - Training entry, refusals and the 4-arena cap. Placing in the hub is still refused.
  - **Training economy: no change to the saved profile after kills and exit.**
  - All 37 items given and used. A class trial never saves, and an unowned class is still refused outside Training.
  - DPS meter against `Damage` events.
  - First-person hand on and off, with nothing left behind.
  - Panels survive open and close spam, and input still works.
  - Every sound loads, with no leaked Sound instances.
  - Lighting right in hub, match and cutscene, and restored after.
  - `MapV2` has every prompt, NPC spot and waypoint. Map decor doesn't block bots or building.
- **Regression:** C01-C57 and the new checks in one session, plus a forced-off session showing today's look and map. Wallet restored.
- **Measured:** GraphicsTexture under 160 MB (about 90-98 now), parts under 5,000, `AnimationPlayer` ms, frame time at the plaza.
- **Pipeline:** mirror, `foreman mirror-gate` clean, review PASS each slice, handlers audited by hand (gate blind spot, buglist #21), playtester PASS.

**Only Aiden can judge:** feel at speed, all sound, a real phone, a second real player.

## Risks
- **Phones:** dusk readability and the cost of meshes, particles and sounds can't be measured here, and the low-end path rarely triggers (buglist V9). A real phone test is needed before the switch goes on.
- **Sprint changes balance:** bots at 14 fall further behind, and escapes get easier. He judges it in Slice 1.
- **The world swap is the riskiest step:** many scripts find things by name. The name check and the forced-off session cover this, and the old `Map` stays until he signs off.
- **Sound picks are blind,** so expect a swap round after he listens.
- **Size:** he can stop after any gate and keep what's done.
- **Rollback:** the switch restores today's look, and scripts revert with git. Old assets stay in the place until sign-off.
