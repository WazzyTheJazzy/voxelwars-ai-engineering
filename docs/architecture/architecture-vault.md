# VOXELWARS VAULT — Architecture Document
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), feature: the premium Vault | Studio: not provided (place "VoxelWars", placeId 102398406188704). I made no Studio calls. | Report path: T-Interactive/games/voxelwars/architecture-vault.md (I have no Write tool, so the Game Master files this message verbatim)
Architecture: T-Interactive/games/voxelwars/architecture-town.md (sections 1, 2, 4, 6, 7, 8 and Risk Areas), plus architecture.md and architecture-fidelity.md | Task: TYPE C feature design. Make the loot room (the Vault, MapTown zone CrateStage) a premium experience: replace the low-poly display chests with higher-quality models and add animations and VFX. This is Aiden's request of 2026-11-06. Kits: T-Interactive/kits/README.md. The content label follows state.json.
Task type: C-HYBRID | Genre: VoxelWars, a Hypixel-style voxel minigame network with a walk-in town hub (Aiden's choice; unchanged)
Feature: the premium Vault. Two hand-modelled display chests, their idle, notice and answer motion, the light shaft from the ceiling well, glints and motes.
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06; that verdict covers the town layout). This feature changes no loop, metadata or place structure, so I ran no new check. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands, and keeping it is Aiden's call.
CONTENT LABEL TARGET: 16+ declared
KITS USED: none
PART BUDGET: 3500 (hard limit 5000; actual before this cycle 1811)

## Overview
The Vault today: a slate floor, a timbered room and a round steel door. On the plinths stand the two kept display chests, `Workspace.Map.CrateStage.CrateDisplay_Wood` (6 Parts) and `CrateDisplay_Gem` (8 Parts). They are plain boxes in orange and green (art/world/town-art-05-vault-room.jpg). Those colours do not match the chests the player sees on the Chests panel icons or in the opening cutscene, which are brown wood with gold and purple with gold.

After this feature, with Theme.Polish and the town on:
- Two hand-modelled chests in the Forge style stand on the plinths: an oak chest with brass bands and a purple-and-gold gem chest with a turning crystal. Coins and cut gems are spilled on the plinth ledges.
- A soft shaft of light falls from the ceiling well between the chests, with dust drifting in it.
- The lids breathe and let a seam of warm or violet light out. Gold trim and coins glint now and then.
- When the Chests prompt shows, both chests lift their lids a little toward the player. When the player presses it, they knock once with a puff of sparkles and the panel opens.
- Nothing about this depends on money, odds, results or other players' purchases.

The kept models stay exactly where the Layout Moves put them, tagged and counted, so C115, C114 and C34 hold. A new reviewed Layout row hides them at boot on the server.

