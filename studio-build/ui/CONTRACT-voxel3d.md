# VoxelWars voxel 3D round: build contract

Written by the Game Master, 2026-11-03. Plan: `C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md`. These names are final. If one has to change, it changes here first and the Game Master is told. Aiden's choices: items are **3D voxel**, not cartoon. The cutscene is a **vault room with the player's own character**. The chest is voxel too, in the same colours as the current chest art.

**Publish safety.** Aiden may press Publish at any time. Both switches below are `RunService:IsStudio()` until sign-off, so a live server keeps today's visuals. With a switch off, the code path is exactly today's.

## 1. Models (`ReplicatedStorage.Assets.Models`)

Output of `tools/models/make_voxels.py` (Blender 5.1, headless):
- `art/models/batch-<n>.fbx`: the meshes for one import, about 30 per file.
- `art/models/voxel_palette.png`: the one shared texture, 1024 px.
- `art/models/manifest.json`: per mesh `{ key, batch, kind, voxels:[x,y,z], sizeStuds:[x,y,z], centre:[x,y,z], parent?, part? }`. `centre` is the mesh's bounding-box centre in the model's own space, in studs, so filing never depends on how the importer centres a mesh.
- `art/models/contact-sheet.png`: every model rendered at a three-quarter angle with its key under it.

Filing: `world/41_file_models.luau` (generated from the manifest) moves each imported MeshPart into `Assets.Models`, sets `Size` from `sizeStuds`, `TextureID` from `Theme.Art.VoxelPalette`, Anchored true, CanCollide, CanQuery and CanTouch false, Massless true, CastShadow false, Material SmoothPlastic, Color white.

| Name | Instance | Notes |
|---|---|---|
| `<IconKey>` (`Upgrade_StartBlocks`, `Item_Steak`, `Res_Iron`, `Mode_BedWars`, `Slot_Head`, `Cos_Title_Starter`, ...) | MeshPart named exactly the key | Key spelling comes from `art/icons/icons-v3.json` |
| `Chest_Wood`, `Chest_Gem` | Model, PrimaryPart `Body` | MeshParts `Body`, `Lid`, `Lock`. `Body` carries Attachments `Hinge` (lid hinge line, X axis across the back top edge), `Mouth` (centre of the open top), `LockSeat` (front of lid). `Lid` closed pose is the model's rest pose. Authored 6 studs wide, 4 deep, 4.6 tall, with the lid seam 2.6 above the base, so a 6-stud character can reach the lid. Only the Gem chest has gems. |
| `Head_<Id>` hats | MeshPart | Imported. |
| `CapeMesh_<Id>` (7, one per `Cape_` row, opaque) | MeshPart | `art/models/batch-4.fbx`. `Cape_Voxel` stays unused: a tint on a textured MeshPart renders black (checked 2026-11-03). The saved `Cape_<Id>` Models stay as they are until these are filed. |

**Every filed mesh has a rest rotation of 180 degrees about Y** and a `PivotOffset` that puts its pivot at the model origin with identity rotation, because the importer puts the model's front on +Z. Move models with `PivotTo`, never a bare `CFrame =`.

Blocks use no model: `InventoryService`'s textured cube builder, moved to a shared module if the client needs it. Skin, Hair and Eyes items and class portraits use a rig (section 3).

Voxel look: 1 voxel = 0.2 studs on the 16-grid items. Automatic models read the 16x16 art from `art/icons/atlas-v3.png` (64 px cells, 4x nearest, rects in `icons-v3.json`), drop the black outer outline, and give each remaining pixel depth by its distance from the silhouette edge, mirrored front and back. Every voxel face maps to a palette cell with a soft edge so the cubes read; up-facing faces on chests and blocks-like shapes also carry a stud. No cartoon outline.

## 2. Vault (`ReplicatedStorage.Assets.Vault`)

