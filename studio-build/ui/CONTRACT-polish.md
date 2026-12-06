# Polish round contract, slices 1 and 2

The plan is `C:/Users/aiden/.claude/plans/floofy-wobbling-hamming.md`. This file fixes the names every agent shares. Change a name here first, then in the code.

## Switch
`Theme.Polish = { Enabled = IS_STUDIO }` beside `VOXEL3D_ENABLED` and `CUTSCENE_ENABLED` (`Theme.luau:17-19`). With it off, a published server behaves as today: no new remote is created, no new key is bound, no new clip row exists, no new module loads, Shift lock stays on Shift.

The pack rows sit behind `Theme.Voxel3D.Enabled` already (`Config.luau:732`). New rows sit behind both.

## Rules that do not bend
- Swing timing, hitboxes, reach, cooldown and damage stay as they are. Clips are visual only.
- Old clips stay byte-identical, because `AnimationData` is shared with the switch-off path. New movement clips get new names. Only `Keeper_Beckon`, `Keeper_Hammer` and `Keeper_Wave` may change: they play only with `Voxel3D` on.
- Free items, resources and class trials exist only inside a Training match, and nothing from one reaches the saved profile.
- No new paid path. Paid grants stay in `ProcessReceipt`.

## Slice 1: clip names
| Clip | Layer | Loop | Mask | Notes |
|---|---|---|---|---|
| `Sprint` | Base | yes | all | Forward lean, arms pumping, longer stride. Authored for speed 21 |
| `Crouch_Idle` | Base | yes | all | Same drop and lean as `Sneak` (0.3 studs, 28 degrees), slow breath |
| `Crouch_Walk` | Base | yes | all | Legs really step. Authored for speed 7 |
| `Jump_New` | Base | no | all | Next is `Fall_New`. Same length budget as `Jump` |
| `Fall_New` | Base | yes | all | Arms up and out, legs trailing, small drift |

Row data the scripter adds: `RefSpeed` per loop clip (`Sprint` 21, `Crouch_Walk` 7), so stride follows real speed through the existing `RateMin` and `RateMax`.