Paid random items are already declared (state.json contentRating: label Mild, Violence Repeated/Mild, paid random items with the policy API respected; audience 16+). This feature adds no product, price, remote, text channel or descriptor. It also closes buglist T45 (the kept chests' old blocky look).

## Feature Scope
- Flavour: C-HYBRID. World art and FX anchors go in `ServerStorage.MapTown.CrateStage`. Code changes are config rows, a hide step in HubDress, a Points kind in HubWorldFx, one new client module and test code.
- Agents:
  - experience-designer: models, sheet, shaft texture, placement rows, stills, motion strip.
  - Game Master: uploads, Import 3D (with Aiden's OK), filing.
  - world-builder: placement in MapTown.
  - luau-scripter: code and checks.
  - Then luau-reviewer, roblox-playtester and computer-player.
- World changes: yes, in MapTown only. The saved `Workspace.Map` is never edited. With Polish off nothing runs, so the live v53 hub is unchanged by one byte.
- Current actuals, which I designed against:
  - Workspace.Map in play: 1,811 parts (C118 and C34, town-art-checks session 2).
  - MapTown: 1,527 parts in 16 zones.
  - Town: 227,333 of 350,000 triangles; 71 of 120 Glow lights.
  - CrateStage: 20,216 of 24,000 triangles, 130 of 240 parts, Glow 8 of 8 (2 chandeliers, 4 sconces, 2 door lanterns).
  - Texture memory: about 94 of 160 MB.
  - Mirror: 121 scripts.
  - ParticleCap: 250 expected live, hub-wide. About 130 is used from the Forge door.
- Gates: Gate V is a look at the stills before import (Aiden). Import 3D and the save need Aiden or his OK. A final look in play follows, folded into Gate H if that is still open.

## Feature Design

### 1. The models (experience-designer, Blender, `tools/world/make_world_kit.py` batch 20)
Shape language follows the Forge style passed at Gate S: hand-modelled, chunky proportions, bevelled edges with support loops so flat faces stay flat after Roblox's vertex weld, painted shading on an atlas, warm and friendly. It is not voxel-stepped.

Both chests follow the silhouette and palettes of the cutscene and UI chests (art/models/hero-chests.png, art/ui/Chest_*_Closed.png), so the player reads them as "the chest I open":
- Wood: brown planks and gold trim.
- Gem: purple lacquer, gold frame, magenta gems and cyan studs.

Fixed for both chests:
- **Pivot and facing:** the pivot is the base centre. Model front is +Z, as every kit piece, so yaw 270 faces the front -X, toward the door.
- **Contract names** (the cutscene's, so a later swap is a re-cut, not a redesign):
  - MeshParts `Body`, `Lid`, `Lock`; the Gem chest adds `Crest`.
  - `Spill_Pane` is a Neon plane inside the mouth with no TextureID.
  - `Collision_Body` is a box with Transparency 1, CanCollide true and CanQuery false.
- **Attachments on Body:**
  - `Hinge` sits on the hinge line at the back top edge (model -Z). Its X axis runs along the hinge, oriented so that `CFrame.Angles(math.rad(a), 0, 0)` with a > 0 lifts the lid's front edge. The designer proves the sign with a render at a = +15.
  - `Mouth` is the top centre of the opening, 0.1 under the rim.
  - `LockSeat` is where the Lock sits.
  - `FxMotes_Wood` or `FxMotes_Gem` sits at the front centre of the lid seam.
- **Glint attachments:** `FxGlint_1..n` sit on trim highlights (lid bands, corner caps, hasp, gems).
- **Lights:** `Spill_Pane` holds PointLight `Spill`: Range 8, Shadows false, Enabled false as filed, Brightness = LightMin. The name is deliberately not `Glow`: HubShowpieces is its one writer and HubLighting never binds it.
- **Visual parts:** CanCollide, CanQuery and CanTouch false. Body and Lid have CastShadow true; Lock, Crest, panes and spills have CastShadow false.
- **Material:** SmoothPlastic with TextureID on the new sheet, as the kit is. Shine is painted, and the glints and spill light add the rest.
- **No tags, no attributes, no kept names** (Beam, Plate, Screen, Statue, Pedestal, Board_, Bay_, *PromptAnchor), so HubDress's refusal test passes. The one exception is the town-art pipeline's own `KitArt` attribute on each placed model (it marks every kit model it places; no game code reads it). Corrected 2026-11-07 after the real-chest checks.

| Model (kit key) | Size W × H × D (studs) | Rim / crown | Parts | Triangle target (counted) | Character |
|---|---|---|---|---|---|
| Chest_Vault_Wood | 5.0 × 3.85 × 3.6, feet 0.25 | rim 2.5, lid crown 3.85 | Body ≤ 900, Lid ≤ 760, Lock ≤ 220, Spill_Pane 2 (pane, not counted), Collision_Body | ≤ 1,900 | Oak planks (#8A5530 / #6E3F22 grain), a barrel lid with a 12-segment arc, two brass bands (#D9A441, light #F7D98B, dark #8C6420) wrapping body and lid at ±1.25, brass corner caps, iron ring handles at the ends (#3A3A44). A brass hasp strap hangs from the lid lip onto a square lock plate with a keyhole (#1E120A). Inside is red velvet (#7A1F2B). Glints: 3. |
| Chest_Vault_Gem | 5.6 × 4.4 × 3.9, crest to 5.3, feet 0.35 | rim 2.8, lid crown 4.4 | Body ≤ 1,150, Lid ≤ 1,050, Lock ≤ 320, Crest ≤ 280, Spill_Pane 2, Collision_Body | ≤ 2,800 | Purple lacquer panels (#6B3FD1 / #4E2AA6, light #9A73F0) in a bevelled gold frame (#F2C14E / #FFE38A / #A97A1E), a moulded base skirt and four stylised claw feet. The domed lid has three gold bands set with cyan studs (#4FD6F0). Two magenta cabochons (#E040C8, light #FF9BEF) in gold bezels flank a gold hasp with a magenta lock gem. A gold collet on the crown holds `Crest`, a faceted magenta crystal 0.7 × 0.9 whose pivot is on its own spin axis. Inside is violet velvet (#3B1E6E). Glints: 4. |
| Coin_Spill_Plinth | 1.0 × 0.5 × 2.2 | – | 1 MeshPart, no box | ≤ 320 (prop) | 14-18 eight-sided coins and two short stacks. Glints: 2. |
| Gem_Spill_Plinth | 1.0 × 0.45 × 2.2 | – | 1 MeshPart, no box | ≤ 320 (prop) | Six cut gems (magenta, cyan, violet) and a small velvet pouch. Glints: 2. |

- **Budget kind:** a new kind `showpiece`, 3,000 triangles a model (the run stops over it).
  - Why: these are the town's most looked-at objects. The prompt puts the camera 16-20 studs from them, and a chest 5 studs wide at that distance fills about 16 degrees of view, where the kit's 400-triangle furniture reads as a box.
- **Sheet:** a dedicated 1024 sheet, `art/world/world_atlas_4.png` (WorldAtlas4). Sheet 3 has about 17% free, which gives roughly 20 px a stud.
  - Cells, 4 px gutters:
    - `chest_wood` 0,0-512,512
    - `chest_gem` 512,0-1024,512
    - `crest_gem` 0,512-256,768
    - `spill_coins` 256,512-512,768
    - `spill_gems` 512,512-768,768
    - The rest stays free.
  - About 50 px a stud on the chests, 2-3x the kit's furniture.
  - Cost: about +5.3 MB with mips (about 94 → about 100 of 160 MB).
  - Atlases 1-3 must stay byte-identical. Freeze CELLS4 at upload.
- **Shaft texture:** `art/world/fx_vault_shaft.png`, 64 × 256 RGBA. White, with alpha falling off softly across its width and fading at both ends. Its own upload (it is a Beam texture, so it cannot share the sheet).
- **Why Blender and not Meshy:** Blender is free, it is the kit's own style, and it fits the atlas and weld discipline. The earlier Meshy chest spike read "little gain over code-built". Nothing here needs Meshy. If Aiden wanted a Meshy try anyway, it would be a spending gate: meshy-t2, target_polycount 3,000, 2K texture, 15 credits a chest, 30 for both, from a balance of 191. I do not recommend it: its PBR textures would not match the painted room.
- **Why not SurfaceAppearance:** it would break the painted look of every other piece in the room, it is outside the proven world/49 TextureID filing, and filing it through execute_luau is unproven. If Aiden wants real metal shine later, that is a separate look question.
- **Room additions** (inside the raised caps, no new mesh beyond the spills):
  - `Vault_Well_Light`: a Part 1 × 1 × 1 at (86, 212, 79). Transparency 1; CanCollide, CanQuery, CanTouch and CastShadow false; Anchored. It holds:
    - PointLight `Glow`: Range 14, Brightness 0.8, #FFF1D6, Shadows false, Enabled false as filed.
    - Attachments `ShaftTop` (0, 9.3, 0) → y 221.3 and `ShaftBottom` (0, -10.4, 0) → y 201.6.
    - Beam `WellShaft`, never named "Beam": Attachment0 ShaftTop, Attachment1 ShaftBottom, FaceCamera true, Segments 1, Width0 4.4, Width1 6.0, Texture = the shaft id, TextureMode Stretch, Color #FFF1D6, LightEmission 0.6, LightInfluence 0, Brightness 1, Transparency {0: 0.82, 0.7: 0.88, 1: 0.95}, Enabled true.
    - ShaftTop is centred on the well. The designer reads the well rect from Ceiling_Oculus_16; it is expected at x 86, z 79. Width0 = well side - 0.8.
  - `FxAnchor_WellDust`: a Part 4 × 17 × 4 at (86, 211.9, 79), invisible and not solid, as above.
  - `FxGlint_PileN` and `FxGlint_PileS`: Parts 2.4 × 0.4 × 2.4 over the two Gold_Pile tops at (98.2, top - 0.3, 59.8) and (98.2, top - 0.3, 98.2), invisible and not solid. The designer reads the pile top from the manifest.
- **Placement rows** (vault-placement.json, `"interior": true`, folder Interior):
  - Chest_Vault_Wood (86.0, 205.0, 73.0) yaw 270
  - Chest_Vault_Gem (86.0, 205.0, 85.0) yaw 270
  - Coin_Spill_Plinth (83.6, 205.0, 71.4) yaw 270
  - Gem_Spill_Plinth (83.55, 205.0, 86.6) yaw 270
  - The four fx rows above
- **Fit checks:**
  - Footprints: Wood x 84.2..87.8, z 70.5..75.5, on plinth top x 83..89, z 70..76. Gem x 84.05..87.95, z 82.2..87.8, on z 82..88. Spills on the front ledges.
  - The kept Beam column (x 85..87, z 78..80) stays 2.2 or more clear of both chests, and the shaft (z 76..82 at the floor) fits between them.
  - No new solid goes outside the two plinth tops. The PromptAnchor (77, 203, 79), waypoint 27 (70, 79) and the TrainingProbe Vault stand (72.5, 75.1) keep 3 studs clear.

### 2. How the new chests replace the old ones, with Polish and the town on only
**Chosen: a reviewed `Layout.Hides` row, applied by HubDress on the server at boot, inside the town's all-or-nothing step.**
- What it does: the kept CrateDisplay models stay where the Moves rows put them, with tag `CrateDisplay`, attributes CrateId and Scaled, CFrames and Sizes unchanged. Every BasePart under them becomes Transparency 1, CastShadow false, CanCollide false, CanQuery false and CanTouch false. Every Light, ParticleEmitter, Beam and Trail is disabled; every Decal or Texture goes to Transparency 1; every SurfaceGui or BillboardGui is disabled.
- Why it holds the contract:
  - MapPrint's contract lines read only path, class, CFrame, Size, tags and attributes, so C115's contract is unchanged and MapPrint.Expected needs no change.
  - The hidden boxes still sit on the plinths, so C115's TOWN_PLINTHS check still passes.
  - C34 still counts 2 CrateDisplay tags.
  - Polish off: HubDress does not run, so C114 holds. Layout.Enabled false: Hides is part of the Layout, so the slice 5 hub keeps the old chests as Aiden passed it.
- **Rejected alternatives:**
  - (a) Dropping the models in `Drops` breaks C34 and C115 and the kept contract.
  - (b) Re-skinning them in Edit edits the saved live map, which C114 forbids.
  - (c) A client-side hide leaves them solid on the server and needs re-hiding on every stream-in, with two writers.
  - (d) Parenting the new art inside the kept models changes their bounding boxes (C115) and puts untagged art under a kept model.

Rows (MetaConfig, inside `if Theme.Polish.Enabled then`, in `Meta.Hub.World.Layout`, after `Adds`):
```lua
-- Kept instances that stay where the Moves put them, tagged and counted, but unseen and not solid (HubDress, after the Adds).
Hides = { "CrateStage.CrateDisplay_Wood", "CrateStage.CrateDisplay_Gem" } :: { string },
-- A hide may never reach anything a player uses.
HideRefuseClasses = { "ProximityPrompt", "ClickDetector", "SpawnLocation", "Seat", "VehicleSeat" } :: { string },
```

HubDress (type `Town` gains `Hides: { Instance }`; `LayoutReport` gains `hidden: number`). In `checkTown`, after the Adds:
```lua
local listedZones: { [string]: boolean } = {}
for _, name in layout.Zones do
	listedZones[name] = true
end
for _, path in layout.Hides or {} do
	local target = if type(path) == "string" then resolve(map, path) else nil
	local zoneName = if type(path) == "string" then string.match(path, "^[^.]+") else nil
	if not target then
		table.insert(problems, "no " .. tostring(path) .. " to hide")
	elseif droppedUnder(target, gone) then
		table.insert(problems, tostring(path) .. " is dropped before it is hidden")
	elseif not zoneName or not listedZones[zoneName] then
		-- C115 compares undressed zones by CFrame and Size only, so it could not see a hide there: refuse it.
		table.insert(problems, tostring(path) .. " is not in a Layout zone")
	elseif not (target:IsA("Model") or target:IsA("Folder") or target:IsA("BasePart")) then
		table.insert(problems, path .. " is a " .. target.ClassName .. ", and a hide needs a Model, a Folder or a BasePart")
	else
		local used = hideRefusal(target, layout.HideRefuseClasses) -- the target or a descendant of a refused class, or nil
		if used then
			table.insert(problems, path .. " holds " .. used:GetFullName() .. ", which a player uses")
		else
			table.insert(town.Hides, target)
		end
	end
end
```
In `runTown`, after the Adds and before the zones are dressed: `local hidden = hideAll(town.Hides)`. This sets the properties listed above, one IsA branch per class, so `--!strict` narrows them, and returns the number of BaseParts hidden. Then `report.Layout.hidden = hidden`, and `CheckLayout`'s stats gain `hides = #town.Hides`. A bad Hides row is one more reason to skip the whole town ("[HubDress] town layout skipped: …"), exactly as a bad Move is today. The CrateDisplay paths are already validated by their Moves rows, so a missing chest model already skips the town.

### 3. Animations (new client ModuleScript `Controllers/HubShowpieces`; display only, nothing reaches the server)
Driven entirely by rows (`Meta.Hub.World.Showpieces`). Any Workspace.Map Model named a key of `Showpieces.Models` is a showpiece, so a later showpiece is a new row, not a new system.

- **States per model:**
  - **Dormant:** the hub is inactive, the town is off, or the camera is more than IdleRange (60) studs from the pivot. The rest pose is written once (Lid and Crest at rest, pane at PaneClosed, Spill light off), then nothing is written. 60 studs lets the lit room show through the door from the plaza.
  - **Idle:** the lid breathes. `angle = base + BreathDegrees × (0.5 - 0.5·cos(2π(t + PhaseSeconds) / BreathSeconds))`.
    - Wood: 3° over 3.2 s, phase 0.
    - Gem: 3.5° over 3.8 s, phase 1.3 s, so the two never move in step.
    - Peak lid speed is about 3°/s, at 0.26-0.31 Hz.
    - The Gem's Crest turns once every 10 s and bobs 0.06 studs over 2.4 s, riding the lid: `Crest = LidNow * restLid:ToObjectSpace(restCrest) * CFrame.new(0, bob, 0) * CFrame.Angles(0, yaw, 0)`.
  - **Near** (the CrateStage StationPrompt's PromptShown on this client): base eases 0 → NearDegrees (Wood 8°, Gem 9°) in 0.35 s, Quad Out, and the breath goes on around it. On PromptHidden it eases back in 0.6 s, Sine InOut. "They notice you", as the keepers do (MetaUI KeeperNear).
  - **Answer** (that prompt's Triggered on this client, so only this player's own press):
    - Current → 15° in 0.12 s (Quad Out), → 6° in 0.20 s (Quad In), → base plus breath in 0.23 s (Sine InOut).
    - The Gem starts 0.08 s after the Wood.
    - Each chest Emits its puff once (10 or 12 sparkles from its `Mouth`).
    - Plays the existing Sfx row `ChestRattle` once.
    - Cooldown 1.2 s.
- **Lid write:** `Lid.CFrame = hinge * CFrame.Angles(math.rad(angle), 0, 0) * hinge:Inverse() * restLid`, where `hinge = Hinge.WorldCFrame` (on the static Body). Glint attachments on the Lid ride with it.
- **Spill:** with `k = clamp(angle / FullAtDegrees(15), 0, 1)`:
  - Pane Transparency = lerp(PaneClosed 0.75, PaneOpen 0.1, k).
  - `Spill` Brightness = lerp(LightMin 0.1, LightMax 0.9 for Wood / 1.0 for Gem, k). Colours: Wood #FFC66B, Gem #C98BFF.
  - A property is written only when it moves by more than 0.01° or 0.005.
- **Policy gate:** a model whose `Meta.Crates.Rows[CrateId].PaidRandom` is true (the Gem) skips Near and Answer unless the player attribute `PaidRandomAllowed` is true. It stays Idle, as decoration. The check fails closed (nil means Idle only).
- **Pauses:**
  - The Mode attribute set (match or Training), the cutscene attribute (`Config.Anim.Polish.CutsceneAttribute`) true, or `_SetPaused(true)`: rest pose written once, then no writes.
  - Back in the hub: resume from the clock.
  - The cutscene camera is at (0, 5000, 0), so the room rests unseen.
- **Low-end** (`RewardFx.IsLowEnd()`, read every EvalSeconds 0.25): rest pose, Spill lights off, no crest spin, no answer motion, no puff. The Points rows are off in HubWorldFx as well.
- **Reduced motion** (`RewardFx.IsReducedMotion()`): the lid stands still at ReducedRestDegrees 2° (the light seam shows), the crest is still, there is no breath, answer motion or puff, and the lights are steady at that angle. The rattle still plays: it is sound, not motion.
- **Cost:** 2 lids, 1 crest, 2 panes and 2 lights, at most about 7 property writes a frame, on Heartbeat, only while active and in range. Aim under 0.1 ms a frame in Studio.
- **API:** `Init()`, `Debug()` → `{ active, townOn, lowEnd, reduced, paused, writes, models = { [name] = { state, angle, crestYaw, pane, light, lightOn, answers, lastAnswerAt } } }`, `Costs(clear?)`. Studio only: `_SetPaused(on)`, `_SetLowEnd(on?)`, `_SetReduced(on?)`, each `assert(IS_STUDIO)`.
- **Binding:**
  - `Workspace.Map.DescendantAdded`, as the map streams in (the Building is Atomic). A model is bound once its Body, Lid, Hinge and Pane exist. If a part is missing, it warns once (`[HubShowpieces] Chest_Vault_Wood lacks Lid`) and skips that model.
  - DescendantRemoving forgets the model.
  - The prompt is any `StationPrompt` whose parent's `Station` attribute equals `Showpieces.Station` ("Crates"). MetaUI's own connection to the same prompt is untouched; this adds listeners and no writer.

### 4. VFX and lights
New HubWorldFx kind **Point**: an Attachment or a BasePart whose name matches a `Points.Anchors` pattern (first match wins) gets that row's emitters. A part anchor fills its box, as the fog does. Points run only within `Points.Range` (45) of the camera, so from the plaza or the Forge door they cost nothing. They share the hub ParticleCap (250, nearest first), the low-end path (LowEndRate 0, so all off) and the match and cutscene rules.

| Row | Anchors (count) | Rate (low-end) | Lifetime | Look | Expected live |
|---|---|---|---|---|---|
| Glint | `^FxGlint_` on chests (3 + 4), spills (2 + 2), piles (2): 13 | 0.25 (0) each | 0.45-0.65 | SPARKLES star, Size 0 → 0.7 at 35% → 0, #FFF6D8, LightEmission 1, LightInfluence 0, ZOffset 0.4, RotSpeed ±90, Speed 0 | 1.8 |
| MotesWood | `^FxMotes_Wood$` (1) | 1.5 (0) | 1.6-2.4 | amber specks #FFD27A → #FFB04A, Size 0.1 → 0.04, rise 0.3-0.6 at Spread 30, Drag 0.8, Accel (0, 0.25, 0) | 3.0 |
| MotesGem | `^FxMotes_Gem$` (1) | 2.5 (0) | 1.6-2.4 | violet specks #F0B8FF → #9F6BFF, same motion | 5.0 |
| WellDust | `^FxAnchor_WellDust$` (part, 1) | 3 (0) | 6-9 | dust 0.07, #FFF1D6, Transparency 1 → 0.45 → 0.45 → 1, LightEmission 0.5, LightInfluence 0.5, Speed 0.1-0.3, Spread 180, Drag 1, Accel (0, -0.02, 0) | 22.5 |
| Puff (HubShowpieces, Emit only) | each chest's `Mouth` | Rate 0, Emit 10 Wood / 12 Gem per Answer | 0.6-0.9 | sparkles #FFD27A / #E59BFF, Speed 3-5, Spread 35, Size 0.25 → 0, Drag 1.5, Accel (0, -6, 0) | burst only, 22 at most per 1.2 s |

- **Totals from inside the Vault:** 16 Point sources, about 32 expected live. With the five fires in range (about 130), the camera in the room sees about 162 of 250.
- **Glint pace:** about 3.3 glints a second room-wide, each at a random point. No flash is synchronised and nothing repeats faster than 1.5 Hz.
- **Lights:**
  - Vault_Well_Light `Glow`: a HubLighting row, LowEnd false, Wobble false.
  - Two `Spill` lights, owned by HubShowpieces.
  - All three are shadowless, so C43 holds.
  - The room's two chandeliers and four sconces are unchanged.
- **Caps:** CrateStage lights 8 → 11, cap raised 8 → 12. Town Glow 71 → 72 plus 2 Spill = 74 of 120.
- **Kept behaviours:**
  - The kept Beam's big-roll flash is unchanged: CrateService.announce → `CrateStage.LastBigRoll`; Rewards.flashBeam → `CrateStage.Beam` (a direct child) at Transparency 0.35 for 3 s. The new shaft sits on the same axis, stays at Transparency 0.82 or more, and is not named Beam.
  - Nothing new stands in the column above y 221.5 inside the well rect.
  - The shaft Beam has no runtime owner. It is one quad and stays on.
  - The well's real sky shows while InteriorFade fades Upper, as today.

### 5. Honesty: the room is a showroom
- **Same for everyone:** no state reads a wallet, the price, odds, pity, owned items, time since the last roll or anyone else's purchase. Every client animates only for its own player.
- **No outcome theatre:** room chests never open past 15°, never show contents or item silhouettes, and never take rarity colours (the Gem's violet is its constant tier colour). They never react to a roll, a near-miss or a big roll. The existing Beam flash stays exactly as today and is not amplified.
- **No pressure:** no countdowns, "limited", stock counts, prices, arrows or words in the room. No light pulses faster than about 0.3 Hz, and nothing flashes.
- **The answer is to the player's own press, not a purchase.** It fires when the Chests panel opens, and the panel shows odds before Open (CratesPanel, CrateService and PolicyGate untouched). It is identical whether or not the player can afford a chest.
- **The paid random chest does not greet** players whose PaidRandomAllowed is not true (section 3).

### 6. The opening scene: recommend LATER, Aiden's call after Gate C
Do not replace `ReplicatedStorage.Assets.Models.Chest_Wood` / `Chest_Gem` now. Reasons:
1. The cutscene is Studio-only behind Theme.Cutscene and Voxel3D until Gate C, so no player sees either chest before then.
2. Its clips (Chest_Drop, Chest_Rattle, Chest_Burst, Chest_IdleBreath, from art/blender/vw_chest_clips.blend) move parts in studs on a chest about 6 × 4.6 × 4.2. A new chest means re-keying all four clips and re-proving C50 (440 samples) and C51 (8 exits), which would double this feature.
3. In each place, the chest matches what stands beside it: the voxel cutscene chest sits beside the voxel character, and the room chest sits in the hand-modelled room. "The chest is voxel" was also the Game Master's assumption inside Aiden's 2026-11-03 plan, so changing it is his decision.
4. Continuity is handled now: same tier palettes and the same silhouette (barrel lid, two bands, front hasp). Today's orange and green room chests break it more than the new ones will.

What a later swap needs:
- Models `Chest_Wood` and `Chest_Gem` with MeshParts Body, Lid and Lock (Lock separate, since Burst throws it) and Body attachments Hinge, Mouth and LockSeat, at the cutscene's size or with re-keyed clips. The room chests already use these names.
- The four clips re-exported.
- C50, C51 and the GoldenHour look re-proven.
- One more texture download for every client (Assets is replicated).

Gate V shows the two chest styles side by side so Aiden can choose.

### 7. Checks
**C123 (new, WorldHarness plus WorldProbe; the town only)**, seven marks. `ServerStorage.VoxelTest` attribute `VaultMarks` counts the marks passed. Each mark's control fails first.

| Mark | Side | Passes when | Control (must fail) |
|---|---|---|---|
| Hidden | server | Every BasePart under both CrateDisplay models: Transparency 1, CastShadow, CanCollide, CanQuery and CanTouch false. Every Light under them off. `HubDress.Report().Layout.hidden` = 14 (Wood 6 + Gem 8, read in Edit). | Set `CrateDisplay_Wood.Body.Transparency = 0`; fails on that part only; restore. |
| Placed | server | One each of Chest_Vault_Wood and Chest_Vault_Gem under `CrateStage.Building.Interior`, with Body, Lid, Lock (Gem: Crest), Spill_Pane, Collision_Body and attachments Hinge, Mouth, LockSeat. Bounding-box bottom 205.000 ± 0.05 on its plinth's top, centred ± 0.1. Front: the pivot's +Z (its -LookVector) `· (-1, 0, 0) ≥ 0.99` (section 1 makes the model front +Z, and a Roblox LookVector is -Z; corrected 2026-11-07 after review #4). Inside the plinth's 6 × 6. Visual parts not solid; Collision_Body solid and not queryable. No tag or attribute, except `KitArt` on the placed model's top instance. Spills on their plinths. Vault_Well_Light, WellShaft and FxAnchor_WellDust present, ShaftTop inside the well rect, nothing new above y 221.5 in the well column. | Pivot Chest_Vault_Wood +0.5 y; fails; restore. |
| Idle | client | Camera at (70, 212, 79) looking +X, player at (66, ·, 79) with the prompt hidden, 4.0 s: each lid's angle min ≤ 0.2° and max = BreathDegrees ± 0.2, period ± 10%. Gem crest yaw advances 144° ± 10%. Pane and light track the angle within 0.02. Hinge sign: the lid front edge rises as the angle grows. | `_SetPaused(true)`: no motion, fails. |
| Near | client | Player at (72, ·, 79) shows the real prompt; both bases reach NearDegrees - 0.3 within 0.55 s. With `PaidRandomAllowed` set false by the server for the test player: the Gem leaves Near within 0.7 s and the Wood stays. Restored true: the Gem returns. Prompt hidden: both back at or under BreathDegrees + 0.2 within 0.9 s. | Prompt `Enabled = false` while standing there; no Near, fails; restore. |
| Answer | client | A real E (or the InputHold transport): each lid peaks at 15 ± 0.5 within 0.25 s (Gem 0.08 s later), one Answer each, 22 or fewer puff particles, `ChestRattle` played once, `HubPanels.CratesPanel` visible. A second press inside 1.2 s adds no Answer. | `_SetPaused(true)` then press: no Answer, fails. |
| Rest | client | Mode set → both lids at rest within one Heartbeat and 0 writes over 2 s. Cutscene attribute → the same. Back → Idle resumes. `_SetLowEnd(true)` → lids 0, Spill lights off, 0 Point emitters enabled. `_SetReduced(true)` → angle 2 still, crest still. All restored. | Skip the Mode flip: lids still move, so the rest assertion fails. |
| FX | client | From (70, 212, 79): 16 Point sources registered, all on, HubWorldFx expected ≤ 250. A lid glint attachment's WorldPosition moves ≥ 0.1 between angle 0 and 8. WellShaft Enabled. Vault_Well_Light `Glow` on in the hub and off in Mode. From the Forge door (C117's spot): 0 Points on. | `HubWorldFx._SetLowEnd(true)`: 0 on, fails the hub expectation; restore. |

**Updates:**
- **C115:** add `Report().Layout.hidden` = the BasePart count under the Hides paths read in Edit (14), so a hide that missed a part fails here too. Contract lines and TOWN_PLINTHS are unchanged. They now prove the kept contract, not the look; C123 proves the look.
- **C34:** unchanged on purpose. CrateDisplay 2, HubStation 15, STATIC_PART_BUDGET 3,500; map parts in play expected about 1,828.
- **C116:** the Edit Glow reading gains `Vault_Well_Light = 1` (72). Hub 72 of 72 on; low-end still 18.
- **C117:**
  - WorldProbe's EMITTER_NAMES and ROWS gain Glint, MotesWood, MotesGem and WellDust as "Point".
  - The Sources mark expects Point = 16 from the Edit count of MapTown names matching the Points patterns, each with its row's values.
  - The Forge-door Fx marks keep today's values (no Point within 45).
  - New VaultFx sub-marks (hub / lowEnd / off) as in C123 FX.
- **C118:**
  - Server: aim 3,500 unchanged (about 1,828), MapTown empty after dressing.
  - Client: Costs now cover HubLighting, HubWorldFx and HubShowpieces. Paused costs 0; on, the three together stay under 1 ms a frame and HubShowpieces alone under 0.1 ms with both chests animating.
- **C119 (DressControls):** three Hides fixtures on copies:
  - A correct hide hides every part, and the copy's MapPrint contract before and after is equal.
  - A hide reaching a ProximityPrompt is refused.
  - A missing or not-listed-zone path makes `CheckLayout` false with that reason.
  - As built (after review): a wrong-class target (a light), a path under a Drops row, and an empty HideRefuseClasses list each make `CheckLayout` false with that reason; `HubDress.Hide` on an instance inside the place is refused and changes nothing.
- **C114 (Polish-off boot):** add a read of every BasePart under both CrateDisplay models (Transparency, CanCollide, CanQuery, CastShadow) and every Light's Enabled, equal to the Edit reading. No HubShowpieces is loaded. MapPrint.Sources equal (MapTown gains 17 parts in both readings).
- **C43:** unchanged. It already fails on any shadowed light that is not a Plaza lamp or a chandelier.
- **Regression in the town:** C48 (big roll: LastBigRoll changes, Beam at 0.35 then 1 after 3 s), C50 and C51 (a real roll from the Vault plays the cutscene; the room rests and resumes after), C115-C122, C80, C82 and C83.

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SH/MetaConfig | Layout without Hides; Effects with Fire, GroundFog, Fireflies and Banner; 8 Glow rows; no Showpieces | Add Layout.Hides and HideRefuseClasses, Effects.Points (Range, MaxSources 24, LowEndSources 0, Anchors, four rows), Glow.Lights.Vault_Well_Light, World.Showpieces. All inside the Polish block | – | Polish off: none of these exist |
| SSS/Services/HubDress | Drops, Moves and Adds, then dresses; Report().Layout | Validate Hides in checkTown (section 2); `hideAll` after the Adds and before dressing; `report.Layout.hidden`; CheckLayout stats `hides`; header doc updated. As built: `HubDress.Hide(target, refuseClasses)` for C119's copies only (refuses anything inside the place), sharing hideRefusal and hideAll; `HIDE_SWITCHES`, the engine light and effect classes a hide turns off | Layout.Hides, HideRefuseClasses | A bad Hides row skips the whole town (all or nothing, one warning). A hide changes no CFrame, Size, tag or attribute. Runs once. The Layout-false and Polish-off paths are untouched |
| CTL/HubWorldFx | Kinds Fire, Fog, Flies; one Range | Kind "Point": in onMapDescendant, after the banner test, an Attachment or BasePart whose name matches a `Points.Anchors` pattern gets that row's emitters. choose() uses `Points.Range` for Point and `FX.Range` otherwise. limitOf("Point") = MaxSources or LowEndSources. `HubWorldFx.MakeEmitter = makeEmitter` exported. Debug kinds gain Point | Effects.Points | An anchor on a moving Lid emits from its live Attachment position; the cached Position is only for ranking (it moves under 1 stud). Points follow the match and cutscene rules as fires do. A name matching two patterns takes the first |
| CTL/HubShowpieces (NEW ModuleScript) | – | Section 3 in full: states, math, policy gate, pauses, low-end, reduced motion, binding, Debug and Costs, Studio-only setters. The one writer of the showpieces' Lid and Crest CFrame, Spill_Pane Transparency and `Spill` lights. Puff emitters via HubWorldFx.MakeEmitter on each Mouth. Sfx.Play(AnswerSound) | Showpieces rows, Meta.Crates.Rows, Map.TownLayout, player Mode, CutsceneAttribute, PaidRandomAllowed, RewardFx.IsLowEnd and IsReducedMotion | Does nothing until Map.TownLayout is true. A model streamed out is forgotten and rebound on return. Never touches characters, prompts or panels |
| ClientMain | Inits the Polish controllers | Require and Init HubShowpieces under `Theme.Polish.Enabled`, after HubWorldFx | – | – |
| CTL/WorldProbe | C116-C122 client marks | Point registries; "Vault" commands (Idle, Near, Answer, Rest, FX, Start, Stop) writing "vault" marks; VaultFx marks; Costs include HubShowpieces | HubShowpieces.Debug, HubWorldFx.Debug and _Choose | Studio only, as today |
| VoxelTest/WorldHarness | C115-C122 | C123 server marks (Hidden, Placed) and commands `t123Begin`, `t123Policy {allowed}`, `t123Rest`, `t123Fx`, `t123End`, plus attribute `VaultMarks`. C115 hidden count. C117 Point expect. CHECK_IDS gains C123 | HubDress.Report, MapPrint | Restores every planted change. `t123Policy` sets only the test player's attribute and restores it |
| VoxelTest/DressControls | C119 fixtures | Three Hides fixtures (section 7) | – | On copies only |
| VoxelTest/MetaHarness | C34, C43, C48 | No literal changes (C34 CrateDisplay 2 holds). C114's switch-off reading gains the CrateDisplay property read | – | – |
| VoxelTest/MapPrint | Contract, Expected, Sources | As built: one read-only `MapPrint.Looks(map, tag)` (part Transparency, CastShadow, CanCollide, CanQuery, CanTouch and light Enabled under a tag, as a sorted hash), the dependency-free read C114's Edit and Polish-off sides share; the contract is unchanged | CollectionService | Studio only |
| Unchanged | CrateService, PolicyGate, Rewards (flashBeam), ChestCutscene, MetaUI, InteriorFade, HubLighting code, LobbyService, HubWalks, AudioWorld | – | – | They bind by tag or name, and every kept part keeps its path, tag, attributes and box |

## Data Flow
Remotes: none new. No remote, payload or handler changes.
- **Server → client:** at boot, before any player joins, HubDress writes the hidden properties on the kept CrateDisplay parts and lights, and they replicate. `Workspace.Map.TownLayout = true` as before. `PaidRandomAllowed` is read, not written, except by the Studio harness for the test player.
- **Client only:** HubShowpieces writes the Lid and Crest CFrames, the pane Transparency and the Spill lights on this client. HubWorldFx creates and toggles Point emitters. Sfx plays ChestRattle. Nothing reaches the server.

## Config (new rows only)
All in `ReplicatedStorage.Shared.MetaConfig` (this game's Balance), inside `if Theme.Polish.Enabled then`.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Meta.Hub.World.Layout.Hides | {string} | CrateStage.CrateDisplay_Wood, CrateStage.CrateDisplay_Gem | HubDress, C115, C119, C123 | Keep the contract, hide the look |
| Layout.HideRefuseClasses | {string} | ProximityPrompt, ClickDetector, SpawnLocation, Seat, VehicleSeat | HubDress | A hide never reaches what a player uses |
| Effects.Points.Range / MaxSources / LowEndSources | number | 45 / 24 / 0 | HubWorldFx | Room effects only when near; all off on low-end |
| Effects.Points.Anchors | {Pattern, Emitters} | 4 rows (section 4) | HubWorldFx, WorldProbe | New effects are rows |
| Effects.Points.Glint / MotesWood / MotesGem / WellDust | emitter rows | section 4 | HubWorldFx | Glints, motes, dust |
| Glow.Lights.Vault_Well_Light | {LowEnd, Wobble} | false, false | HubLighting, C116 | The well's light |
| Showpieces.Station | string | "Crates" | HubShowpieces | The prompt the chests answer |
| Showpieces.IdleRange / EvalSeconds | number | 60 / 0.25 | HubShowpieces | Lit and breathing when seen through the door; cheap re-reads |
| Showpieces.NearInSeconds / NearOutSeconds / AnswerCooldownSeconds | number | 0.35 / 0.6 / 1.2 | HubShowpieces | Motion tokens settle-like and ease-cam-like; one answer per press |
| Showpieces.Answer.PeakSeconds / DipSeconds / DipDegrees / SettleSeconds | number | 0.12 / 0.2 / 6 / 0.23 | HubShowpieces | The knock |
| Showpieces.AnswerSound | string | "ChestRattle" (existing Sfx row) | HubShowpieces | A sound with the motion (principle 3); no new asset |
| Showpieces.ReducedRestDegrees | number | 2 | HubShowpieces | A still, lit seam |
| Showpieces.Easing | 5 rows | as built (NearIn Quad Out, NearOut Sine InOut, the knock's legs) | HubShowpieces | Section 3's motion tokens as config (added as built) |
| Showpieces.BindGraceSeconds | number | 2 | HubShowpieces | A model still missing a part after this warns once (added as built) |
| Showpieces.WriteDegrees / WriteValue | number | 0.01 / 0.005 | HubShowpieces | Skip writes smaller than this (added as built) |
| Showpieces.Parts | names | Body, Lid, Crest, Spill_Pane, Spill, Hinge, Mouth | HubShowpieces, C123 | The cutscene's contract names |
| Showpieces.Models.Chest_Vault_Wood | row | CrateId "Wood", Breath 3° / 3.2 s, Phase 0, Near 8°, Peak 15°, Delay 0, Spill {0.75, 0.1, 0.1, 0.9, 15}, Puff (Count 10) | HubShowpieces | Tier 1 |
| Showpieces.Models.Chest_Vault_Gem | row | CrateId "Gem", Breath 3.5° / 3.8 s, Phase 1.3, Near 9°, Peak 15°, Delay 0.08, Spill {0.75, 0.1, 0.1, 1.0, 15}, Crest {10 s, 0.06, 2.4 s}, Puff (Count 12) | HubShowpieces | Tier 2, policy-gated greeting |

Content tables: `art/world/vault-placement.json` gains 8 interior rows (section 1). `art/uploaded-world.json` gains WorldAtlas4 and VaultShaft. `content/assets.json` gains both ids as verified.

## Existing System Interactions
| System | Interaction | Edge cases |
|---|---|---|
| HubDress / Layout | Hides run after the Adds, before dressing | A bad row skips the town (slice 5 dressing runs, one warning). The kept models keep their tag, so the Tags rule still keeps them |
| MapPrint / C115 / C114 | Contract unchanged (it reads no Transparency) | C114 now also reads the CrateDisplay properties, so a hide leaking into Polish off fails |
| CrateService, PolicyGate, CratesPanel | Untouched: the roll, the price, the odds card and the fail-closed gate | The room greets with the Gem only where PaidRandomAllowed is true |
| Rewards.flashBeam, CrateService.announce | Untouched; `CrateStage.Beam` is still a direct child and flashes 0.35 for 3 s | New pieces avoid the name Beam and the column above 221.5 |
| ChestCutscene | Untouched; Assets.Models.Chest_* unchanged | HubShowpieces and HubWorldFx rest while the cutscene attribute is true |
| MetaUI station wiring | Untouched; HubShowpieces adds listeners on the same StationPrompt | Opening the panel is MetaUI's; the knock is display only |
| InteriorFade | Chests and FX sit in Interior, which never fades | The well shows sky while Upper is faded, as today |
| HubLighting | One new Glow row | Spill lights are not named Glow, so it never writes them |
| HubWorldFx | New Point kind under the shared cap | From inside the Vault about 162 of 250 expected; far fires drop first if the cap ever binds |
| HubWalks, bots, V2.verifyTown | New solids only on the plinth tops | world-builder re-runs verifyTown: 91 walks, doors, clearances, caps |
| Sfx / AudioWorld | One existing row on Answer; no placed loop | The HUD Sound toggle applies |
| Theme switches | Everything behind Polish and the town; the switches stay Studio-only until Gate C | – |

## Build Order
1. **experience-designer** (Blender only, headless; no Studio, no upload, no Meshy):
   - Model the four pieces into `art/world/batch-20.fbx` and paint `world_atlas_4.png` and `fx_vault_shaft.png`.
   - Add the 8 rows to vault-placement.json (the fx rows with exact sizes, ShaftTop centred on the well rect, pile anchors at the pile tops).
   - Deliver:
     - Stills: `art/world/vault-chests-1-room.png` (from the door at the indoor camera), `-2-closeup.png` (both chests three-quarter view), `-3-side-by-side.png` (each room chest beside its cutscene chest).
     - The motion strip `art/world/strip-vault-chests.png`: breath, Near and Answer keyed to the Config numbers.
     - Manifest rows.
   - Checks: check_town_frozen (batches 1-19, fix-t40, fix-ceiling and fix-flat unchanged), atlases 1-3 byte-identical, re-import, weld simulation (flat faces ≤ 10% bent), budgets (showpiece 3,000 a model), the room check (plinth fit, Beam column, clearances, walks), and the Hinge sign render.
2. **Gate V (Aiden):** the stills and the strip. Changes go back to step 1.
3. **Game Master:**
   - Upload both images (Studio MCP upload_image). Record them in uploaded-world.json and assets.json. Freeze CELLS4.
   - Rerun make_world_kit.py, so world/49 gains the rows (MeshPart names Body, Lid, Lock, Crest, Spill_Pane; attachments; Spill lights).
   - Import 3D of batch-20.fbx: Aiden, or computer use with his OK. Settings: Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig.
   - File the 4 models into ServerStorage.WorldKit through a checked world/49 subset.
   - Verify MeshIds, names, attachments, PrimaryPart and pivot.
4. **world-builder:**
   - Regenerate `world/8g_town_art_vault.luau` (make_town_art.py) and place the rows into `ServerStorage.MapTown.CrateStage.Building.Interior`, building Vault_Well_Light with its Glow, attachments and WellShaft, FxAnchor_WellDust and the two pile anchors.
   - V2.TRIS gains the counts. V2.TOWN caps: CrateStage 28,000 triangles and 12 lights.
   - verifyTown unfiltered: ISSUES []. Touch nothing in Workspace.Map.
5. **luau-scripter:**
   - Can start after step 1 fixes the names, and runs in parallel with steps 3-4.
   - Order: MetaConfig rows → HubDress hides → HubWorldFx Points and MakeEmitter → HubShowpieces → ClientMain → WorldProbe → WorldHarness C123 and updates → DressControls fixtures → C114 read.
   - Prove: C123 with each control failing first, the updated C115-C119, C114 in a Polish-off boot, and the regression list.
6. **luau-reviewer** (with Foreman findings), then fixes until PASS. Then the Game Master runs the mirror and `foreman.mjs mirror-gate` (must PASS).
7. **roblox-playtester** (structure), then the Game Master in play: C123, the regression list and four stills (`art/world/vault-look-01-door.jpg`, `-02-prompt.jpg`, `-03-chests.jpg`, `-04-shaft.jpg`). Then **computer-player** (the walkthrough below).
8. **Aiden:** the Vault look in play (joins Gate H if it is still open). Save in Studio.

## Part Budget impact
| Area | Before | Added | After | Cap |
|---|---|---|---|---|
| CrateStage triangles | 20,216 | ≤ 5,344 (Wood 1,900, Gem 2,800, spills 640, panes 4) | ≤ 25,560 | 28,000 (was 24,000; raised for the showroom) |
| CrateStage parts (MapTown) | 130 | 17 (chests 11, spills 2, light anchor 1, dust anchor 1, pile anchors 2) | 147 | 240 |
| CrateStage lights | 8 | 3 (Well Glow 1, Spill 2) | 11 | 12 (was 8) |
| Town triangles | 227,333 | ≤ 5,344 | ≤ 232,677 | 350,000 |
| Town lights | 71 Glow | +1 Glow, +2 Spill | 74 | 120 |
| Workspace.Map parts in play | 1,811 | 17 (the 14 hidden kept parts already count) | about 1,828 | 3,500 aim, 5,000 hard |
| Texture memory | about 94 MB | +5.3 MB (1024 sheet) +0.1 MB (shaft) | about 100 MB | 160 MB |
| Expected particles, camera in the Vault | about 130 | about 32 (+ bursts of 22 or fewer) | about 162 | 250 |

## PLAY-TEST WALKTHROUGH
Goal: prove, with real walks and a real E press in the town, that:
- the old display chests are hidden but still in the contract;
- the new chests stand on the plinths;
- they breathe, notice, answer and rest as specified, with the paid-random greeting gated;
- the room's effects and lights run within the caps.

Proof: `ServerStorage.VoxelTest` attribute `VaultMarks`, expected 7 within 5 s of step 8. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("VaultMarks")`. Also expected: C123 PASS and C115, C116, C117 and C118 PASS in `ChecksPassed`.

Controls:
- Movement: `character_navigation`.
- Prompt: E via `user_keyboard_input`. Fallback: `Workspace.Map.CrateStage.PromptAnchor.StationPrompt:InputHoldBegin()` / `InputHoldEnd()` (Client), reported as a transport.
- Panel close: `PlayerGui.HubPanels.CratesPanel.TitleBar.CloseButton` via `user_mouse_input`.
- Harness: `H(cmd, args)` = `ServerStorage.VoxelTest.HarnessCall:Invoke` (Server). Client state: `HubShowpieces.Debug()` through WorldProbe, and `scripts/ClientUiQuery.luau`.

Hazards per zone:
- `Workspace.Map.CrateStage`: none. The plinths can be jumped onto, which is not expected.
- `Workspace.Map.SpawnPad`: a harmless 6-stud terrace drop.
- Everywhere else: none.

Steps (`start_stop_play is_start: true`; first `H("t123Begin")`, which zeroes VaultMarks, starts the client sampler and runs the Hidden and Placed marks):
1. Spawn at `Workspace.Map.SpawnPad.SpawnLocation` (0, 207.6, 76). Expect `Workspace.Map:GetAttribute("TownLayout") == true`, 0 `[HubDress]` lines, `HubDress.Report().Layout.hidden == 14`, and VaultMarks 2.
2. Walk by the east side stair and the Vault door (60, 208.5, 79) to (66, 202, 79), inside the room and 11 studs from `CrateStage.PromptAnchor`, where the prompt is hidden. Stand 4.5 s. Expect the Idle mark: both lids breathing, the Gem crest turning, the panes lit at the seam. VaultMarks 3.
3. Walk to (72, 202, 79). Expect the prompt shown and both lids at Near within 0.55 s. Run `H("t123Policy", {allowed = false})`: the Gem drops to Idle and the Wood stays. Run `H("t123Policy", {allowed = true})`: the Gem returns. VaultMarks 4.
4. Press E. Expect both lids to knock (peak 15° within 0.25 s, Gem 0.08 s later), a sparkle puff, ChestRattle once, and `HubPanels.CratesPanel` visible with the odds shown on its cards. Close it with `CratesPanel.TitleBar.CloseButton`. VaultMarks 5.
5. Run `H("t123Rest")`. The harness sets and restores Mode, the cutscene attribute, the low-end override and the reduced-motion override in turn. Expect the Rest mark. VaultMarks 6.
6. Run `H("t123Fx")` from (72, 79). Expect 16 Point sources on, expected live ≤ 250, WellShaft enabled, Vault_Well_Light on, and lid glints moving with the lids. VaultMarks 7.
7. Optional regression: run `H("check", {id = "C48"})` in the room and watch `CrateStage.Beam` flash 0.35 for about 3 s through the well, then return to 1.
8. Bridge the client marks: Client `WorldProbe` `Run:Invoke("Client", "C123Client", "vault", 5)`, then Server `H("clientEvidence", {id = "C123Client", json = <that result>})`, then `H("t123Tally")`. Read the proof (VaultMarks = 7), run `H("t123End")` and `H("check", {id = "C123"})`, stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

As built (luau-scripter, 2026-11-07): the client marks (Idle, Near, Answer, Rest, FX) reach the server only through the clientEvidence bridge, since no remote may carry them, so VaultMarks stays at 2 through steps 2-6 and reads 7 only after step 8's bridge and `t123Tally`. The per-step counts above are what each step proves, not a live reading. C117's Fire mark needs the camera inside the forge, about (80, 202, 16), because AmbFire's roll reaches only 36 studs.

Abort if:
- the output shows `[HubDress] town layout skipped` or a `[HubShowpieces] … lacks` line;
- `TownLayout` is not true;
- any CrateDisplay part is visible or solid;
- Chest_Vault_Wood or Chest_Vault_Gem is missing;
- E in range opens nothing on two tries (a wiring break, not the player);
- the play view does not render (RenderStepped 0): report it, and use the InputHold transport for the press. The motion marks run on Heartbeat and still read.

## Risk Areas
- **[MEDIUM] Weld rounding on bevelled trim** (history: T64, T66).
  - Mitigation: support loops, the weld simulation at 10% or less on flat faces, and a Game Master still of one imported chest under the room's light before placement.
- **[MEDIUM] Two chest styles: hand-modelled room, voxel cutscene.**
  - Mitigation: shared palettes and silhouette; Gate V shows them side by side; the swap path is designed (section 6).
- **[MEDIUM] Phones.**
  - Cost: +5.3k triangles, +5.3 MB, 16 Point emitters (only within 45 studs), 3 lights.
  - Low-end drops motion, motes, glints and spill lights. Still not measured on a real phone (open risk V9, ask 13).
- **[LOW] The hide is all or nothing with the town.** A typo in Hides falls back to the slice 5 hub with one warning. That is intended, and C123 and C115 catch it.
- **[LOW] Glints read as flicker.**
  - About 3.3 a second room-wide, random, small, never synchronised.
  - Off on low-end and in reduced motion. Rate is one row if Aiden finds it busy.
- **[LOW] Neon pane at partial transparency may read flat.** Judged in the designer's still and the Game Master's look; PaneOpen is a row.
- **[LOW] Real sun through the faded roof plus the fake shaft may double up at some angles.** Shaft transparency is a row; Aiden's look decides.
- **[LOW] Players can still climb the plinths and stand on the chests' boxes, as today.** No barrier is added (T57 family).
- **[LOW] ChestRattle has not been heard by anyone** (ask 25). It is one row and can go to "" (silent) if he dislikes it.
- **[LOW] Import 3D and the save need Aiden or his OK** (no standing computer-use grant).
- **Rollback:**
  - `Layout.Hides = {}` plus deleting the 8 new rows' instances from `ServerStorage.MapTown.CrateStage.Building.Interior` gives today's Vault.
  - `git revert` the code.
  - Polish off is untouched throughout. The saved Workspace.Map is never edited.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Gate V, before anything is imported: look at art/world/vault-chests-1-room.png, -2-closeup.png, -3-side-by-side.png and strip-vault-chests.png. Say yes to the two new Vault chests (an oak chest with brass bands; a purple-and-gold gem chest with a turning crystal), the coin and gem spills and the light shaft, or what to change. Also: the opening cutscene keeps its voxel chests for now (recommended: revisit after Gate C); say if you want them re-cut to the new shape later", "since": "2026-11-06" }
- { "gate": "studio_ui", "ask": "After Gate V: press Import 3D for art/world/batch-20.fbx yourself (Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig), or tell the Game Master to do it and the File > Save after integration by computer use. The MCP cannot import or save", "since": "2026-11-06" }
- { "gate": "studio_ui", "ask": "Vault look: play in Studio (Polish and the town are on there; press Play). Walk into the Vault, stand at the Chests prompt, open and close the panel, and say yes or what to change: the lid breath and the knock, the glints, the light shaft, the rattle. If Gate H (ask 32) is still open, answer both together", "since": "2026-11-06" }

ARCHITECTURE COMPLETE