Model built by `world/40_vault.luau`. At most 300 parts, all Anchored, CanCollide, CanQuery and CanTouch false. The script turns CastShadow off on the shell at run time, because world lights and the sun's shadow reach the screen 10 to 20 s after the cut. Fully enclosed interior of about 44 x 26 x 34 studs (W x H x D), so no sky shows through. Origin (`PrimaryPart` = `Origin`, invisible) is the floor centre. Voxel-built: stone-brick walls, gold-banded pillars, stud floor, a stepped pedestal, wall torches, shelves of gold stacks and small closed crates for depth. It must read as a treasure vault and suit the Minecraft-proportioned character. The colour palette is neutral: warm stone and gold, no rarity colours saved anywhere.

Named children (Parts unless stated; all invisible and size 1 unless stated):

| Name | Meaning |
|---|---|
| `Origin` | floor centre, PrimaryPart |
| `Anchor_Chest` | CFrame where `Chest_*`'s pivot (base centre) sits, on a low pedestal 0.6 studs high. The chest's front faces -Z, and every camera sits on the -Z side looking +Z |
| `Anchor_Character` | feet of the character, at the chest's front-left corner as the camera sees it, about 2 studs from the corner, on the floor beside the pedestal step, turned 45 degrees toward the chest so the face reads from the cameras. The character is 6 studs tall. At `ItemLand` the script turns the rig to face the camera |
| `Anchor_ItemRest` | where the item hovers at the end frame, above the chest and toward the camera |
| `Cam_Wide`, `Cam_Medium`, `Cam_Close`, `Cam_Crane`, `Cam_End` | camera CFrames (the part's CFrame is the camera), all framed for 16:9 |
| `Torch_1` ... `Torch_6` | visible torch models or parts; each holds a `Flame` ParticleEmitter (Enabled false) and a `PointLight` named `Glow` (Enabled false, warm) |
| `RoomLight_1` ... `RoomLight_4` | unused since 2026-11-03: rarity reaches the room as a ColorCorrection tint (`Theme.Cutscene.Effects.RoomTint`). Remove them when the Vault is next built |
| `ChestKey` | SpotLight holder aimed at the pedestal, `SpotLight` named `Key`, neutral warm, Enabled true |
| `FloorKick` (Folder) | up to 12 floor plates that hop on the chest's impact |

## 3. Client modules (`StarterPlayerScripts/Controllers`)

**`RigPreview.luau`**: takes over `MetaUI:550-588`.
- `RigPreview.Clone(look: any?): Model` clones the local character, strips scripts, applies `CharacterSkin.Apply`, then `look` if given (a class `Look` or a `Cos_` row).
- `RigPreview.Show(viewport, world, model, camRow)` / `RigPreview.Clear(viewport)`. Closing the Locker must call Clear; re-rendering must not re-clone when the look has not changed.

**`Icon3D.luau`**:
- `Icon3D.Mount(host: ImageLabel, key: string, opts: { Motion: string?, Priority: boolean? }?): boolean` puts a pooled ViewportFrame on the host; the host's image shows until the model is ready. Returns false when the key has no model, so the caller keeps the image.
- `Icon3D.Release(host)`, `Icon3D.BindTree(root)` (mounts every ImageLabel with an `IconKey` attribute), `Icon3D.ReleaseTree(root)`, `Icon3D.Debug()` returning `{ live, animating, pooled }`.
- `UIKit.SetIcon` reaches it through a hook set at Init, because UIKit must not require Icon3D.
- One Heartbeat loop. Budget in `Theme.Voxel3D`: `MaxAnimating = 6`, `LowEndMaxAnimating = 2` (`RewardFx.IsLowEnd`). Hovered or selected first, then the rest take turns for `TurnSeconds`.
- Each viewport: `Ambient` and `LightColor` from `Theme.Voxel3D`, a three-quarter camera fit from the model's size. Viewports show no particles, beams, lights or SurfaceGuis, so the design must never need them.

**`PropClips.luau`**: `PropClips.Play(model, clipName, { Loop: boolean?, Speed: number?, OnEvent: ((string) -> ())? }) -> stop()`. Plays `Shared/PropClipData.luau`, tracks per part: position, rotation, scale, relative to the model's rest pose, setting `CFrame` and `Size`. Client only, anchored parts only.

**`AnimationPlayer.luau`** additions: `AnimationPlayer.Play(model, clipName, { Loop: boolean?, Layer: string? }) -> stop()` public; a missing clip warns once and returns a no-op, so code can ship before the clips.

**`ChestCutscene.luau`**:
- `ChestCutscene.Start(data, row, staging, hooks) -> boolean`. Returns false if the stage or chest model is missing; `Rewards` then plays the existing 2D storyboard.
- `ChestCutscene.SkipToEnd()`, `ChestCutscene.Stop()`. `Stop` is idempotent and safe from any state.
- `Rewards.luau` keeps the queue, wallet hold, tap to skip, text and buttons. The GUI's 2D Dim, Crate, Item, Glow, Rays, Rainbow and Beams stay hidden while the cutscene runs.

Stage placement: clone `Assets.Vault` once, cached, parented under `workspace.CurrentCamera` only while playing, at `Theme.Cutscene.StagePosition` (0, 5000, 0). `SoundService:SetListener` stays Camera. Post effects under the camera, never in Lighting: reuse `RewardFx.PostPulse`, add a ColorCorrection and a DepthOfField for the scene (none on low-end).

Storyboard: seconds in `Theme.Cutscene.Times`. Up to `LidOpen`, nothing may read the rarity, item or refund.

| Key | Sec | What happens | Clips |
|---|---|---|---|
| Wipe | 0.00 | Stud-tile wipe over the screen, hide HUD and panels, cut to `Cam_Wide`, freeze controls, torches light one by one | `Cut_WalkIn` |
| Drop | 0.30 | Chest falls onto the pedestal; on landing: dust, FloorKick hop, camera kick, the character flinches | `Chest_Drop`, `Cut_Recoil` |
| Rattle | 1.00 | Move to `Cam_Medium`, the character takes the lid, chest rattles three times, escalating, lock glows neutral gold | `Chest_Rattle`, `Cut_LidHeave` |
| LidOpen | 2.20 | Lock pops, lid bursts open with overshoot, white flash, `Cam_Close` | `Chest_Burst` |
| Stage | 2.30 | The room takes a tint of `staging.Glow` (`RoomTint.Share`); `staging.BeamCount` Beam shafts from `Mouth` (rainbow when `RainbowBeams`); particles by `staging.Sparkles`; `RewardFx.PostPulse(staging.BloomPeak)`; Legendary and Mythic add a shockwave ring and flying voxel cubes from a pool | |
| ItemRise | 2.60 | The real item (section 4) rises from `Mouth` spinning, camera moves to `Cam_Crane` | |
| ItemLand | 3.40 | Item settles at the raised hands, sparkle burst, reveal sound. New: `Cut_HoldAloft`. Duplicate: `Cut_Shrug` and refund coins fly | `Cut_HoldAloft` / `Cut_Shrug` |
| RarityPop | 3.80 | Name and rarity text pop (existing GUI), move to `Cam_End` | |
| End | 4.30 | WEAR and NICE; item keeps turning at `Anchor_ItemRest`; cheer loop by rarity (Common to Rare `Cut_CheerSmall`, Epic and up `Cut_CheerBig`) | |

**Honesty rules, unchanged and checked by C50:** same frames, sounds, shake and length for all rarities before LidOpen. Only the real item and refund show. No near-miss, no fake items. Tap skips from `Times.SkipFrom` = 0.2 s. `Theme.Reveal.Times.End` is what `CrateService` reads, and `CrateService.luau` must not change: with `Cutscene.Enabled` that value must equal `Cutscene.Times.End`, and the 2D storyboard (the fallback) keeps its own 2.3 s end through a separate row.

**Exits:** NICE, WEAR, timeout, a match starting (`Mode` set), the character dying or respawning, a new Roll and any error all run `Stop`: restore CameraType, CameraSubject, FieldOfView, HUD, panels and controls, remove the stage, post effects, the rig clone and all sprites. The whole storyboard runs under pcall; an error goes to `Stop`, then the 2D end frame shows the result, so a paid roll always shows.

**Device rules:** under `RewardFx.IsReducedMotion` no camera kick, shake or flash. On low-end, half the particles, no flying cubes, no DepthOfField. Camera distance adapts to `ViewportSize` so the chest and character fit at 844x390 and in portrait.

## 4. What rises from the chest

| Slot | 3D item in the cutscene |
|---|---|
| Head | `Head_<Id>` model; until those exist, the saved `ServerStorage.Cosmetics.Head` shape copied to `Assets.Models` |
| Cape | `Cape_Voxel` tinted by row Color, or the saved cape copy until then |
| Skin, Hair, Eyes | a Head part from `RigPreview` wearing it |
| NameColor, Title, KillMessage, DropTrail, Frame | `Cos_<Id>` mesh |

A row with no model shows its existing icon on a BillboardGui and warns once.

## 5. Clip names

Character clips join `AnimationData.luau` through the existing path: `Cut_WalkIn`, `Cut_Recoil`, `Cut_LidHeave`, `Cut_Stagger` (played at `LidOpen`, 1.2 s, thrown back by the burst, recovers and watches the item rise), `Cut_HoldAloft` (L), `Cut_CheerSmall` (L), `Cut_CheerBig` (L), `Cut_Shrug`, `Class_Brawler`, `Class_Builder`, `Class_Miner`, `Class_Scout`, `Class_Knight`, `Class_Forager`, `Class_Medic`, `Class_Tank` (all L). (L) = loops.

Prop clips in `Shared/PropClipData.luau`, authored on the Body, Lid and Lock objects in Blender: `Chest_Drop`, `Chest_Rattle`, `Chest_Burst`, `Chest_IdleBreath` (L). Clip events: `Land` (Drop), `RattleTick` (Rattle), `LockPop`, `LidOpen` (Burst).

## 6. Theme rows and sounds

`Theme.Voxel3D = { Enabled, MaxAnimating, LowEndMaxAnimating, TurnSeconds, Ambient, LightColor, LightDirection, Motions = { Spin, Bob, Swing, Bounce, Flap, Wobble }, KeyMotion = { [iconKey] = motionName } }`.
`Theme.Cutscene = { Enabled, StagePosition, Times, CamMoves, Effects }`. `Theme.Art.VoxelPalette`. Sound rows in `Meta.Audio`: `ChestDrop`, `ChestRattle`, `LockPop`, `LidBurst`, `ItemRise`. Every new asset id goes in `content/assets.json`.

## 7. Saved GUI

`ui/30-icon3d.luau` sets an `IconKey` attribute on saved icons by name, idempotent. First slice: Upgrades (6) and Chests cards (2, keys `Chest_Wood`, `Chest_Gem`, model-keyed). Classes portraits use `RigPreview` with `Class_<Id>` clips, and the 24 kit chips read from `Meta.Classes.Rows[id]` rather than the stale list in `ui/03:13-20`.

## 8. Slice 2: every other surface (Aiden passed the look gate, 2026-11-03)

Everything here stays behind `Theme.Voxel3D.Enabled`, so a published server keeps today's visuals until sign-off. A missing model keeps today's image, never a blank.

**Atlas:** `IconRects.Atlas` follows the switch: `rbxassetid://130037767510864` (`art/icons/atlas-v4.png`, same grid) when on, today's id when off. `Theme.IconResample.Atlas` is Default when on, so the renders don't go blocky.

| Surface | Today's code | Treatment |
|---|---|---|
| Mode cards | `ui/02:89` | `Mode_` meshes, live while the panel is open |
| Locker tabs | `ui/04:56` | v4 atlas image: a 24 px well gives a viewport too few pixels to beat it (`Theme.Voxel3D.FlatPrefixes`) |
| Locker cards | `MetaUI:631` | `Cos_` meshes, `Head_`, `CapeMesh_`; Skin, Hair and Eyes use `RigPreview.HeadItem` |
| Index | `MetaUI:926` | up to 44 cards: mount only rows in view, release on scroll out, never more live viewports than fit the viewport plus one row |
| Shop | `MetaUI:722, 748, 773`, `ui/22:289` | the pixel items only; glossy pack, pass and currency art stays |
| Medium banner | `Rewards:823` | `Icon3D` mount with a pop spin, released when the banner hides |
| Item Shop | `ItemShop:91, 107`, `ui/25:116` | `Item_` meshes, blocks as cubes; runs in a match, so static except hover |
| Match hotbar | `MatchHud:155-156` | 9 slots, static except the selected slot, which gets a small settle on change. Blocks as cubes |
| Resources | `ui/08:80`, `ui/11:14` | `Res_` meshes, static; a small bump when the count rises |
| Hub class chip and HUD chips | `ui/01:39`, `MetaUI:1148, 1155` | always on screen, so these use the v4 atlas image, not a viewport |
| Chest reveal fallback | `Rewards` 2D path | v4 atlas image |
| Hearts, armour, currencies, navigation, packs | Theme glossy rows | unchanged |

**Blocks:** 7 have voxel meshes. The other 16 have no icon today and show swatches: use a textured cube built by the shared cube builder from `InventoryService`, moved to a module both sides can reach, with the block's own world textures. All 23 must read as that block.

**Low-end:** on `RewardFx.IsLowEnd` no viewport mounts except the chest reveal; every surface uses the v4 atlas image. `Theme.Voxel3D.LowEndUseAtlas`.

**Budget in a match:** the hotbar, Resources and Item Shop must add no per-frame work while nothing changes.

**Held items:** `InventoryService` builds `HeldItem` from `Assets.Models.Item_<Key>` when the switch is on, by `PivotTo`-safe welds, with `Theme.Voxel3D.HeldScale` and per-kind grips in `Config.Inventory.HeldGrips` (a separate voxel row, the old rows stay for the switch-off path). Blocks stay cubes. Every one of the 37 items must look right in the hand from the front, side and first person: sword edge forward, pickaxe head up, bow upright. Bots use the same path. Check combat reach, hit detection and shots are untouched: held items are `CanQuery` false.

**Frames:** `Theme`/`MetaConfig` Frame rows (4) promise "Around your card on boards and the feed". Draw them: a coloured `UIStroke` around that player's row on leaderboards, for players in this server, and around their kill-feed line. Show the frame on the Locker card preview. Read from the same validated equipped data as other cosmetics; no client-supplied value. Behind the switch.

**Checks:** C52: every one of the 131 key rows resolves to a mesh, rig, cube or v4 atlas cell, and no label holds v3 at run time with the switch on. C54: first-life jump (review #10). C55: all 37 items have a held model and grip, and a visual match for each hotbar row. C56: every new clip plays (after slice 3), combat timing unchanged. C57: Frames draw. Extend C53 with Locker, Index, Item Shop, hotbar.

## 9. Slice 3: clip names

All through `AnimationData`, visual only: no change to swing timing, hitboxes, damage, eat time, bow draw time or walk speed. A clip is never longer than the action it decorates. Switch off: the old clips play as they do today, and the old 20 stay byte-identical.

| Group | Clips |
|---|---|
| Combat | `Swing_1`, `Swing_2`, `Swing_3` (combo, each up to the sword cooldown), `Swing_Heavy` (bare-handed or heavy weapon) |
| Movement | `Land_Soft`, `Land_Hard`, `Stumble_Back` (knockback), `Tumble_Air` (knocked airborne), `Void_Flail` (falling into the void) |
| Actions | `Mine_New` (loop), `Place_Right`, `Place_Left`, `Eat_Steak`, `Eat_Apple`, `Bow_Draw_New`, `Bow_Release_New`, `Respawn_Pop` |
| Wins and idles | `Win_Dance1`, `Win_Dance2`, `Win_Dance3` (loops), `Lose_Slump`, `Kill_Flex`, `Idle_LookAround`, `Idle_Stretch`, `Idle_TapFoot`, `Idle_Scratch`, `Portal_Dive` |
| Hub shopkeepers | `Keeper_Wave`, `Keeper_Beckon`, `Keeper_CountCoins` (loop), `Keeper_Polish` (loop), `Keeper_Hammer` (loop), `Keeper_Nod`, `Keeper_Shrug`, plus `AnimationPlayer.LookAt` at nearby players |