**One swing:** `anim.Voxel.Combo = { "Swing_Single" }`, authored new because `Swing_1` and `Swing_3` jump 90-116 degrees in a frame. `ToolSwing` becomes `Swing_Single` too, because `Swing_3` rolls 68 degrees a frame with a pick in the hand (designer's issue #1; check a pick and an axe through it in play). Bare hands keep `Swing_Heavy`. Unused rows and clips stay, so C56 and the tools keep working.

**Keeper grip:** `MetaConfig.KeeperProps.Keeper_Hammer` `Prop_Hammer` C0 becomes `CFrame.new(-0.1302, -1.4959, -0.3468, 0.9848, -0.1736, 0, -0.1533, -0.8695, 0.4695, -0.0815, -0.4623, -0.8829)`. It ships with this `AnimationData`, Version `2ef813e2e35a`.

**Rotation limit:** `tools/anim/check_pack.py` fails any non-swing clip with a joint turning more than a set number of degrees in one frame. The old `Keeper_Beckon` (69.3 degrees in a frame) must fail it. Fast clips that earn it, such as swings and landings, are listed by name with a reason.

## Slice 1: stance
- **Remote:** `Move_Stance(stance: string)`, client to server, rate limited through the shared limiter. Accepts `"Walk"`, `"Sprint"`, `"Crouch"`, anything else is refused.
- **Server:** new `Services/StanceService`. Sets the character attribute `Stance`. WalkSpeed is the class speed times `Config.Stance.SprintMult` (1.3) or `CrouchMult` (0.45), capped at `Config.Stance.MaxSpeed`. Sprint floors at `Loadout.WalkSpeedMin`; Crouch floors at `Config.Stance.MinSpeed`, because `WalkSpeedMin` (13) would undo a crouch (7.2). The class speed is whatever `CharacterService` and `LoadoutService` last set. `Stance` resets on death and respawn. Bots never get it.
- **Client:** new `Controllers/Stance`.
  - Tap Left Ctrl: sprint stays on until movement stops for `Config.Stance.StopSeconds`, or crouch starts.
  - Hold Left Shift: crouch.
  - Phones: two `ContextActionService` touch buttons. Gamepad: stick clicks.
  - Shift lock: rebind `BoundKeys` off Shift at run time if `MouseLockController` allows it, else turn it off.
- **Edge guard:** client only, while crouched and on the ground: no walking off a drop of more than `Config.Stance.EdgeDrop` studs. Characters are excluded from the ray.
- **Animation:** `sneaking()` (`AnimationPlayer.luau:380`) reads `Stance == "Crouch"` for every rig, and keeps today's bridging test. `Stance == "Sprint"` while moving chooses `Sprint`.

## Slice 1: blending
`compose` (`AnimationPlayer.luau:352`): a new row flag `RootAdd` on upper-body Action rows. The root keeps Base's position and lean, and the action's rotation is multiplied on top. Full-body clips (`Win_Dance*`, `Respawn_Pop` and so on) keep owning the root.

A light procedural lean on `RootJoint` from turn rate and acceleration, on every rig at full rate, capped by `Config.Anim.Polish.LeanMaxDeg`.

## Slice 1: first-person hand
New `Controllers/ViewModel`, new `Shared/ViewModelClips` (small, under the Source limit). Client only, parented under the camera, `CanQuery`, `CanTouch` and `CanCollide` off. Shown when the camera is within 1 stud of the head. Follows the held item and the skin. Motions: `Idle`, `Walk`, `Swing`, `Mine`, `Place`, `Eat`, `Equip`, `Bow`. Nothing stays behind on leaving first person, on death or in the cutscene.

## Slice 2: Training
- **Remotes, all rate limited, all refused outside the right state:**
  - `Training_Enter()`: not in a match and not queued.
  - `Training_Give(itemId: string)`, `Training_SetClass(classId: string)`, `Training_ResetDummies()`, `Training_SetAttacker(on: boolean)`: only inside the sender's own Training match.
- **Server:** new `Modes/Training`, new `Services/TrainingService`. Not in `MODE_ORDER`. `MatchService.Start` called directly. One arena per player. `Config.Training.MaxArenas = 4`, `Config.Training.Resources = 999`.
- **No rewards:** mode flag `NoRewards = true`. Skips `RewardService.OnMatchEnded`, `Match.AddKill`, the Wins path in `Match.End` and the bots-joining announcement. The class override lives on the match, never on the profile.
- **Dummies:** stand-still bots in their own pool, `Config.Training.MaxDummies`, separate from `MaxBotsPerServer`. Tiers by `Armor` attribute and `MaxHealth`: None, Chain, Iron, Diamond. A killed dummy comes back after `Config.Training.DummyRespawn`.
- **DPS:** totals from the `Damage` event, sent to the owner only through `Training_Stats(total: number, dps: number, seconds: number)`, server to client.
- **Spending:** nothing inside Training may spend or grant saved currency. Permanent Upgrades cost HubGold (`UpgradeService.luau:67`), so the arena's Upgrades keeper is free and match-only, or it isn't there.
- **Studio only (`IS_STUDIO`, never live):** clip viewer and sound board in the same panel.

## Slice 4: audio
The kit is `ui/audio-kit-polish.json`. Everything here exists only with `Theme.Polish.Enabled`; with it off, `Sfx` is as it was (PlayLocalSound, no SoundGroup) and none of these names exist.

- **Rows:** `Config.Audio`, in Config's Polish block. `Config.Audio.Rows` holds the 70 rows, one Id each, so a swap is one line. `ExistingGroups` puts today's `Meta.Audio` rows in a group. Alternates and the listing notes: `Shared/AudioAlternates`, Studio only, required only by `SoundBoard` and `AudioProbe`.
- **Generator loops:** `Config.Audio.World.GeneratorLoops` is false (Aiden's note: no generator loop in any match). `AmbGenerator` stays a row on the board; `GeneratorPickup` stays.
- **SoundGroups, in SoundService:** `Music`, `Ambience`, `Sfx`, `Ui`.
- **Instances, client only:** `SoundService.AudioVoices` (2D voices, music, beds and auditions), `SoundService.AudioHolders` (one unplayed Sound per id, so the first play is not late), `Workspace.Terrain.AudioVoice3D_<n>` and `AudioLoop_<n>` (Attachments holding 3D voices and placed loops).
- **Remotes, server to client, no client input:**
  - `Combat_Hit (victim: Model, kind: string, armoured: boolean, attacker: Model?)`: a landed melee hit, to the players in that match. A client can see a flinch, but not the attacker's weapon, and a flinch also comes from a fall. `attacker` is the recipient's own character when that player landed the hit, and nil for everyone else, so it can't name a Murder Mystery killer; a client that gets nil counts the row's Gap by the victim.
  - `Block_Changed (kind: string, position: Vector3, blockId: string, actor: Model?)`: `"Place"` or `"Break"`, by a player or bot, to the players in that match. A part appearing or going looks the same for a map build, a clear, a TNT Run floor falling and streaming, so only the server can say a player did it.
  - `Combat_ArrowHit` gains a fourth argument, `how` (`"block"`, `"character"`, or the other ends). Not a new remote.
- **Server events, on the bus:** `BlockChanged { match, actor, kind, blockId, position }`, `PlaceRulesChanged { match }`.
- **Attributes the client reads, the server's to write:**
  - On a character: `AudioMineBlock` (string), the block `AnimMining` is on.
  - On an arena's `Blocks` folder, for telling at once whether a place will be refused: `PlaceOpen` (boolean), `PlaceOrigin` (Vector3, the arena's origin cell), `PlaceMin`, `PlaceMax` (Vector3 cells, when the mode has bounds), `PlaceReserved` (string, `x,z;x,z` local columns nobody may fill).
  - Mode hook `Mode.PlaceRules(match) -> { Open: boolean?, Reserved: { Vector3 }? }`.
- **Tag:** `AudioFire` (`Config.Audio.World.FireTag`). Anything tagged it gets an `AmbFire` loop, added at run time or saved. Slice 5 only needs the tag.
- **GUI, built at run time in `HubHud`:** `AudioToggles`, with `MusicToggle` and `SoundToggle`. Session only.
- **Modules:** client `Audio` (boot), `AudioMix` (groups, voices, limits), `AudioMusic`, `AudioCharacters`, `AudioCombat`, `AudioBlocks`, `AudioWorld`, `AudioToggles`, and in Studio only `SoundBoard`, `AudioProbe`. Server `Services/AudioEvents`, and in Studio only `VoxelTest/AudioHarness`.
- **Checks:** C104 load, C105 groups and toggles, C106 music, C107 steps and engine sounds, C108 combat, C109 blocks and items, C110 world, C111 the board, C112 leaks and cost.

## Slice 5: world
The plan is `C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md`. Everything here exists only with `Theme.Polish.Enabled`. With it off no module below loads, no row below exists, `ServerStorage.MapV2` is never read, and the server's Lighting is today's `GoldenHour`.

- **Workspace.Map is never replaced. It is dressed.** Every script that bound to it, or to a part in it, keeps the same instance.
- **`ServerStorage.WorldKit`:** the 30 template Models (filing is the Game Master's). Main mesh is the PrimaryPart, pivot at the piece's origin. At an identity pivot every piece faces +Z: a word's readable face and a building's front point +Z (world-builder's finding; the manifest's own frame is the designer's to correct). Never tagged, never moved into the map by code.
- **`ServerStorage.MapV2.<Zone>`:** world-builder's new art for a finished zone, placed where it will stand. At server start `Services/HubDress` moves its children into `Map.<Zone>`. Rules for anything in MapV2, because GetTagged on the server also returns ServerStorage, so with the switch off a tagged part there would feed LobbyService, LeaderboardService and the checks:
  - no CollectionService tag of any kind, no `Keep` attribute, none of the keep attributes (`Station`, `Board`, `NpcName`, `Role`, `Facing`, `TrainingDummy`)
  - no keep name (`PortalFace`, `SpawnLocation`, `Beam`, `Coals`, `Bays`, `Pedestal`, `Plate`, `Screen`, `Statue`, `BoardGui`, `*PromptAnchor`, `Board_*`, `Bay_*`)
  - no Script, LocalScript, ModuleScript, ProximityPrompt, ClickDetector (a DragDetector is one), SpawnLocation, Seat, VehicleSeat or Tool, and no part that is not anchored
  - no child named like a part the zone keeps
  - Break one and HubDress leaves that whole zone as it was, with one warning. A missing or empty `MapV2.<Zone>` does the same; a missing `MapV2` is one warning for all.
  - Keep the kit's mesh names (`Brazier_A`, `Brazier_A_Coals`, `*_Pane`, `Banner_*_Cloth`, `*_CanopyLow`): the effects, the Glow lights and the falling leaves find them by name. A clone's Model may be renamed.
- **Finished zones:** `Config.Meta.Hub.World.Dress.Zones`, now all fifteen hub zones (`Plaza`, `LockerBooth`, `SpawnPad`, `Spine`, `Walkways`, `LeaderboardRow`, `ClassesHall`, `IndexLibrary`, `Garden`, `ShopStall`, `UpgradesStall`, `CrateStage`, `TrainingYard`, `HubIsland`, `Decor`). A zone not listed is not touched; `ArenaPortal` and `HubWaypoints` are not listed.
- **What a dressed zone keeps** (`World.Dress`, each rule on its own; a kept instance keeps its whole subtree and stays exactly where it is, and one that only holds kept things stays as their container):
  - `Keep`: the attribute `Keep = true`, world-builder's, for anything else of the old map worth keeping
  - `Tags`: anything with any tag (HubNpcSpot, HubStation, HubWaypoint, LeaderboardStatueSlot, CameraPoint, ClassPedestal, CrateDisplay, LeaderboardBoard, TrainingDummy)
  - `Attributes`: `Station`, `Board`, `NpcName`, `Role`, `Facing`, `TrainingDummy`
  - `Names`: the keep names above
  - `Classes`: SpawnLocation
  - `Holders`: a part holding a ProximityPrompt or ClickDetector (by IsA, so a DragDetector too)
  - `Floors`: walkable slabs, CanCollide, at most 1 stud thick and at least 4 wide both ways, with a top within 0.5 of the zone's lowest such top. In Plaza that is `PlazaFloor`, in LockerBooth `LockerFloor`; the old inlays, bevels, rugs and roofs are decoration
  - Everything else in a dressed zone goes at run time only; the saved place keeps it. Old canopies in a dressed zone go with their trees: the new trees' `*_CanopyLow` meshes take the falling leaves.
- **Effect anchors, world-builder's to place in MapV2:** a part or an Attachment named `FxAnchor_GroundFog` (6 to 8 in the plaza, about 1 stud up) or `FxAnchor_Fireflies` (4, near trees and the garden). A part anchor holds the emitter itself, so the effect fills the part: make it Transparency 1, CanCollide, CanQuery and CanTouch off, Anchored. An Attachment emits from its point.
- **Fire:** `Controllers/HubWorldFx` puts emitters on every Attachment named `Fire` under a part `World.Effects.Fire.Parents` names, from that row: `Brazier_A` gets `BrazierFlame` and `Embers`; `Forge_Hearth` (UpgradesStall's hearth) gets `ForgeFlame` and `ForgeEmbers`, lower and wider than a brazier's and sized to stay under the hearth's hood (no flame goes further than 4 studs from Fire). With the row's `Tag` the Attachment is tagged `AudioFire` (`Config.Audio.World.FireTag`) on the client, so AudioWorld's crackle finds it with no audio change. The forge's row has `Tag = false`: it stands on the old map's kept `Forge.Coals`, 0.75 under its Fire, which `Config.Audio.World.FireSeeds` already gives the forge's one `AmbFire` loop; every fire has exactly one AmbFire source within 2 studs. Both count against the particle cap and use their `LowEndRate` on the low-end path. Nothing is tagged on the server.
- **Banners:** a part named `Banner_<Colour>_Cloth` with an Attachment `Hinge` sways about the hinge's own X on the client: 4 degrees at 0.35 Hz, within 80 studs, at most 12, none on the low-end path. HubWorldFx is the one writer of a cloth's CFrame on the client and puts it back exactly whenever it stops.
- **Glow lights:** a PointLight named `Glow` under `Building_Timber_A_Pane`, `Lantern_Post_A_Pane`, `Lantern_Hanging_A_Pane`, `Brazier_A_Coals`, `Candle_Cluster_Pane` (the library's candles), `Forge_Hearth_Embers` (the forge's light, at its coals), `Chandelier_Iron_Pane` (the town rooms' main light) or `Sconce_Candle_Pane` (the rooms' wall candles); the kit files them Enabled false, with their Range, Brightness and colour. `Controllers/HubLighting` is their one writer: on in the hub, the cutscene included, off in a match and Training; on the low-end path (a saved graphics level at or under `Theme.Fx.LowQualityLevel`) only `Brazier_A_Coals`, `Forge_Hearth_Embers` and `Chandelier_Iron_Pane` stay on, without their wobble. The coals, the candles, the forge's embers, the chandeliers and the sconces wobble (`World.Glow.Wobble`). The 56 kit Glow lights in the slice 5 hub (MapV2) and the 71 in the town (MapTown) are all rows of `World.Glow.Lights`. In the town only each building's `Chandelier_1` light casts shadows (C43, `Layout.ShadowLights`). The old map's own `Glow` lights are not touched.
- **Lighting:** the server applies `LightPreset` (`GoldenHour`) once, as today, and nothing writes it after. `MetaConfig.Hub.LightPresets.AutumnDusk` (with the six Skybox faces) exists only with the switch on and only HubLighting applies it, on the client: `AutumnDusk` in the hub, `BrightNoon` with any `Mode` (Training's included), `GoldenHour` while `CutsceneHidden` is true. A Mode change tweens 0.6 s; the cutscene's swaps are instant, under its wipe and with its cut back.
- **Mode statues, world-builder's art, code on the client** (`Controllers/ModeStatues`, rows in `World.Statues`):
  - a kit Model named exactly `ModeStatue_<ModeId>` (`BedWars`, `SkyWars`, `Duels`, `TNTRun`, `Spleef`, `MurderMystery`), anywhere under `Workspace.Map` (from `MapV2.<Zone>.ModeStatues`, moved in by HubDress like the rest)
  - its PrimaryPart holds two Attachments: `PromptPoint` (in front of the plinth's face, about 2.5 studs up) and `LabelPoint` (1.5 studs above the sculpture's top). Nothing on it carries text, a prompt or a tag; invisible `Collision_<n>` boxes as usual
  - keep a statue's PromptPoint more than a station prompt's 10 studs from any `StationPrompt`: both are E with OnePerButton, so the nearer one hides the other
  - the client puts on each a BillboardGui `ModeStatueLabel` (the mode's name, then the mode card's status and players lines, from `Lobby_Snapshot`; hidden beyond 70 studs, never on top of walls) and a ProximityPrompt `ModeStatuePrompt` (a station's: E or ButtonX, no hold, 10 studs). It sends what a mode card sends: `Queue_Request("Leave")` when this player is queued for that mode, else `("Join", modeId)`. Both show only in the hub (no `Mode`, not in the cutscene) and only once a snapshot names the mode
  - an unknown suffix or a missing Attachment is skipped with one warning; no remote, no server change, no saved data
- **Effects, hub only** (Mode nil and not in the cutscene), from `World.Effects`: about 250 expected live particles at most (Rate times mean Lifetime, nearest first, within 160 studs), the designer's low-end values on `RewardFx.IsLowEnd()`'s path. The fog's limit (8, 0 low-end) and the fireflies' (4, 2) keep the nearest that many live and the rest off, never the first found: the hub has 10 fog anchors. V9 stays open: Automatic counts as not low-end.
- **Hub bots** (`Bots/HubWalks`, rows in `World.HubWalks`, server, Polish only): a hub bot walks a straight line, so `Brains.Hub` starts only a walk between two `HubWaypoint` parts that no CanCollide part of `Workspace.Map` stands on, swept as a box 2 wide from 0.5 to 6 over the floor. The test is geometric (separating axes on each part's box), because the kit's Collision boxes are CanQuery false and no raycast or shapecast sees them. The pairs are tested on first use and again after a BasePart enters or leaves the map. A bot arrives up to `Bots.ArriveDistance` (2) short of a waypoint, so its next walk is tested again from where it really stopped (`HubWalks.Options(from, position)`, `ClearFrom`), falling back to the nearest waypoint it reaches straight. Stuck, a bot goes back the way it came when that is clear from where it stands, else to the nearest other waypoint (never the one it stuck on); pushed more than 3 studs off its walk, it chooses again from where it stands. A hub walk counts as stuck only past its own time (`World.HubWalks.WalkTimeFactor` 1.5 x its length at `HubBots.WalkSpeed`, plus `WalkTimeSlack` 2 s), not a match's 4-second `Bots.MoveTimeoutSeconds`. With the switch off the stroll is exactly as before. On the dressed hub 30 of the 66 walks are open and all 12 waypoints stay joined. HubWalks sees only CanCollide parts under `Workspace.Map`: keepers and mannequins (`Workspace.HubActors`), players and other bots are not in its test.
- **Run-time writes on the saved map** (`VoxelTest/MapPrint.RUNTIME`, the only differences C114 and C115 excuse, each by exact path): `StatueChanged` on the three `LeaderboardRow.Board_<Id>.StatueSlot` and the `Board_<Id>.Statue` Models and `Board_<Id>.Screen.BoardGui` SurfaceGuis (LeaderboardService); `LastBigRoll` on the `CrateStage` folder (CrateService); `TrainingYard.TrainingGate` (TrainingService). A new run-time write to the hub map is a new row there.
- **Modules:** server `Services/HubDress` (required by Main before `LobbyService.Init`) and `Bots/HubWalks` (required by `Brains.Hub` only under the switch); client `Controllers/HubLighting`, `Controllers/HubWorldFx`, `Controllers/ModeStatues`, and in Studio only `Controllers/WorldProbe`; Studio only `VoxelTest/MapPrint`, `VoxelTest/DressControls` and `VoxelTest/WorldHarness`.
- **No new remote, no saved data.** Lighting and effects are this client's display only; HubDress decides nothing about gameplay; HubWalks only narrows which waypoint a hub bot walks to.
- **Checks:** C114 the switch off, C115 the contract after dressing (both ways, RUNTIME excused, with planted controls), C116 lighting (with the kit's Glow counts), C117 effects and the fire's sound (C117Sources needs no frame, C117Client does), C118 cost (C118Server parts, C118Client frame time), C119 HubDress's keep rules and refusals on copies (every saved zone in Edit, `DressControls`), C120 the mode statues on stand-ins and the real six, C121 the hub bots' walks. C110's expectations now live in AudioProbe (T35). The Edit reading reaches play as the JSON in `ServerStorage.VoxelTest`'s `WorldBaseline` attribute, set by the Edit chunk and removed after.
