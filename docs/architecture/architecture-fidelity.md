# VOXELWARS FIDELITY — Architecture Document
Cycle: voxelwars v1, feature design 3 | Studio: not provided (state.json names 0024ab07-4008-44ca-a220-45f76f21806c, place "VoxelWars", placeId 102398406188704; I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-fidelity.md (Game Master files it)
Architecture: T-Interactive/games/voxelwars/architecture.md (bots) + architecture-hub.md (rev 2 + rev 3 textures). This is a **companion feature document**: file it as `architecture-fidelity.md`. Every section of the two existing documents not named here is unchanged. | Task: TYPE C: visual fidelity pass, a Minecraft-proportion blocky character, and animations authored in Blender.
Task type: C-HYBRID | Genre: Hypixel-style voxel minigame network (Aiden's choice)
Feature: Fidelity v1: PBR block materials with studs, golden-hour lighting stack, prop detail pass, crisp UI, one blocky character for everyone (Locker look picker), and a code-driven Blender animation set
HOOK: Six voxel minigames that always start (honest [BOT]s fill empty seats), and every match pays Gold and XP into an autumn island hub where you unlock classes, open crates and fight for a statue on the leaderboard podium.
ORIGINALITY CHECK: RISK
Originality source: carried from cycle voxelwars v1 feature design 2 (online, apis.roblox.com omni-search 2026-10-29). This feature changes the look, not the loop, the metadata or the place structure, so the verdict carries. The blocky character moves the look closer to Minecraft. That is managed by the IP guards in Core Concept, not by a new check.
CONTENT LABEL TARGET: 16+ declared
KITS USED: none
PART BUDGET: 2770 (hard limit 5000; actual before this cycle 877 static Map parts per the Task, 875 in the last world-builder report, plus runtime rigs)

Inputs I used: luau-notes; both architecture files; experience-designer-look.md; world-builder-hub.md; state.json; textures manifest, uploaded.json and make_textures.py; the src-mirror (CharacterService, CosmeticService, Bot, BotService, CombatService, VoxelService, InventoryService, Interact, Participant, MatchEvents, StatsService, MetaConfig, Config, Net, IconRects, MetaUI Locker, UI, schema-guard). I also folded in the coordinator's two mid-run messages: Minecraft proportions, and the mc_pack reference with its `build_pack.py` and preview images.

## Overview
Aiden asked for four things on 2026-10-29: fidelity, studs, the character, and animations. Each maps to a track that can run without the others, because every new asset is optional at runtime: when it is missing, the game renders as it does today.

1. **Blocks.** Each MaterialVariant gets a stud colour layer, a normal map (studs, block-edge bevel and pixel relief) and a roughness map.
2. **Lighting.** Future lighting, bloom, colour grade, sun rays, sky and clouds, still golden hour.
3. **Props.** A detail pass that takes the hub from 877 to at most 2,172 static parts: stepped bevels, trims, layered canopies and stall keepers.
4. **UI.** Pixelated resampling on every pixel-art image, and pixel-font sizes snapped to multiples of 8.
5. **Character.** One blocky rig for everyone (players, bots, mannequins, NPCs, statues):
   - Minecraft proportions at **3/16 stud per skin pixel**, so it is 6 studs tall, exactly 2 blocks.
   - Humanoid R6 with the R6 Motor6D names, built from Config in code.
   - Look picked in the Locker Head tab (Skin, Hair, Eyes, and Hats as before).
6. **Animation.** Clips are authored in Blender and exported to JSON, then to a Luau data module. A client `AnimationPlayer` drives `Motor6D.Transform` on every visible rig. Action clips arrive through server-set character attributes. **No Roblox Animation assets are used.**

**IP guards (binding on every track):**
- Never import anything from `mc_pack`: no PNG, FBX, blend, skin, item, TNT texture or "Steve" name.
- Port only its numeric motion key tables (Idle, Walk, Run, Attack, Sneak), which are generic motion.
- Our default skin is original art. It has no teal shirt over blue jeans and no Steve/Alex likeness.
- No Mojang texture, item design or name appears anywhere.
- Metadata never says "Minecraft".

## Feature Scope
- **Flavour:** C-HYBRID.
- **Agents:** experience-designer (textures, skins, icons, apply chunks, UI build), world-builder (props, cosmetic models, NPC spots), luau-scripter (code), and the Game Master (Blender authoring and export, 86 image uploads, Studio gates).
- **World changes:** yes.
- **New remotes:** none. The attack surface is unchanged; the only server-to-client channel added is server-set attributes.
- **Current actuals:**
  - Scripts: 62 in the mirror (gate PASS).
  - Static Map parts: 875 to 877, of which 406 are textured.
  - MaterialVariants: 20, plus 1 GrassTop face.
  - Icon atlas v2: 130150865611391 (64-px cells of 16-px art).
  - Bots use an engine R15 `RigTemplate` and play R15 walk 507777826.
  - Players load their own Roblox avatar (`LoadCharacter`, no StarterCharacter).
  - Schema: `SCHEMA_VERSION 2`, and no `.schema-snapshot.json` exists yet.
  - The game is published with label Mild, Violence Repeated/Mild.

## Content Label
The declared label stays **Mild (Violence Repeated/Mild); audience 16+**. Paid random items are already declared. This feature adds no descriptor:
- The death animation is a sideways tip-over with no gore.
- The hit flash is a 0.25 s red tint on the body textures, the genre's damage cue, not blood.

Not put in: ragdoll gibs, blood decals, any TextBox, skin upload or drawing. Skins are fixed config rows of our own art, so there is no user-generated imagery.

## Kit Composition
Base: none (petsim does not fit). ReceiptService remains the only `ProcessReceipt` and this feature does not touch it. No audio is added.

## Feature Design

### 1. Block materials v2 (experience-designer, Game Master uploads)

**Why the blocks look flat:**
- The variants carry only a ColorMap, so a face lights as one plane. Under ShadowMap or Voxel there are no specular highlights either.
- The 512-px nearest-upscale is crisp at mip 0. The softness Aiden sees comes from Roblox's quality-based texture downscale and mipmapping at distance.
- So more source pixels do not fix "flat"; depth maps plus Future lighting do.

**Decision:** keep 512-px colour, add a 512-px normal map and a 256-px roughness map per variant.

**Stud pattern: 2×2 studs per block face** (one stud per 8×8 art pixels, 1.5-stud pitch).
- Why not 3×3 (true 1-stud pitch): it straddles the 16-px art grid at 5.33 texels a stud, so studs cut pixels in half and read as noise.
- Why not 4×4: it reads as fine-grained texture, not studs.
- 2×2 lines up exactly with the pixel art and reads as a classic Roblox brick top.
- `STUD_GRID` is a generator flag. experience-designer renders a 2/3/4 comparison on one Stone and one Grass block in the board for Aiden to veto (not a gate).

**Generator `tools/textures/make_textures.py` v2** (experience-designer extends it; same seeds, so the art stays the same).

Per asset it writes:
- `512/<Name>.png`: colour v2 = today's 16-px art, nearest x32, plus the **stud colour layer**, composed at 512 (not 16) so the rings are smooth.
  - A 1-px-at-512-scale light rim (+10% value) on each stud's upper-left arc.
  - A soft −8% occlusion ring on its lower-right arc.
  - A +4% cap highlight.
  - Opacity `STUD_COLOR_STRENGTH = 0.35`, so it stays subtle.
- `normal/<Name>_n.png`: 512², tangent-space, **OpenGL convention (+Y green up)**. Sum of three height fields, then Sobel → normal:
  - (a) Studs: cylinders of radius 0.30 of the stud cell, cap height 1.0, 6-px bevel at 512.
  - (b) A block-edge bevel 10 px wide at 512, so every block edge catches light.
  - (c) Pixel relief: per-texel height from art luminance, quantised to 3 levels, 3-px bevel per texel step, strength `RELIEF[block]` = Cobble/Stone/Gravel/Bedrock 0.8, Planks/Wood/Log/Chest 0.6, Brick 0.7, Dirt/Sand/Snow 0.35, Wool/Bed/Clay/Quartz/EndStone/Obsidian/Leaves/Grass 0.25.
  - Verification tile: a lit-from-above stud must look raised in Studio. If it looks sunken, set `NORMAL_FLIP_G = True` (one flag) and re-export.
- `rough/<Name>_r.png`: 256², greyscale. Per block: Stone/Cobble/Gravel/Bedrock 0.85, Dirt 0.9, Sand 0.88, Planks/Wood/Log/Chest 0.75, Brick 0.8, Wool/Bed 0.95, Clay 0.7, Quartz 0.45, EndStone 0.7, Obsidian 0.25, Snow 0.6, Leaves 0.8, Grass side 0.85. Stud caps are −0.15 (slightly glossy, like classic plastic studs).
- **GrassTop** (a `Texture`, which cannot take normal or roughness maps): colour v2 only, with the stud colour layer at 0.5 strength so the top still reads studded. This is accepted, and the most-seen grass is the hub slab.
- Glass and Barrier: no variant, unchanged.

**Apply chunk `art/textures/apply-materials.luau` v2** (experience-designer, Edit, idempotent):
- Sets `ColorMap`, `NormalMap`, `RoughnessMap` on `MaterialService.VW_<id>`, keeping `BaseMaterial`, `StudsPerTile = 3` and `MaterialPattern Regular`.
- Updates the GrassTop face template.
- Reads ids from `art/uploaded.json` (v2 entries `role: "variant"|"normal"|"rough"|"face"`).
- Returns counts.

**Memory, as an uncompressed upper bound, RGBA with mips (×1.33).** The GPU block-compresses, so the real number is lower and is measured, not assumed.

| Set | Count × size | Upper bound |
|---|---|---|
| Colour v2 (replaces today's 22) | 22 × 512² | 29 MiB (today's figure; no change) |
| Normal | 21 × 512² | 29 MiB |
| Roughness | 21 × 256² | 7 MiB |
| Total block materials | | ≈65 MiB raw, ≈+36 MiB over today |

**Fallback ladder.** Each step is an asset swap in the apply chunk, with no code change:
- F1: normals at 256 (−22 MiB).
- F2: 4 shared family normals (Rough stone, Wood, Soft, Smooth), about −24 MiB.
- F3: drop roughness (−7 MiB).
- F4: colour at 256.

`mc_pack` uses 128-px textures. I rejected that as the default because the bilinear edge gets 4× softer up close, which is the "blurry" Aiden named; it stays available as F4-and-below.

### 2. Lighting (luau-scripter via Config; Technology by Aiden)
LobbyService already applies `Meta.Hub.LightPresets[LightPreset]`. The preset rows gain a `PostFx` block. LobbyService creates or updates named instances, and the same applies in arenas because they share Lighting.

**`Lighting.Technology = Future`.** No script can set it: luau-notes says Technology is not even readable at plugin security. So it is a `studio_ui` gate for Aiden: Properties → Lighting → Technology → Future, then save. PBR maps also render under ShadowMap, so nothing breaks before he does it.

**GoldenHour (default) additions:**
- Lighting: GlobalShadows true, ShadowSoftness 0.12, EnvironmentSpecularScale 0.6, EnvironmentDiffuseScale 0.55, ExposureCompensation 0.15, GeographicLatitude 35. ClockTime 17.2 and Brightness 2.4 are kept.
- `Lighting.VW_Bloom` (BloomEffect): Intensity 0.4, Size 24, Threshold 1.4. Only Neon, the sun and lamps bloom.
- `Lighting.VW_Grade` (ColorCorrectionEffect): Brightness 0.02, Contrast 0.1, Saturation 0.12, TintColor #FFF0DC.
- `Lighting.VW_SunRays` (SunRaysEffect): Intensity 0.05, Spread 0.55.
- `Lighting.VW_Sky` (Sky): default skybox textures (no upload), SunAngularSize 14, MoonAngularSize 9, StarCount 1500, CelestialBodiesShown true.
- `Workspace.Terrain.VW_Clouds` (Clouds): Cover 0.42, Density 0.32, Color #FFE3C4.
- Atmosphere rows as today.
- Point lights: world-builder sets `Shadows = true` on the 4 Plaza LampPost lights only, and every other PointLight `Shadows = false` (phone cost).

**BrightNoon:** the same keys at Bloom 0.3, Grade Saturation 0.05 with Tint #FFFFFF, SunRays 0.03, and Clouds Cover 0.3 with Color #FFFFFF.

Engine quality levels already drop bloom, sun rays and shadows on weak phones. No DepthOfField: it blurs the boards and costs phones.

### 3. Props detail pass (world-builder)
Voxel rules hold: no wedges, cylinders or meshes. "Bevel" means a stepped 0.5-stud strip along a box edge. Textured block parts follow rev 3 (`BlockType` plus variant) and now show studs. Accents stay SmoothPlastic palette hex. Merge boxes wherever a strip is one colour. World-builder also fixes any wall still off the 3-stud grid (look #15).

| Zone (Workspace.Map.*) | Now | Cap | Detail to add (by technique) |
|---|---|---|---|
| HubIsland | 30 | 110 | stepped edge overhangs, hanging dirt/root voxels under the rim, 2-layer grass tufts on the edge |
| SpawnPad | 27 | 60 | 0.5 trim ring #847F75, corner lantern cages (4 posts + cap) |
| Plaza | 51 | 140 | benches with legs, back slats and armrests; lamp-post cages and caps; pumpkin stems and leaves; bevelled ring |
| Walkways | 37 | 90 | edge curbs, fence post caps |
| Spine | 10 | 30 | curb trims |
| ArenaPortal | 33 | 120 | arch built as 3 stepped depth layers, inset rune trim (Neon #B26CFF strips), bevelled base steps |
| LeaderboardRow | 50 | 130 | board frames with corner blocks, podium steps 3-tier, hanging banners in board colours |
| ClassesHall | 90 | 230 | pillars with base and cap rings, roof beams, bay frames, class banners |
| IndexLibrary | 88 | 200 | bookshelf rows (book-spine voxels in 4 colours, merged per shelf), window insets 0.5 deep, roof shingle steps |
| Garden | 47 | 110 | planter boxes with trims, pumpkin patch, stepping stones |
| ShopStall | 75 | 170 | striped awning in 2 stepped rows, crate stacks with corner trims and plank bands, sacks, keeper spot |
| UpgradesStall | 39 | 140 | anvil (4 stacked boxes), tool rack, awning, keeper spot |
| LockerBooth | 30 | 120 | wardrobe, mirror frame, cape rack, keeper spot |
| CrateStage | 40 | 130 | stepped stage, curtain folds (alternating 0.5 depth), crate displays with corner trims and clasps raised 1 block, sign facing the spine |
| TrainingYard | 67 | 120 | dummies with voxel heads and straw tufts, target boards |
| Decor | 149 | 260 | trees: trunk + 4-voxel root flare + 3 offset canopy layers + droop voxels; rocks 2-layer; fence posts |
| HubWaypoints | 12 | 12 | none |
| **Static total** | **875** | **2,172** | |

**Ambient vs reactive (no dead zones):**
- The canopies keep `LeafFall`.
- The keepers are runtime rigs from `HubNpcSpot` that idle with `Idle`.
- On `StationPrompt` shown, MetaUI turns the keeper's head toward the player. This is a client-only, procedural Neck yaw of at most 45° through `AnimationPlayer.LookAt(model, target)`.

**HubNpcSpot** keeps its tag and gains attributes `LookSkin: string`, `LookHair: string`, `LookEyes: string` (from `Meta.Character.NpcLooks`; ShopStall, UpgradesStall and LockerBooth get rows 1-3). `TorsoColor` and `LegsColor` are retired.

**CastShadow discipline:** CastShadow false on parts under 1 stud in every dimension and on the HubIsland underside layers (Stone1-3).

### 4. UI crispness (experience-designer build, luau-scripter wiring)
- **Pixelated resampling.** Every ImageLabel or ImageButton that shows pixel art gets `ResampleMode = Enum.ResamplerMode.Pixelated`: atlas icons, Locker look icons, the skin preview icons and the CrateReveal item. Soft images (`Glow` 100581360299627, gradients) stay `Default`.
  - `IconRects`/MetaUI `setIcon` sets it at runtime for cloned cards (`Meta.UI.IconResample = "Pixelated"`).
  - **Atlas cells stay 64 px.** With Pixelated sampling, 16-px art is crisp at any size. Roblox caps uploads at 1024 px, so 128-px cells would need two or more atlas pages for no visible gain.
- **Pixel font sizes.** Labels in Arcade (Press Start style) keep `TextScaled = false`. A new `UI.SnapPixelText(label)` sets TextSize to the largest of `Meta.UI.PixelTextSizes = {8,16,24,32,40,48}` that fits the label's AbsoluteSize, and re-runs on `AbsoluteSize` change. This avoids blurry half-sizes and the TextScaled traps in luau-notes.
- **Atlas v3** = v2 + 20 look icons (6 skins, 8 hair, 6 eyes: head renders 3/4 view at 16 px) + 5 re-rendered hat icons (the hats change shape) in free cells. One upload; `IconRects.Atlas` takes the new id.

### 5. The character
**Decision: one code-built rig, Humanoid `RigType = R6`, R6 part and Motor6D names, Minecraft proportions at `PxStuds = 3/16`.**

Why 3/16 and not the Game Master's 1/6:
- A block is 3 studs = 16 px, so a skin pixel equals a block-texture pixel.
- The body is 32 px = 6 studs = exactly 2 blocks, which matches the arenas' 2-block tunnels and bridges by eye.
- The mc_pack key tables port unchanged.
- The cost: legs grow to 2.25 studs, handled by `HipHeight 0.25`, which C39 measures.

Why build it in code instead of using a Model in StarterPlayer:
- One source (`Config.Character.Rig`) for players, bots, mannequins, NPCs, statues and the Locker preview.
- It survives a Studio save without a world-builder-owned model.
- The harness can compare it to Config.

Why R6 and not R15 or a custom humanoid-less rig:
- R6 physics expects a 2-stud leg plus HipHeight. Our six-box body is the R6 topology.
- No default animation set is used, so R6's dated defaults cost nothing.
- A humanoid-less rig would rewrite movement, health, death and bot navigation.

How the avatar is replaced:
- `StarterPlayer.StarterCharacter` is created at server boot by `CharacterRig.InstallStarterCharacter()`, before any `LoadCharacter`. This works because `CharacterAutoLoads` is already false.
- The same call sets `StarterPlayer.LoadCharacterAppearance = false`.
- `setupCharacter` also strips any `Accessory`, `Shirt`, `Pants`, `ShirtGraphic`, `BodyColors`, `CharacterMesh` and face `Decal` that appears in the first 2 s (defence in depth).

**Geometry** (Roblox space, feet at y = 0, character faces −Z, its right is +X; px × 0.1875 = studs):

| Part | Size px (studs) | Centre px (studs) | CanCollide | Notes |
|---|---|---|---|---|
| HumanoidRootPart | 2×2×1 studs (R6 standard) | y = 2 + HipHeight + 1 = 3.25 | false | Transparency 1, the physics root |
| Torso | 8×12×4 (1.5×2.25×0.75) | (0,18,0) → (0,3.375,0) | true | top 4.5 fits 2-block tunnels |
| Head | 8×8×8 (1.5³) | (0,28,0) → (0,5.25,0) | **false** | top exactly 6.0; non-colliding so a 6-stud ceiling never snags it |
| Right Arm / Left Arm | 4×12×4 (0.75×2.25×0.75) | (±6,18,0) → (±1.125,3.375,0) | false | |
| Right Leg / Left Leg | 4×12×4 | (±2,6,0) → (±0.375,1.125,0) | false | |
| Hitbox | 1.8×5.4×1.8 studs (Minecraft 0.6×1.8×0.6 blocks) | centre y 2.7 (HRP offset (0,−0.55,0)) | false | Transparency 1, CanQuery **true**, CanTouch false, Massless, Weld to HRP |

All parts are SmoothPlastic and Massless false except Hitbox. HRP is the PrimaryPart. `Humanoid`: RigType R6, HipHeight `Rig.HipHeight = 0.25`, DisplayDistanceType None, BreakJointsOnDeath false (as today), RequiresNeck true. The model carries tag `VW_Rig` and attribute `RigVersion = 1`.

**Motor6Ds** (identity rotations, so `Transform` is expressed in the character's axes at each pivot). Legs hang from the HRP, not the Torso: torso lean, sneak and swing never drag the legs, and this matches the Blender rig and the ported key tables.

| Motor6D (parent instance) | Part0 → Part1 | Pivot px (studs) | C0 (Part0 space) | C1 (Part1 space) |
|---|---|---|---|---|
| RootJoint (HRP) | HumanoidRootPart → Torso | (0,12,0) → (0,2.25,0) hips | (0, −1.0, 0) | (0, −1.125, 0) |
| Neck (Torso) | Torso → Head | (0,24,0) → (0,4.5,0) | (0, 1.125, 0) | (0, −0.75, 0) |
| Right Shoulder (Torso) | Torso → Right Arm | (6,22,0) → (1.125,4.125,0) | (1.125, 0.75, 0) | (0, 0.75, 0) |
| Left Shoulder (Torso) | Torso → Left Arm | (−6,22,0) → (−1.125,4.125,0) | (−1.125, 0.75, 0) | (0, 0.75, 0) |
| Right Hip (HRP) | HumanoidRootPart → Right Leg | (2,12,0) → (0.375,2.25,0) | (0.375, −1.0, 0) | (0, 1.125, 0) |
| Left Hip (HRP) | HumanoidRootPart → Left Leg | (−2,12,0) → (−0.375,2.25,0) | (−0.375, −1.0, 0) | (0, 1.125, 0) |

- `CharacterRig` computes C0 and C1 from the pivot table and `RootCenterY = 2 + HipHeight + 1`, so tuning HipHeight after measurement keeps every joint correct.
- C39 measures that the standing leg bottoms sit at ground level ±0.15. If not, adjust `Rig.HipHeight` (one row).

**Code that assumed the old body, and the fixes:**
- **Feet:** `BotNav` (line 55) and `TNTRun` (line 109) compute `root.Y − root.Size.Y/2 − HipHeight`. That is wrong for R6, whose HipHeight is an offset above the 2-stud leg. Both call the new `CharacterRig.FeetY(character)`:
  - R6: `root.Y − root.Size.Y/2 − 2 − HipHeight`
  - R15: the old formula
  - Result: 3.25 − 1 − 2 − 0.25 = 0.
- **Melee reach:** CombatService measures root-to-root, and the root moves 3 → 3.25. AttackReach 12 + slack 3 is unchanged.
- **LOS:** `hasClearSwing` raycasts Head and HRP to Head and HRP. The head is now at 5.25 (was about 4.5). Same semantics, still filtered to the arena blocks.
- **Client hover:** Interact raycasts from the camera and resolves `FindFirstAncestorOfClass("Model")`.
  - The narrower torso (1.5 vs about 2) is covered by `Hitbox`, a direct child of the character, so ancestor resolution works.
  - The own character is excluded, so the own Hitbox is excluded too.
- **Block placement occupancy:** `VoxelService.cellOccupiedByCharacter` uses `GetPartBoundsInBox`, which sees CanQuery parts. It must **ignore parts named `Hitbox`**, otherwise placing next to an enemy fails. Body parts still block placement exactly as today.
- **Bow hitscan** (server raycast) may now hit `Hitbox` and resolve the same way: slightly more forgiving, consistent with melee.
- **Held item:** InventoryService already falls back to `Right Arm`. The weld C0 becomes `(0, −arm.Size.Y/2, −size.Z/2 + 0.25)`, unchanged in form. Sizes stay `HELD_SIZES`.
- **Cosmetic anchors:** `attachCape` looks for `UpperTorso` or `Torso`; ClassService looks for `RightHand`. Both change to the R6 names.

**Cosmetics on the new body:**
- **Hats** keep slot id `Head` and their owned ids. world-builder re-authors the 5 `ServerStorage.Cosmetics.Head.<Id>` models for a 1.5-stud head on the **3/16-stud grid**. This is a named exception to the 0.5-stud prop rule so hats match the skin pixels. They keep `AttachPart "Head"` and set `AttachOffset` so the hat brim sits at head top +0.05.
  - Fallback `Cosmetics.HeadOffset = CFrame(0, 0.85, 0)`.
- **Capes:** 6 models re-authored at 10×16×1 px = 1.875×3.0×0.1875 studs, `AttachPart "Torso"`.
  - CosmeticService attaches the cape Handle with a **Motor6D `CapeJoint`** (Part0 Torso, C0 `CFrame(0, 1.125, 0.47)` = top-back of the torso, C1 `CFrame(0, 1.5, 0)` = top of the cape), not a WeldConstraint, so the client can sway it. The Trim is welded to the Handle.
  - Fallback `CapeSize = (1.875, 3, 0.1875)`.
- **Name tag:** `NameTag.StudsOffsetY 2.6 → 2.2` from the head centre (5.25), giving the tag centre at 7.45, above a 1-stud hat.

**Looks: the Locker Head tab changes meaning; the data does not.**
- `Meta.Slots` gains `"Skin", "Hair", "Eyes"`. Hats keep slot id `Head` (display label "Hats"). So no owned item moves and no id is renamed. This is the migration-free reading of "the Head slot changes meaning": the **tab** becomes the look editor.
- New cosmetic rows carry `Free = true`, `InIndex = false`, `Crates = {}`, `Rarity = "Common"`, and `Fallback` colours.
  - Free means they count as owned without a write.
  - They are not in Index pages (All stays 44) and not in crate pools.
  - Later paid or crate looks are rows with `Free = nil` and `Crates`, with no new system.
- Equipped `""` means `Meta.Character.DefaultLook`.

| Slot | Rows (Id: description; first = default) |
|---|---|
| Skin (6) | Skin_Ember: warm tan skin, rust-orange hoodie, brown cargo pants, dark boots. Skin_Moss: deep brown skin, moss-green tunic with belt, grey trousers. Skin_Frost: pale skin, ice-blue padded jacket, charcoal pants. Skin_Clay: medium skin, red overalls over a cream shirt. Skin_Ash: olive skin, ash-grey vest with leather straps, black pants. Skin_Dune: light brown skin, sand shirt, olive shorts, sandals |
| Hair (8) | Hair_ShortBrown, Hair_ShortBlack, Hair_MessyGinger, Hair_LongBlonde, Hair_BuzzDark, Hair_BobBlack, Hair_CurlyBrown, Hair_PonytailAuburn |
| Eyes (6) | Eyes_RoundBrown, Eyes_RoundBlue, Eyes_RoundGreen, Eyes_NarrowGrey, Eyes_WideHazel, Eyes_SleepyAmber |

None of these is a teal-shirt/blue-pants Steve or an Alex. experience-designer checks this on the board.

**Skin texturing.**

Options weighed:
- (a) Texture instances cropping a 64×64 atlas on box Parts. No human step.
- (b) MeshParts with UVs and one `TextureID`. Cheapest to draw, but needs Aiden's Studio 3D import of 7 meshes, and runtime look combinations would need EditableImage.
- (c) EditableMesh at runtime. Its replication and permission rules are uncertain.

**Pick (a), built client-side.** The server never creates skin Textures:
- The server sets character attributes `LookSkin`, `LookHair`, `LookEyes` (validated row ids, never "") and `TeamColor` (Color3 or absent).
- The server sets each body part's `Color` from the row's `Fallback`, so a rig with no textures, or one far away, still reads right.
- The client `CharacterSkin` creates local `Texture` instances only for rigs within `Meta.Character.SkinDistance = 120` studs (hysteresis 10) and removes them beyond.
- Effects: zero replication cost, LOD is trivial, and the server's instance count is unchanged.
- **(b) is next_planned** as a performance upgrade if Test 7 or C-W4 shows the cost.

Atlas details:
- **64×64 px atlas, Minecraft-style layout positions** (head 0,0..32,16; body 16,16..40,32; right arm 40,16; right leg 0,16; left leg 16,48; left arm 32,48).
- The layout coordinates live in `ReplicatedStorage.Shared.SkinLayout` as `{[partName]: {[NormalId]: {x, y, w, h}}}`.
- Each skin is uploaded nearest ×8 = 512².
- Crop math on a Part face: `StudsPerTileU = StudsPerTileV = 64 × 0.1875 = 12`, `OffsetStudsU = −x × 0.1875`, `OffsetStudsV = −y × 0.1875`.
- Faces never seen are skipped: Head Bottom, Torso Top and Bottom, Leg Top. That leaves Head 5 + Torso 4 + Arms 6+6 + Legs 5+5 = 31 skin Textures.
- **Orientation:** the generator bakes any flip or rotation a Roblox face needs into the uploaded atlas, because a Texture cannot mirror. A Studio-only `Skin_Debug` atlas with letters on every face is how experience-designer finds the transforms: render the rig, fix the table, re-export.

Overlays:
- **Hair:** a separate strip upload of only the head region, 32×16 px ×16 = 512×256, as 5 Textures on the Head faces at `ZIndex 2` over the skin. Hair covers top, back, sides and a front fringe; alpha elsewhere.
- **Eyes:** one 8×8-px face image ×16 = 128², 1 Texture on the Head Front at `ZIndex 3`, covering the whole face with alpha outside the eyes. StudsPerTile = face size (1.5).
- **TeamBand:** when `TeamColor` is set, 4 Textures on the Torso sides from a white band mask (512²), with `Texture.Color3 = TeamColor`. This is a tinted chest band like a leather tunic. It keeps Bed Wars readability now that the bot torso is no longer team-painted.
- Per rig: 31 + 5 + 1 (+4) = **37 (41 on a team)** client-local Textures.
  - Hub worst case: 16 players + 2 hub bots + 8 mannequins + 3 NPCs + 3 statues = 32 rigs ≈ 1,300.
  - A full match arena: ≤ 16 rigs ≈ 660.
- **Hit flash:** on a `HitFlinch` cue, CharacterSkin sets every Texture `Color3` and part Color to `Anim.HitTint` #FF4040 for `HitTintSeconds 0.25`, then restores.
- **Statue tint:** a rig with attribute `Statue = true` gets `Color3 = Meta.Character.StatueTint` #E8D7A8 on every Texture (a gilded look).

**Other rigs:**
- **Bots:** `BotService` builds `ServerStorage.VoxelBots.RigTemplate` with `CharacterRig.Build()` instead of the engine R15. `Bot.LoadCharacter` drops `colorBody`. `Bots.WalkAnimationId = ""`, so `playWalk` is a no-op; remove the function.
  - Looks come from `Meta.Character.BotLooks[(bot.Id − 1) % #BotLooks + 1]` and never from a player's items.
  - In a team, `TeamColor` comes from `Identity` and shows as the band. The name stays `[BOT] …`.
- **Mannequins (ClassService):** `CloneRig` then attributes `LookSkin = row.Look.Skin or DefaultLook.Skin` and `TeamColor = row.Look.Torso` (the band shows the class colour), plus `AnimIdle = "Pose_Mannequin"`. `ClassProp` welds to `Right Arm`.
- **`BotService.CloneRig`:** anchors **only HumanoidRootPart**; the other parts are unanchored with CanCollide false and CanQuery false. Motor6D poses then render on static rigs (the joints move the unanchored parts of an assembly whose root is anchored).
- **NPC keepers (LobbyService):** look attributes from the HubNpcSpot attributes, `AnimIdle = "Idle"`.
- **Statues (LeaderboardService):** `CreateHumanoidModelFromUserId` is replaced by `CharacterRig.Build()` with `Statue = true` and `AnimIdle = "Pose_Victory"`.
  - The look is the #1's equipped look when they are in the server.
  - Otherwise it comes from `StatsService.PeekLook(userId)`: a read-only `GetAsync` of `p_<UserId>` under pcall. It runs only when the GetAsync budget ≥ `Leaderboards.MinBudget`, is cached per user per season, and never writes.
  - Otherwise the default look.
  - The UserId attribute and the dust burst are unchanged.

**Death:**
- In `CharacterService.setupCharacter`, `humanoid.Died` first sets the death cue (below).
- If `deathCause[p] ~= "void"`, it sets `HumanoidRootPart.Anchored = true` and zeroes its velocity before calling `onDied`. The body then lies where it fell while the client plays `Death`.
- Void deaths keep falling as today. Respawn and despawn flow is unchanged.

### 6. Animation: code-driven, decided

| | Published Animation assets (Animator) | Code-driven AnimationPlayer (chosen) |
|---|---|---|
| Human steps | Aiden publishes each clip through the Animation Editor (19 now), and again on every revision; the MCP cannot publish, Open Cloud uploads are off-limits | none |
| Replication | the engine replicates track play/stop | server sets 2 attributes per character; locomotion is derived on each client from replicated velocity |
| Performance | C++ blending, cheapest | Luau: about 6 joints × ≤4 layers per rig; estimate ≤20 µs per rig per frame on PC; with LOD ≤24 rigs at full rate, so about 0.5 ms PC and about 2 ms on a low-end phone (measured in W4) |
| Blending and priority | built in | explicit layers and masks below |
| Tool-held poses | needs extra tracks | a Hold layer chosen from `HeldItem.Item` kind |
| Testability | harness sees only track names | harness reads cues; clients read Transforms; data module is checked in C42 |
| Static rigs, viewport preview | needs an Animator in a WorldModel | the same player runs in the Locker ViewportFrame's WorldModel |

**Pick code-driven.**
- It has no recurring human gate, it is iterable from Blender in one run, and it is testable.
- Its performance cost is bounded by LOD.
- The keyframes live in JSON, so emitting KeyframeSequences for Animator later is a converter option, not a redesign (next_planned if W4 fails on phones).

**Runtime.**
- `AnimationPlayer` runs on `RunService.PreSimulation`. It animates every `VW_Rig` model in Workspace (CollectionService tag) and any rig registered by `AttachPreview`.
- There are no AnimationTracks anywhere: the Animate stub disables the default script, and C39 asserts no playing tracks.
- **LOD:**
  - Rigs within `FullRateDistance 50` of the camera and on screen update every frame, at most `MaxFullRateRigs 24`, nearest first.
  - Up to `ReducedRateDistance 120`, or the overflow, update at `ReducedRateHz 20`.
  - Beyond, or off-screen, they are not updated and keep their last pose.
- **Layers** (each holds one clip with crossfade; masks are lists of joint names):
  1. **Base** (locomotion, full body).
     - The local character uses `Humanoid:GetState()` and `MoveDirection`.
     - Remote rigs use the HRP velocity: horizontal speed below `WalkThreshold 0.5` → Idle (or the rig's `AnimIdle`); otherwise Walk, and Run once speed ≥ `RunSpeed 17.5` with hysteresis 1.
     - Playback rate = speed / `WalkRefSpeed 16`, clamped 0.5-1.6.
     - Airborne when |vy| > `AirVy 2` for 0.1 s: Jump once if vy > `JumpVy 6`, then Fall after `FallDelay 0.25`.
     - **Sneak** while bridging: locally while Interact is placing with the right button held. On remote rigs, ≥2 `BlockPlace` cues within `BridgeWindow 1.0` s.
  2. **Hold** (Right Arm; both arms and Head for the bow). The clip comes from `Anim.HoldByKind[Items[HeldItem.Item].Kind]`. Weight `HoldWeightIdle 1` when still, `HoldWeightMoving 0.6` while walking, so the walk swing still shows.
  3. **Action** (masked one-shots and the Mine loop): from cues and local prediction.
  4. **React** (`HitFlinch`).
  5. **Death** (full body, holds its last frame).
  6. **Procedural, last:**
     - `CapeJoint` X rotation = `CapeBaseDeg 6 + min(speed / CapeRefSpeed 16, 1) × CapeSwingDeg 40`, smoothed at `CapeSmoothing 8`/s.
     - Keeper head look-at, Neck yaw ≤45°.
- **Sampling:** binary search on time, `CFrame:Lerp` between baked keys (baked at 30 fps, so the curve shape is kept). Clip CFrames are precomputed at load. Joint result = blend down the stack by layer weight and mask.

**Cues (server → client), all server-set:**
- `AnimCue: number = seq × 64 + clipIndex` on the character Model. `seq` increments per character, `clipIndex` is the position in `Anim.Clips`. One attribute write is atomic, and a change of `seq` always fires even when the same clip repeats.
- `AnimMining: boolean` on the character Model.
- Clients only listen. Client-set attributes do not replicate, so there is nothing to spoof, and the cues grant nothing.

**`AnimationCues` (server)** listens to MatchEvents, which now has a live listener: one pcall per fire. Mapping (`Anim.CueByAction`):

| Event | Condition | Cue (on actor unless noted) |
|---|---|---|
| Action `Attack` | result ∈ ok, invulnerable, los, reach, nodamage (a real swing) | Swing |
| Action `Shoot` | ok or miss | BowRelease (the client chains BowDraw over the bow's Cooldown, then HoldBow) |
| Action `UseItem` | ok | Eat |
| Action `Place` | ok | BlockPlace |
| Action `BreakStart` | ok | `AnimMining = true`; auto-clear after `min(Items.BreakTime(block, held) + MiningSlack 0.5, MiningMaxSeconds 6)` |
| Action `Break`, `Place`, `Attack` | any | `AnimMining = false` |
| Damage | dealt > 0 | HitFlinch on the **victim** |
| Humanoid.Died | always | Death (set by CharacterService, because Died covers the hub and voids) |

- Per character, the same clip is cued at most every `CueMinGap 0.15` s; Death and HitFlinch are exempt.
- Bots go through the same services, so bots animate identically with no bot code.
- State is cleaned up on `Participant.OnRemoving`.

**Local prediction.**
- `Interact` exposes `Interact.LocalAction: (kind: string) -> ()` signals (Swing on LMB attack or dummy hit, BlockPlace on RMB place, Eat, BowRelease) and `Interact.IsBreaking()`.
- AnimationPlayer plays these at once on the local rig, and ignores a server cue of the same clip on the local rig within `LocalCueWindow 0.4` s.
- HitFlinch and Death always come from the server.

**Clip set** (layer, priority, fades, loops and masks live in `Config.Anim.ClipRows`; keys and lengths live in `AnimationData`; C42 checks they agree):

| # | Clip | Length s | Loop | Layer (priority) | Fade | Mask | Source |
|---|---|---|---|---|---|---|---|
| 1 | Idle | 2.67 (80 f) | yes | Base (1) | 0.2 | all | mc_pack Idle keys |
| 2 | Walk | 0.67 (20 f) | yes | Base (1) | 0.15 | all | mc_pack Walk keys |
| 3 | Run | 0.47 (14 f) | yes | Base (1) | 0.15 | all | mc_pack Run keys |
| 4 | Jump | 0.3 | no → Fall | Base (1) | 0.08 | all | new |
| 5 | Fall | 0.6 | yes | Base (1) | 0.12 | all | new |
| 6 | Sneak | 1.33 (40 f) | yes | Base (1) | 0.15 | all | mc_pack Sneak keys |
| 7 | HoldItem | 0.1 | yes | Hold (2) | 0.1 | Right Shoulder | new (arm forward 20°) |
| 8 | HoldSword | 0.1 | yes | Hold (2) | 0.1 | Right Shoulder | new (25° forward, 8° out) |
| 9 | HoldBlock | 0.1 | yes | Hold (2) | 0.1 | Right Shoulder | new (30° forward) |
| 10 | HoldBow | 0.1 | yes | Hold (2) | 0.12 | both Shoulders, Neck | new (drawn pose) |
| 11 | Swing | 0.4 (12 f) | no | Action (3) | 0.04 / 0.08 | Right Shoulder, RootJoint, Neck | mc_pack Attack keys |
| 12 | BowDraw | 0.6 (time-scaled to Cooldown − 0.15) | no, holds last | Action (3) | 0.06 | both Shoulders, Neck | new |
| 13 | BowRelease | 0.15 | no | Action (3) | 0.03 | both Shoulders | new |
| 14 | Eat | 0.8 | no | Action (3) | 0.08 | Right Shoulder, Neck | new (hand to mouth ×2) |
| 15 | BlockPlace | 0.2 | no | Action (3) | 0.04 | Right Shoulder | new (short jab) |
| 16 | BlockMine | 0.3 | yes while mining | Action (3) | 0.06 | Right Shoulder, RootJoint | new (small repeated chop) |
| 17 | HitFlinch | 0.25 | no | React (4) | 0.03 | RootJoint, Neck | new (torso back 8°, head 10°) |
| 18 | Death | 0.5 | no, holds last | Death (5) | 0.05 | all six | new (sideways tip-over about the feet, authored on the Root bone) |
| 19 | Pose_Mannequin | 0.1 | yes | Base (1) | 0 | all | new (hero stance) |
| 20 | Pose_Victory | 0.1 | yes | Base (1) | 0 | all | new (fist raised) |

`Anim.Clips` (cue index order) lists these 20 ids in this order. Index 0 is never used.

### 7. Blender pipeline (Game Master, Blender MCP `execute_blender_code`)
Per the MCP's own instructions, inspect the scene first and never destroy without need.

1. **Rebuild the rig** as `art/blender/vw_mc_rig.blend` v2 with the **mc_pack conventions**, so its key tables port verbatim. Update `art/blender/README.md`; the 1/6-stud R6-topology rig and `vw_r6_rig.blend` become reference-only.
   - Units: 1 BU = 1 block, `PX = 1/16`. Scene 30 fps. Character faces Blender **−Y**, its right arm at Blender **−X**, feet at z = 0.
   - Armature `VW_MC_Rig`, rest pose = Roblox rest, all rolls 0:
     - `Root`: head (0,0,0), tail (0,0,4px).
     - `Torso`: (0,0,12) → (0,0,24), parent Root.
     - `Head`: (0,0,24) → (0,0,32), parent Torso.
     - `RightArm`: (−6,0,22) → (−6,0,12), parent Torso.
     - `LeftArm`: (6,0,22) → (6,0,12), parent Torso.
     - `RightLeg`: (−2,0,12) → (−2,0,0), parent Root.
     - `LeftLeg`: (2,0,12) → (2,0,0), parent Root.
   - Meshes: one box per part, rigid weights, textured with our `Skin_Debug` atlas for previews only.
   - Keep `PreviewCam`, Sun and Ground.
2. **Author the clips** with `tools/anim/author_clips.py` (new; Game Master writes and keeps it in the repo):
   - Port the mc_pack `idle`, `walk`, `run`, `attack` (→ `Swing`) and `sneak` key tables verbatim. These are rotation_euler XYZ in bone-local space, Bézier AUTO_CLAMPED, with Cycles on loops.
   - Author the other 15 clips the same way, one Action each named `VW_<Clip>` with `frame_range` set and `use_fake_user`.
   - Only `Root` and `Torso` may carry location keys (bob, Sneak drop, Death); the exporter drops and warns on the others.
3. **Export** with `tools/anim/export_clips.py`, run in Blender, which writes `T-Interactive/games/voxelwars/art/anim/clips.json` plus `art/anim/previews/<Clip>.png` (a 6-frame contact sheet for the look pass). For each action, at every frame f in 0..N at 30 fps:
   - `F_b = B_b @ pb.matrix_basis @ B_b⁻¹`, where `B_b = bone.matrix_local`: the bone's delta in armature space, about its head.
   - Motor joint for bone b with pivot `p_b` (bone head): `X_b = T(−p_b) · G · F_b · T(p_b)`. G = `F_Root` for the HRP-children (`Torso`, `RightLeg`, `LeftLeg`), and identity for children of Torso. This folds Root motion (Death, Jump squash) into the three HRP joints.
   - Map to Roblox:
     - Vectors: `(x, y, z)_B → (−x, z, y)_R`, positions × 3 studs per block. M = [[−1,0,0],[0,0,1],[0,1,0]], det +1.
     - Quaternions: `(w, x, y, z)_B → (w, −x, z, y)_R`.
   - Names: `Torso→RootJoint`, `Head→Neck`, `RightArm→Right Shoulder`, `LeftArm→Left Shoulder`, `RightLeg→Right Hip`, `LeftLeg→Left Hip`.
   - Key reduction: drop a key when linear interpolation of its neighbours stays within 0.25° and 0.005 stud. Always keep the first and last keys.
   - Loops: assert that the first and last keys differ by ≤ 0.5°.
   - Format:
     ```
     {"format":"vw-anim-1","fps":30,"source":"vw_mc_rig.blend","exported":"<iso>",
      "clips":{"Walk":{"length":0.6667,"loop":true,
        "tracks":{"Right Shoulder":{"t":[0,0.083,...],"q":[[w,x,y,z],...]},
                  "RootJoint":{"t":[...],"q":[...],"p":[[x,y,z],...]}},
        "events":[]}}}
     ```
     Quaternions to 4 decimals and positions to 4 decimals. Expected size is under 60 KB.
4. **Convert** with `node T-Interactive/games/voxelwars/tools/anim/clips_to_luau.mjs art/anim/clips.json > art/anim/AnimationData.luau`. The output is a pure data `return {...}` with a `--!strict` header, `Version = "<sha256 of clips.json, first 12>"`, and no functions. luau-scripter installs it verbatim at `ReplicatedStorage.Shared.AnimationData`. Re-exports repeat steps 3-4 only.
5. **Sanity check:** after installing the data, the Game Master renders `Walk` and `Swing` in Studio through computer-player frames (W3) and compares them with the Blender previews (same direction of swing, no mirrored arm).

### 8. Asset list (experience-designer generates; Game Master uploads with `upload_image`, records in `art/uploaded.json`, adds to `content/assets.json` verified, and preload-checks)

| Asset | Count | Pixel size | Raw upper bound (×1.33 mips) | Tool |
|---|---|---|---|---|
| Block colour v2 (studs layer) | 22 | 512² | 29 MiB (replaces today's) | make_textures.py v2 |
| Block normal | 21 | 512² | 29 MiB | make_textures.py v2 |
| Block roughness | 21 | 256² | 7 MiB | make_textures.py v2 |
| Skins | 6 | 64² art ×8 = 512² | 8 MiB | tools/skins/make_skins.py (new) |
| Hair strips | 8 | 32×16 art ×16 = 512×256 | 5.3 MiB | make_skins.py |
| Eyes | 6 | 8² art ×16 = 128² | 0.4 MiB | make_skins.py |
| TeamBand mask | 1 | 512² | 1.3 MiB | make_skins.py |
| Icon atlas v3 | 1 | 1024 wide (as v2) | replaces v2 | icon renderer (existing) |
| Skin_Debug | 1 | 512² | Studio only, not in Config rows | make_skins.py |
| **Total uploads** | **87** | | about 80 MiB raw new; the GPU-compressed figure is measured in Test 7 | |

- Character image ids never appear in Luau (content-lint C3 stays quiet). experience-designer's chunk `art/skins/apply-character-assets.luau` builds `ReplicatedStorage.Assets.Character.{Skins, Hair, Eyes, Band}.<RowId>` as `Decal` carriers whose `.Texture` holds the id. CharacterSkin reads `.Texture`.
- If a carrier is missing, that layer is skipped and the Fallback colours show (graceful absence, so the tracks can land in any order).
- Hat and cape models are world-builder parts, not textures.

### 9. Locker UI (experience-designer builds; luau-scripter wires by Name)
- `HubPanels.LockerPanel.Body.HeadSections` is a new Frame, visible only on the Head tab. It holds `SkinChip`, `HairChip`, `EyesChip` and `HatChip` (TextButtons, Scale-sized, `UISizeConstraint` minimum 52 px, labels "Skin", "Hair", "Eyes", "Hats").
- MetaUI keeps `lockerSlot`, and on the Head tab a `lockerSection` ∈ {Skin, Hair, Eyes, Head}.
- Tabs come from `Meta.LockerTabs`:
  - `{ {Tab="Head", Sections={"Skin","Hair","Eyes","Head"}}, {Tab="NameColor"}, {Tab="Title"}, {Tab="Frame"}, {Tab="KillMessage"}, {Tab="DropTrail"}, {Tab="Cape"} }`
  - This replaces iterating `Meta.Slots`, so the three new slots do not grow three tabs.
- Free rows on a card show `owned = true`, the Rarity label reads "Free", and the State reads "Equipped" or "Tap to wear".
  - Tapping the equipped look does nothing. "" means default, so there is nothing to take off.
  - Hats keep their tap-to-remove behaviour.
- Hints: Skin "Your body and clothes", Hair "Your hair", Eyes "Your eyes", Hats "Sits on your head".
- `SeenByOthers` ViewportFrame gains a `WorldModel` child. The cloned character goes into it, and `AnimationPlayer.AttachPreview(clone)` plays `Idle`. The clone already carries the client-local skin Textures; if it lacks them, `CharacterSkin.Apply(clone)` adds them.
- No TextBox, no free text.

## Script Modifications
New scripts (62 → 69): `Shared.CharacterRig`, `Shared.SkinLayout`, `Shared.AnimationData`, `Services.AnimationCues`, `Controllers.AnimationPlayer`, `Controllers.CharacterSkin`, and `StarterPlayer.StarterCharacterScripts.Animate`.

**CharacterRig (ModuleScript): ReplicatedStorage.Shared.CharacterRig. NEW.**
- `Build(): Model` builds the rig from `Config.Character.Rig`: parts, Motor6Ds, Hitbox and its Weld, Humanoid, tag `VW_Rig`, `RigVersion`.
- `InstallStarterCharacter()` runs on the server only: it clones the rig into `StarterPlayer` as `StarterCharacter` and sets `LoadCharacterAppearance = false`. It is idempotent.
- `JointFrames(): {[name]: {C0, C1}}`, `FeetY(character): number?`, `IsRig(model)`.
- Depends on Config. No services.

**SkinLayout (ModuleScript): ReplicatedStorage.Shared.SkinLayout. NEW.** Holds the atlas regions per part and face, the hair-strip regions, the hidden-face list and the `Crop(region, faceSizeStuds)` math. It is pure data and math.

**AnimationData (ModuleScript): ReplicatedStorage.Shared.AnimationData. NEW, generated.** Installed verbatim. Until the first export lands, the scripter installs a stub `return { Version = "stub", Clips = {} }`, and AnimationPlayer falls back to a built-in procedural Walk/Idle (sine swings ±30°).

**AnimationCues (ModuleScript): ServerScriptService.Server.Services.AnimationCues. NEW.**
- `Init()` connects MatchEvents `Action` and `Damage`.
- `Cue(p, clipId)` (also used by CharacterService for Death) and `SetMining(p, on)`.
- It enforces CueMinGap, cleans up on OnRemoving, and runs `pcall`-safe.

**AnimationPlayer (ModuleScript): StarterPlayerScripts.Controllers.AnimationPlayer. NEW.** It holds the layers, LOD, sampling, cue decoding, local prediction, Hold selection, cape sway and look-at. API: `Init(interact)`, `AttachPreview(model)`, `LookAt(model, targetPos?)`, `DebugState(): {[modelName]: {base, hold, action}}` (read by W-steps).

**CharacterSkin (ModuleScript): StarterPlayerScripts.Controllers.CharacterSkin. NEW.** It builds, LODs and rebuilds client-local Textures from `Look*` and `TeamColor`, and handles hit tint and statue tint. API: `Init()`, `Apply(model)`, `Count(model): number`.

**Animate (LocalScript): StarterPlayer.StarterCharacterScripts.Animate. NEW.** A one-line `--!strict` comment stub, so the engine does not insert its default R6 Animate.

**Config (ModuleScript): Shared.Config.**
- CURRENTLY: `Character` has JumpHeight, WalkSpeed, SpawnLift and VoidCheckInterval. `Bots.WalkAnimationId` is the R15 walk.
- CHANGE: add `Character.Rig` and `Anim` (Config rows below). Set `Bots.WalkAnimationId = ""`. `Bots.BodyColors` stays only as the fallback when a look row is missing.
- EDGE CASES: `content/assets.json` keeps 507777826 listed; it is now unused.

**MetaConfig (ModuleScript): Shared.MetaConfig.**
- CHANGE:
  - `SLOTS` appends Skin, Hair and Eyes.
  - New `LockerTabs`, `SlotLabels`, and 20 look rows (`Free = true`, `InIndex = false`, `Crates = {}`, `Fallback`).
  - `Character` = {DefaultLook, BotLooks, NpcLooks, StatueTint, SkinDistance, SkinHysteresis}.
  - Cosmetics HeadOffset, CapeOffset, CapeSize, CapeJointC0 and CapeJointC1 per section 5. NameTag.StudsOffsetY 2.2.
  - LightPresets `PostFx`.
  - `UI.IconResample`, `UI.PixelTextSizes`.
  - Classes rows gain `Look.Skin`.
- EDGE CASES: IndexService and MetaUI filter `InIndex ~= false`, so Index totals are unchanged. CrateService pools skip rows with empty `Crates`; the scripter verifies this with grep.

**StatsService (ModuleScript, the schema owner).**
- CURRENTLY: `SCHEMA_VERSION 2`. `normalize` resets an equipped id unless `cosmetics[id]` is owned.
- CHANGE:
  1. `SCHEMA_VERSION = 3`, and `MIGRATIONS[2]` adds `Equipped.Skin/Hair/Eyes = ""` when absent and stamps 3. It is idempotent and keeps every other key.
  2. `normalize` accepts an equipped id whose row has `Free == true`.
  3. New `PeekLook(userId): {Skin, Hair, Eyes}?`: memory for present players, else a read-only pcall `GetAsync` under budget, cached. It never writes and never migrates.
- READS: `Meta.Cosmetics.Rows`, `Meta.Character`.
- EDGE CASES:
  - A v2 server reading a v3 record (rolling update): its normalize keeps unknown keys, leaves `Equipped.Skin` alone and re-stamps 2. The next v3 load re-runs `[2]`, which is harmless.
  - The session lock already prevents concurrent writers.
  - Hats keep slot `Head`, so no owned item moves.
- Schema-guard: there is no snapshot yet, so S2/S3 cannot fire today. The bump plus a keyed `[2]` keeps both green once Aiden's published build is snapshotted.

**CharacterService.**
- CHANGE:
  - `Init` calls `CharacterRig.InstallStarterCharacter()` first.
  - `setupCharacter` strips avatar instances during the first 2 s and sets `HipHeight` from Config (the template carries it too).
  - On Died: `AnimationCues.Cue(p, "Death")`; anchor HRP when the cause is not void; then `onDied`.
- EDGE CASES: `Despawn` and spawn tokens are unchanged. The bot path (`setupCharacter` via `FindFirstChildOfClass`) is unchanged.

**BotService / Bot.**
- BotService: `buildTemplate` uses `CharacterRig.Build()`. `CloneRig` anchors only the HRP. Hub-bot logic is unchanged.
- Bot: remove `colorBody` and `playWalk`. `LoadCharacter` sets `LookSkin/Hair/Eyes` from `BotLooks` and the part Fallback colours.
- INTERACTION: `BotHarness` line 1266 still finds `RigTemplate` by name.

**CosmeticService.**
- CHANGE:
  - `Dress` and `DressBotLook` call the new `applyLook(p, character, teamColor)`: Look attributes (player: equipped or default; bot: BotLooks), `TeamColor` attribute (cleared when nil), and Fallback part colours.
  - `attachCape` uses the `Torso` name and a Motor6D `CapeJoint`.
  - `equip` accepts `r.Free`.
  - Hints and offsets come from Config.
- EDGE CASES:
  - `Locker_Equip` for Skin, Hair or Eyes re-dresses in the hub as today; in a match the change applies on the next Dress.
  - Equipping `false` on Skin sets "", which means default.

**InventoryService:** the held weld uses `Right Arm` first, then `RightHand`. No other change.

**ClassService:** `colorRig` becomes look attributes and `TeamColor`, the prop welds to `Right Arm`, and `AnimIdle = "Pose_Mannequin"`.

**LobbyService:**
- NPC rigs get look attributes from the HubNpcSpot attributes and `AnimIdle = "Idle"`.
- `applyLighting` creates or updates `VW_Bloom`, `VW_Grade`, `VW_SunRays`, `VW_Sky` and `Terrain.VW_Clouds`, and sets the new Lighting rows. Missing rows are skipped.

**LeaderboardService:** statues are built with `CharacterRig.Build()`, a `Statue = true` attribute, `PeekLook`, and `AnimIdle = "Pose_Victory"`. `CreateHumanoidModelFromUserId` is removed.

**BotNav, TNTRun:** feet come from `CharacterRig.FeetY`.

**VoxelService:** `cellOccupiedByCharacter` ignores parts named `Hitbox` (filter the result list). No other change.

**MatchEvents:** header comment only ("AnimationCues listens live"). No behaviour change.

**Interact:**
- Fires `LocalAction` (Swing, BlockPlace, Eat, BowRelease) and exposes `IsBreaking()` and `IsBridging()`.
- The old held-item weld-C0 "little swing" is removed, because AnimationPlayer's Swing replaces it.
- The hover and attack paths are unchanged.

**ClientMain:** init CharacterSkin, then AnimationPlayer (pass Interact), after Interact.

**MetaUI:** Locker via `Meta.LockerTabs` with sections, Free cards, the WorldModel preview, `ResampleMode` in `setIcon`, keeper look-at on StationPrompt shown and hidden.

**UI:** `SnapPixelText(label)`.

**Main:** boot adds `AnimationCues.Init()` after CombatService and VoxelService. CharacterService already initialises before Bot.

**MetaHarness:** checks C39-C43 and their `checkIds`. Its existing C-checks that read `Cosmetic_Cape` keep working, because the name is unchanged.

**Unchanged:** Net (no remotes added), ReceiptService, PolicyGate, the Modes (except TNTRun's feet), QueueService, ShopService and RewardService.

## Data Flow
No new remotes. Changed row:

| Remote | Kind | Direction | Client payload | Server validation | Effect |
|---|---|---|---|---|---|
| Locker_Equip | RemoteEvent | C→S | slot: string; cosmeticId: string or false | META GUARD; slot ∈ `Meta.Slots` (now 10); string ≤ 32; row exists; `row.Slot == slot`; **owned or `row.Free == true`** | Set `Equipped.<slot>`; `Cos_<slot>`; hub `Dress` (now also sets the Look attributes) |

Server → client (replicated attributes; none is read back by the server for a decision):

| Attribute | On | Type | Set by | When |
|---|---|---|---|---|
| LookSkin / LookHair / LookEyes | character Model | string (row id) | CosmeticService.applyLook, Bot, ClassService, LobbyService, LeaderboardService | every Dress / rig spawn |
| TeamColor | character Model | Color3 or nil | CosmeticService.applyLook | team spawn; cleared in hub |
| AnimCue | character Model | number `seq × 64 + clipIndex` | AnimationCues, CharacterService (Death) | per action, gap ≥ 0.15 s |
| AnimMining | character Model | boolean | AnimationCues | BreakStart → timeout or next action |
| AnimIdle | static rig Model | string clip id | ClassService, LobbyService, LeaderboardService | build |
| Statue | statue Model | boolean | LeaderboardService | build |
| Cos_Skin / Cos_Hair / Cos_Eyes | Player | string | CosmeticService.mirror (existing loop) | load and equip |

Bandwidth estimate: a worst-case match of 16 players + 16 bots with about 3 cues/s each is about 100 attribute updates/s server-wide, about 2-3 KB/s per client. That is below the movement replication that already exists.

## Config (new rows only)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Character.Rig.PxStuds | number | 0.1875 | CharacterRig, SkinLayout | 1 skin px = 1 block-texture px (3/16 stud) |
| Character.Rig.Sizes | {[part]: Vector3 px} | Head (8,8,8), Torso (8,12,4), Arm (4,12,4), Leg (4,12,4) | CharacterRig | Minecraft proportions, 6 studs tall |
| Character.Rig.RootSize | Vector3 studs | (2,2,1) | CharacterRig | R6 standard physics root |
| Character.Rig.HipHeight | number | 0.25 | CharacterRig, FeetY | 2.25-stud legs on R6's 2-stud model; measured in C39 |
| Character.Rig.Pivots | {[motor]: {Part0, Part1, Pivot: Vector3 px, Center: Vector3 px}} | the joint table in section 5 | CharacterRig | single source for C0/C1 |
| Character.Rig.HeadCanCollide | boolean | false | CharacterRig | a 6-stud body in 2-block tunnels |
| Character.Rig.Hitbox | {Size: Vector3, Offset: Vector3} | (1.8,5.4,1.8), (0,−0.55,0) | CharacterRig, VoxelService filter | Minecraft 0.6×1.8×0.6 blocks |
| Character.Rig.Tag / Version | string / number | "VW_Rig" / 1 | all rig users, C39 | |
| Character.Rig.StripSeconds | number | 2 | CharacterService | avatar-instance strip window |
| Anim.Enabled | boolean | true | AnimationPlayer | master switch |
| Anim.Clips | {string} | the 20 ids in table order | AnimationCues, AnimationPlayer, C42 | cue index |
| Anim.ClipRows | {[id]: {Layer, Priority, FadeIn, FadeOut, Loop, Mask, Next?}} | the clip table | AnimationPlayer, C42 | tunable without re-export |
| Anim.HoldByKind | {[kind]: clip} | Sword→HoldSword, Knife→HoldSword, Tool→HoldItem, Food→HoldItem, Block→HoldBlock, Gun→HoldBow | AnimationPlayer | tool-held poses |
| Anim.CueByAction | table | per the cue table | AnimationCues | |
| Anim.SwingResults | {string} | ok, invulnerable, los, reach, nodamage | AnimationCues | show real swings, not rate or state rejects |
| Anim.CueMinGap / CueEncodeBase | number | 0.15 / 64 | AnimationCues, AnimationPlayer | |
| Anim.MiningSlack / MiningMaxSeconds | number | 0.5 / 6 | AnimationCues | |
| Anim.LocalCueWindow | number | 0.4 | AnimationPlayer | prediction dedupe |
| Anim.FullRateDistance / ReducedRateDistance / ReducedRateHz / MaxFullRateRigs | number | 50 / 120 / 20 / 24 | AnimationPlayer | phone LOD |
| Anim.WalkThreshold / WalkRefSpeed / RunSpeed / RunHysteresis / RateMin / RateMax | number | 0.5 / 16 / 17.5 / 1 / 0.5 / 1.6 | AnimationPlayer | |
| Anim.AirVy / JumpVy / FallDelay | number | 2 / 6 / 0.25 | AnimationPlayer | remote rigs |
| Anim.BridgeWindow | number | 1.0 | AnimationPlayer | Sneak on remote bridgers |
| Anim.HoldWeightIdle / HoldWeightMoving | number | 1 / 0.6 | AnimationPlayer | |
| Anim.CapeBaseDeg / CapeSwingDeg / CapeRefSpeed / CapeSmoothing | number | 6 / 40 / 16 / 8 | AnimationPlayer | |
| Anim.LookAtMaxDeg | number | 45 | AnimationPlayer | keepers |
| Anim.HitTint / HitTintSeconds | Color3 / number | #FF4040 / 0.25 | CharacterSkin | damage flash |
| Meta.Slots | {string} | + Skin, Hair, Eyes | everywhere slots are iterated | |
| Meta.LockerTabs / SlotLabels | rows | section 9 | MetaUI | Head tab = look editor |
| Meta.Character.DefaultLook | table | {Skin="Skin_Ember", Hair="Hair_ShortBrown", Eyes="Eyes_RoundBrown"} | CosmeticService, MetaUI | "" = default |
| Meta.Character.BotLooks | rows (8) | distinct Skin/Hair/Eyes combos from the rows | Bot | config looks only |
| Meta.Character.NpcLooks | rows (3) | Shop: Skin_Clay/Hair_CurlyBrown/Eyes_WideHazel; Upgrades: Skin_Ash/Hair_BuzzDark/Eyes_NarrowGrey; Locker: Skin_Frost/Hair_LongBlonde/Eyes_RoundBlue | world-builder spots, LobbyService | |
| Meta.Character.StatueTint | Color3 | #E8D7A8 | CharacterSkin | gilded statue |
| Meta.Character.SkinDistance / SkinHysteresis | number | 120 / 10 | CharacterSkin | Texture LOD |
| Meta.Cosmetics.HeadOffset / CapeOffset / CapeSize / CapeJointC0 / CapeJointC1 | CFrame / Vector3 | (0,0.85,0) / (0,−0.375,0.47) / (1.875,3,0.1875) / (0,1.125,0.47) / (0,1.5,0) | CosmeticService | new body |
| Meta.NameTag.StudsOffsetY | number | 2.2 | CosmeticService | above a 1-stud hat |
| Meta.Hub.LightPresets.<P>.PostFx | table | section 2 values | LobbyService | lighting stack |
| Meta.Fidelity.TextureBudgetMb | number | 160 | C-W4, Test 7 | measured GraphicsTexture ceiling in hub and Bed Wars; above it, take the next F-step |
| Meta.UI.IconResample / PixelTextSizes | string / {number} | "Pixelated" / {8,16,24,32,40,48} | MetaUI, UI | crisp UI |
| Meta.Classes.Rows.<id>.Look.Skin | string | Brawler Skin_Ember, Builder Skin_Clay, Miner Skin_Ash, Scout Skin_Dune, Knight Skin_Frost, Forager Skin_Moss, Medic Skin_Frost, Tank Skin_Ash | ClassService | mannequins |

Content table: the look rows `{Id, Slot, Name, Rarity="Common", Free=true, InIndex=false, Crates={}, Fallback={Head, Torso, Arms, Legs: Color3} (Skin) | {Color} (Hair, Eyes)}`.

## Existing System Interactions
- **Combat:** reach, rate, invulnerability and knockback are unchanged. LOS heights change slightly. Hover resolution gains the Hitbox. C41 regression-tests reach and LOS.
- **Voxel placement:** the occupancy filter ignores Hitbox. The body still blocks a cell, so placing inside your own body is still rejected (C41).
- **Bots:** BotNav feet, the R6 template and looks change. The brains read blocks and positions, not parts, so they are unchanged. The bot harness checks C01-C19 must stay green (bot walk and void kill are the risks).
- **Modes:** TNT Run's feet probe. Spleef, Bed Wars, Sky Wars and Duels are unchanged.
- **Murder Mystery:** gold pickups use `part.Touched` against the character. Body parts keep CanTouch true and Hitbox is CanTouch false, so pickups behave as today.
- **Locker/Index/Crates:** Free rows are invisible to the Index and the crates. The Head (hats) slot keeps every owned id.
- **Statues:** the UserId attribute and plate are kept. C32 and C33-family checks read `Statue` and `UserId`; the scripter re-runs them.
- **Name tags, kill lines, titles:** unchanged apart from the offset.
- **Receipts, PolicyGate, pricing:** untouched.
- **Studio harness determinism:** AnimationPlayer and CharacterSkin are client-only. Server checks read attributes, not visuals.

## Build Order
The tracks run in parallel with exclusive ownership. Graceful absence means no track blocks another.

| Step | Owner | Owns / does | Depends on |
|---|---|---|---|
| G1 | Game Master | Rebuild `art/blender/vw_mc_rig.blend` v2 (section 7), update README, write `tools/anim/author_clips.py`, author the 20 clips, write `export_clips.py` and `clips_to_luau.mjs`, export `clips.json`, previews and `AnimationData.luau` | none |
| E1 | experience-designer | `make_textures.py` v2 (stud colour, normal, rough), 2/3/4 stud comparison on the board, `NORMAL_FLIP_G` test tile | none |
| E2 | experience-designer | `tools/skins/make_skins.py`: 6 skins, 8 hair, 6 eyes, band, Skin_Debug (original art, IP check), `SkinLayout` face transforms found with Skin_Debug renders, atlas v3 look icons | none |
| G2 | Game Master | Upload 87 PNGs (E1, E2), `art/uploaded.json` v2, `content/assets.json` verified, PreloadAsync each | E1, E2 |
| E3 | experience-designer | `apply-materials.luau` v2 (MaterialService) and `apply-character-assets.luau` (ReplicatedStorage.Assets.Character) via execute_luau Edit | G2 |
| E4 | experience-designer | LockerPanel `HeadSections`, the `SeenByOthers.WorldModel`, Pixelated on static ImageLabels, `UIAnimations` untouched | none |
| W1 | world-builder | Props detail pass to the zone caps; CastShadow and PointLight.Shadows discipline; 3-grid wall fixes; HubNpcSpot look attributes; 5 hats and 6 capes re-authored on the 3/16 grid (`AttachPart` Head/Torso, `AttachOffset`) | none (props); hats need only the rig numbers in this document |
| S1 | luau-scripter | Config and MetaConfig rows, CharacterRig, SkinLayout, the AnimationData stub, the Animate stub | none |
| S2 | luau-scripter | StatsService v3 (+ PeekLook), CosmeticService, CharacterService, BotService/Bot, InventoryService, ClassService, LobbyService (NPCs, lighting fx), LeaderboardService, BotNav, TNTRun, VoxelService filter. **Regression gate:** bot checks C01-C19 19/0 and hub checks C20-C38 pass | S1 |
| S3 | luau-scripter | AnimationCues, Main; AnimationPlayer, CharacterSkin, Interact signals, ClientMain, MetaUI Locker and setIcon, UI.SnapPixelText | S1 |
| S4 | luau-scripter | Install the real `AnimationData` from G1 verbatim; MetaHarness C39-C43 | G1, S3 |
| G3 | Game Master | mirror → mirror-gate (schema-guard sees v3 with `[2]`) → luau-reviewer (hand-audit: no client grant, attributes server-set only, PeekLook read-only, Hitbox filter) → ui-designer → roblox-playtester (Test 7 adds texture MB and rig Texture counts) → computer-player walkthrough → experience-designer `look` pass 2 (studs, normals, lighting, props, skins, animation feel from frames) | all |
| G4 | Aiden (gates) | Technology Future; save; publish when he approves | G3 |

Instance ownership: MaterialService and `ReplicatedStorage.Assets.Character` belong to experience-designer; `Workspace.Map.*` and `ServerStorage.Cosmetics.*` to world-builder; Lighting and its effects are created by LobbyService code (scripter); scripts and `ReplicatedStorage.Shared.*` to luau-scripter. Nobody edits another owner's instances.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Static hub (world-builder) | 2,172 | from 875 to 877; zone caps in section 3 |
| Players (runtime) | 16 × 13 = 208 | rig 8 (HRP, 6 body, Hitbox) + HeldItem 1 + hat ≤ 2 + cape 2; previously not budgeted (own avatars) |
| Bots incl. hub bots (runtime) | 16 × 13 = 208 | was 272 (R15 × 17) |
| Mannequins | 8 × 9 = 72 | rig + ClassProp; was 136 |
| Hub NPC keepers | 3 × 8 = 24 | was 48 |
| Statues | 3 × 8 = 24 | was 75 |
| Reserve to hard limit | 2,230 | arena voxels are per match, measured in Test 7 as before |

Total 2,770 of 5,000 (the old plan was 3,255 including runtime). Skin Textures are client-local and not BaseParts.

## PLAY-TEST WALKTHROUGH
**Goal:** prove in one Studio session:
- the blocky rig replaced every avatar and rig with the Config geometry;
- the new look slots persist through a v3 migration;
- combat, placement and feet still work on the new body;
- action cues fire for players and bots;
- the materials and lighting stack is installed;
- the client renders skins and animations within budget.

**Proof:**
- `ServerStorage.VoxelTest` attribute `ChecksPassed` expected **43** (`ChecksFailed` 0) within 5 s of step 9. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. It is written by BotHarness `recount` over C01-C38 plus the new C39-C43 from MetaHarness, which is in the Service tree.
- Client observations W1-W5 are reported alongside; they are not part of the count.

**Controls:**
- LMB: attack, break, shoot. RMB: place, eat. Keys 1-9: hotbar. E: station prompts.
- Buttons: `PlayerGui.HubHud.LeftGrid.LockerButton`, `HubPanels.LockerPanel.Body.Tabs.HeadTab`, `LockerPanel.Body.HeadSections.{SkinChip,HairChip,EyesChip,HatChip}`, `LockerPanel.Body.ItemGrid.ItemCard_<Id>`.

**Hazards per zone:**
- `Workspace.Map.HubIsland`: the edge void respawns you on the pad, so dying here is expected if you step off.
- Arenas: the void and bots ("dying here is expected" in the C41 and C42 matches).
- Everything else: none.

**Steps** (H = the MetaHarness helper used by the hub walkthrough):
1. Start play. Spawn at `Workspace.Map.SpawnPad.SpawnLocation`. Expect `Players.<you>.Character` with children `Torso`, `Head`, `Right Arm`, `Left Arm`, `Right Leg`, `Left Leg`, `HumanoidRootPart`, `Hitbox`; `Humanoid.RigType == R6`; no `Accessory`; the `LookSkin` attribute = "Skin_Ember".
2. `H("check", {id="C39"})`. **C39 Rig:**
   - (a) `StarterPlayer.StarterCharacter` exists and `LoadCharacterAppearance == false`.
   - (b) The player character and a hub bot (`H("hubBots", {n=1})`) each have exactly the 8 named parts, sizes within 0.01 of Config, the 6 Motor6Ds with matching Part0/Part1 and C0/C1 within 0.001 of `CharacterRig.JointFrames()`, HipHeight == Config, tag `VW_Rig`, and Head.CanCollide false.
   - (c) After standing 1.5 s, the lowest leg bottom is within 0.15 of the SpawnPad top (201.5) and `CharacterRig.FeetY` is within 0.15 of it.
   - (d) No `Animator` in any rig has a playing track (server).
   - (e) `ServerStorage.VoxelBots.RigTemplate` has `RigVersion == 1`.
   - (f) The `Statue` under each `LeaderboardStatueSlot` parent is a `VW_Rig` with `Statue == true`, and every mannequin and NPC in `Workspace.HubActors` is a `VW_Rig` with an anchored HRP.
3. `H("check", {id="C40"})`. **C40 Looks and schema:**
   - (a) `_TestMigrate` of a v2 record `{SchemaVersion=2, Owned={Cosmetics={Head_Crown=true}}, Equipped={Class="Brawler", Head="Head_Crown"}}` returns SchemaVersion 3, `Equipped.Head == "Head_Crown"`, `Equipped.Skin == ""`, and owned Head_Crown kept.
   - (b) The Locker_Equip handler with `("Skin","Skin_Frost")`, `("Hair","Hair_BobBlack")`, `("Eyes","Eyes_RoundGreen")` sets `Cos_Skin/Hair/Eyes` and the character's `LookSkin/Hair/Eyes`.
   - (c) `("Hair","Head_Crown")` (wrong slot) and an unowned non-Free row are rejected with no change.
   - (d) With `_TestGrant Head_Beanie` then equip: `Cosmetic_Head` exists with its Handle centre 0.5-1.5 studs above the Head centre plus 0.75; `Cape_Red` gives `Cosmetic_Cape` with a Motor6D `CapeJoint` whose Part0 is Torso.
   - (e) `Head.NameTag.StudsOffset.Y == 2.2`.
   - (f) Index `All` total is still 44, and no Free row appears in either crate pool.
4. Open `HubHud.LeftGrid.LockerButton` → `HeadTab` → `SkinChip` → click `ItemCard_Skin_Dune`. Expect the server attribute `LookSkin == "Skin_Dune"` within 2 s.
5. **W1 (Client execute_luau):**
   - `CharacterSkin.Count(<your character>)` == 37.
   - `LockerPanel.Body.SeenByOthers` holds a `WorldModel` with a rig whose `Right Hip.Transform` changes between two reads 0.5 s apart (Idle breathing).
   - Every visible ImageLabel under `HubHud` with the atlas image has `ResampleMode == Pixelated`.
6. `H("start", {mode="BedWars", bots=1, brains="fight"})`, wait 8 s, then `H("check", {id="C41"})`. **C41 Combat geometry:**
   - (a) A harness `CombatService.Attack(@player, @1)` with the bot placed 10 studs away returns ok or invulnerable, and at 16 studs returns reach.
   - (b) With a 2-block Wool wall between them, it returns los.
   - (c) `VoxelService` place into a cell that overlaps only the bot's `Hitbox` (cell centre 1.2 studs from its HRP on X, outside the body boxes) succeeds; a cell overlapping the bot's Torso returns occupied.
   - (d) `CharacterRig.FeetY(@1)` is within 0.3 of the island top under it.
   - (e) Each team member's character has a `TeamColor` attribute equal to its team colour.
7. `H("check", {id="C42"})` while the fight brain runs. **C42 Cues:** within 10 s:
   - (a) The bot's `AnimCue` decodes to `Swing` at least once after a bot Attack, and the attacked participant's to `HitFlinch` after Damage.
   - (b) A harness `Block_Action` Place by @1 gives `BlockPlace`; BreakStart sets `AnimMining = true`, and it is false within `BreakTime + 0.5` after Break.
   - (c) Two `Cue(p, "Swing")` calls 0.05 s apart change `AnimCue` once.
   - (d) `AnimationData.Version ~= "stub"`; every `Anim.Clips` id has a clip; every track key ∈ {RootJoint, Neck, Right Shoulder, Left Shoulder, Right Hip, Left Hip}; lengths > 0; quaternions unit within 1e-3; loop flags match `Anim.ClipRows`.
   - (e) Killing @1 by damage gives `Death` and an anchored HRP; a void kill does not anchor.
8. **W2-W4 (Client, during the match):**
   - W2: `AnimationPlayer.DebugState()` shows your rig `base = "Walk"` while `character_navigation` moves you, and `"Idle"` 1 s after stopping.
   - W3: one `screen_capture` of the bot mid-Swing and one of a placed Wool block up close (studs and normal shading visible; the experience-designer look pass judges both).
   - W4: `Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)` ≤ `Meta.Fidelity.TextureBudgetMb` (160), and `RunService` average `PreSimulation` handler time for AnimationPlayer ≤ 2 ms over 5 s (from its own `DebugState().ms`). Report both numbers.
   Then `H("stop", {})`.
9. `H("check", {id="C43"})` back in the hub. **C43 Materials and lighting:**
   - (a) Every `VW_*` variant has non-empty `ColorMap`, `NormalMap` and `RoughnessMap`, with `StudsPerTile 3` and `Regular`.
   - (b) `ReplicatedStorage.Assets.Character.Skins` has 6 Decal carriers with a non-empty Texture, Hair 8, Eyes 6, Band 1.
   - (c) `Lighting` has `VW_Bloom`, `VW_Grade`, `VW_SunRays` and `VW_Sky`, `Workspace.Terrain.VW_Clouds` exists, `GlobalShadows == true`, and the values equal the active preset.
   - (d) The Plaza LampPost lights have `Shadows == true` and every other `Workspace.Map` PointLight has false.
   Then `H("recount", {})`, and `ChecksPassed` reads 43 within 5 s.
10. **W5:** stop play (`start_stop_play`, `is_start: false`). `get_studio_state` shows Edit.

**Abort if:**
- Step 1 shows an R15 or avatar character. CharacterRig did not install: a build failure, not a player failure.
- The server log shows `[Bots] rig template failed`.
- Any C01-C38 check that passed before this build now fails (regression).
- C42 (d) reads `"stub"`, or C43 (a)/(b) fail with E3 not yet run. Those are track gaps: report them, and the rest of the walkthrough stands.

## Risk Areas
- **[HIGH] R6 standing height with 2.25-stud legs.** Mitigation: `HipHeight` is one Config row; C39 (c) measures the feet; FeetY is centralised; the bot regression gate runs at S2.
- **[MEDIUM] Texture memory on phones** (about 80 MiB raw upper bound added; compressed is lower). Mitigation: W4 and Test 7 measure GraphicsTexture; the F1-F4 ladder is asset-only swaps; the character Texture LOD is at 120 studs.
- **[MEDIUM] Client Texture count for skins** (about 1,300 in a full hub). Mitigation: client-local, LOD and hysteresis; W1 and W4 counts. Upgrade path: MeshParts with one TextureID (needs Aiden's one-time 3D import; next_planned).
- **[MEDIUM] Luau animation cost** with 32+ rigs. Mitigation: distance and frustum LOD, `MaxFullRateRigs 24`, 20 Hz reduced tier, precomputed CFrames, measured in W4. Fallback: emit KeyframeSequences from the same JSON for Animator (per-clip publish gate) if phones fail.
- **[MEDIUM] Texture face orientation** (mirrored or rotated skin faces). Mitigation: the Skin_Debug atlas and transforms baked by the generator; the look pass checks every face.
- **[MEDIUM] Normal-map convention** (OpenGL vs DirectX green). Mitigation: the test tile and the one-flag re-export.
- **[MEDIUM] Hitbox side effects.** Mitigation: occupancy filter; CanTouch false; C41 (c). It is excluded from the own hover by the character exclude list.
- **[LOW] Rolling-update schema mix (v2/v3).** Mitigation: idempotent `[2]`, the session lock, and v2 normalize keeping unknown keys.
- **[LOW] Statue PeekLook DataStore reads.** Mitigation: read-only, budget-gated, cached per season, default on failure.
- **[LOW] IP drift toward Minecraft.** Mitigation: the binding IP guards; experience-designer's board check of every skin and hat; no mc_pack file in the place.
- **[LOW] Future lighting not switched on.** PBR still renders under ShadowMap; the gate stays open until Aiden acts.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "In the VoxelWars place set Lighting > Technology = Future in the Properties panel (no script or MCP can set it), then save.", "since": "2026-10-29" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place after the fidelity build (MaterialService maps, character assets, props, 69 scripts live only in the open session until saved).", "since": "2026-10-29" }
- { "gate": "live_publish", "ask": "Publish the fidelity update (new blocky character replacing avatars, lighting, materials) to the live VoxelWars experience once you have played it.", "since": "2026-10-29" }

Not gates, but decisions for Aiden to confirm or veto (the Game Master carries them):
- The 3/16 scale (6-stud character, 2.25-stud legs, hips on the root) supersedes the Game Master's 1/6 R6-topology rig.
- 2×2 studs per block face, with the 2/3/4 comparison on the board.
- All 20 looks are free in v1; paid or crate looks later are config rows.
- The Head tab becomes the look editor; hats keep their slot and are labelled "Hats".
- Statues become gilded blocky rigs wearing the champion's look.
- Code-driven animation instead of published Animation assets.
- Originality stays RISK (carried).
- No spending: no Meshy, and the 87 uploads use the existing `upload_image` path on Aiden's account.

next_planned: MeshPart skin path (one 3D import); held-item sprite models of our own design (a flat Part with 2 Textures per item); head pitch replication; LogTop face; custom pixel skybox.

ARCHITECTURE COMPLETE

---

# VOXELWARS FIDELITY — Architecture Document
Cycle: voxelwars v1, feature design 3 (revision 2: amendment for Aiden's 2026-10-29 pack decision) | Studio: not provided (state.json names 0024ab07-4008-44ca-a220-45f76f21806c, place "VoxelWars", placeId 102398406188704; I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-fidelity.md (Game Master files it)
Architecture: T-Interactive/games/voxelwars/architecture-fidelity.md, which is my revision 1 from earlier in this run. **File this amendment directly after revision 1 in the same file.** Every revision-1 section not named here is unchanged and still in force. | Task: TYPE C — visual fidelity pass, a Minecraft-proportion character, and Blender-authored animations; now reusing the mc_pack as is (Aiden's decision).
Task type: C-HYBRID | Genre: Hypixel-style voxel minigame network (Aiden's choice)
Feature: Fidelity v1, revision 2: mc_pack reuse (default skin, block art, item meshes, 5 clips) plus look variations on top
HOOK: Six voxel minigames that always start (honest [BOT]s fill empty seats), and every match pays Gold and XP into an autumn island hub where you unlock classes, open crates and fight for a statue on the leaderboard podium.
ORIGINALITY CHECK: RISK
Originality source: carried from cycle voxelwars v1 feature design 2 (online, apis.roblox.com omni-search 2026-10-29). Reusing a Minecraft-lookalike skin and items moves the look closer to Minecraft's visual identity. The metadata guard below matters more now.
CONTENT LABEL TARGET: 16+ declared
KITS USED: none
PART BUDGET: 2770 (hard limit 5000; actual before this cycle 877 static Map parts per the Task, 875 in the last world-builder report, plus runtime rigs)

Source read for this amendment: `scratchpad\mcpack\mc_pack\build_pack.py`, `preview_attack.png` and `textures\Block_Grass.png`. Each pack block PNG is a 128×384 vertical strip: top / side / bottom cells of 16-px art upscaled ×8. The character atlas is 128×128: an 8×8 grid of 16-px cells, one cell per body-part face. The rig is the `SteveRig` armature with bones Root, Torso, Head, RightArm, LeftArm, RightLeg, LeftLeg. There are 5 actions: Idle 80 f, Walk 20 f, Run 14 f, Attack 12 f, Sneak 40 f, all at 30 fps.

## What changed in revision 2
1. **Scale is unchanged.** Revision 1 already uses 1 px = 3/16 stud, a 6-stud (2-block) character, the pack's pivots (hips at 12 px, shoulders at 22 px, neck at 24 px) and legs hanging from the root. The rig table, Motor6D C0/C1, HipHeight 0.25, hitbox, combat and feet sections all stand.
2. **The revision-1 IP guards are withdrawn.** Aiden decided (2026-10-29) to use the pack as is: its Steve-style default skin and its Diamond Sword, Diamond Pickaxe, Bow and TNT designs. He was told about the Mojang/Microsoft takedown risk and accepted it. This is recorded as his accepted decision under Risk Areas, not as a gate.
3. **The pack is reused in five places:**
   - the default skin;
   - the block colour art where the pack covers a block;
   - the item meshes, which need Aiden's one-time Studio 3D import (a `studio_ui` gate);
   - the 5 clips, using the pack's `Steve.blend` itself as the authoring rig;
   - TNT, which becomes a ready block row.
4. **The Locker Head tab still offers Skin, Hair and Eyes**, now as variations on top of the pack's default skin.

## Feature Design (changes only)

### A. Default skin and look variations (replaces revision 1 §5 "Skin texturing" atlas layout and the look-row table; the client-local Texture approach, distances, overlays, hit and statue tint, TeamBand and counts stand)

**Atlas layout is now the pack's, not the 64×64 Minecraft layout.**
- The atlas is 128×128 px with 8×8 cells of 16 px, and each body-part face owns one cell.
- Cell index = `partIndex × 6 + faceIndex`, with `cx = idx % 8` and `cy = idx // 8`.
- Part order: Torso 0, Head 1, RightArm 2, LeftArm 3, RightLeg 4, LeftLeg 5.
- Face order (Blender axes): +X, −X, +Y, −Y, +Z, −Z.
- Blender face → Roblox `NormalId` mapping, using the revision-1 axis map `X_R = −x`, `Y_R = z`, `Z_R = y`:

  | Blender face | Roblox NormalId |
  |---|---|
  | +X | Left |
  | −X | Right |
  | +Y | Back |
  | −Y | Front |
  | +Z | Top |
  | −Z | Bottom |

- `ReplicatedStorage.Shared.SkinLayout` holds this table, the hidden-face list from revision 1, and the crop math for a face of size (w, h) studs in an atlas of NX×NY cells:
  - `StudsPerTileU = w × NX`
  - `StudsPerTileV = h × NY`
  - `OffsetStudsU = cx × w`
  - `OffsetStudsV = cy × h`
  - Corrected 2026-11-02: the offsets are positive. The negative signs first written here showed the wrong cells on the Skin_Debug rig; Roblox samples at (position + offset) / tile.
  - U and V tile sizes are independent, so non-square faces (arm sides 4×12 px) fill their whole cell exactly as the pack's UVs do.
- **Flips.** The pack's UVs mirror u on its +X and +Y faces and v on −Z. A Roblox Texture cannot mirror, so `tools/skins/make_skins.py` writes a **Roblox-oriented copy** of every atlas with those cells pre-flipped.
- `Skin_Debug` (same cell grid, a letter per cell) proves the orientation. experience-designer renders it once and fixes the per-cell transform table in the generator.

**Images.** All are derived by `make_skins.py` (PIL) from the pack's `textures/Character_Steve.png`, downsampled exactly to its 128-px art. The pack's `face_pixels` colour constants are `SKIN c69680`, `HAIR 3b2a1a`, `SHIRT 00a8a8`, `PANTS 3a3a9c`, `SHOE 4a4a4a`, and the eye/iris pixels `4b3b9b`.

| Look | Rows (first = default, the pack as is) | Image | Size uploaded |
|---|---|---|---|
| Skin (6) | Skin_Default (pack skin), plus 5 skin-tone swaps of the `c69680` family (#E0B394, #B07A5A, #8A5A3C, #5E3B26, #F2D0B8); clothes unchanged | full atlas, Roblox-oriented | 128 art ×4 = 512² each |
| Hair (8) | Hair_Default (baked into the skin, no overlay), plus 7 overlays: ShortBlack, Ginger, Blonde, BuzzDark, LongBrown, CurlyBlack, Auburn (style drawn on the 5 visible head cells, alpha elsewhere) | 6-cell head strip (96×16 art) | ×4 = 384×64 |
| Eyes (6) | Eyes_Default (baked), plus 5 front-cell overlays recolouring the iris and eye-white pixels: Brown, Green, Grey, Hazel, Amber | 1 cell (16×16 art) | ×8 = 128² |

- Row names shown to players: Skin_Default displays as **"Classic"**. Not displaying "Steve" is a free mitigation and does not override Aiden's decision.
- Default rows (`Hair_Default`, `Eyes_Default`) add no Texture.
- With an overlay worn, a rig carries 31 skin Textures + 5 hair + 1 eyes (+4 team band) = 37 (41). This is unchanged from revision 1.
- `Meta.Character.DefaultLook = {Skin="Skin_Default", Hair="Hair_Default", Eyes="Eyes_Default"}`.
- BotLooks and NpcLooks are re-picked from these rows. Bots differ by tone, hair and eyes plus the TeamBand.
- Class mannequins use `Skin_Default` with the TeamBand in the class colour.
- The Free, InIndex and Crates flags stand (all 20 looks free).

**Fallback colours** (no textures, or beyond 120 studs):
- Head and arms = the skin tone.
- Torso = #00A8A8.
- Legs = #3A3A9C.

### B. Block colour art (amends revision 1 §1; normal, roughness, stud layer, Grass top and memory ladder stand)
Where the pack has a block, its 16-px art replaces ours as the colour source. experience-designer extracts the 16×16 cells from the 128×384 strips: top band = top, middle = side, bottom = bottom. The orientation is confirmed by eye against `Block_Grass.png`.

| Our block | Pack source | Use |
|---|---|---|
| Grass | Block_Grass | side cell → `VW_Grass` ColorMap; top cell → `GrassTop` face |
| Dirt / Stone / Cobble / Sand / Obsidian / EndStone | Block_Dirt / Stone / Cobblestone / Sand / Obsidian / EndStone | side cell |
| Wood and Planks | Block_OakPlanks | side cell; `VW_Planks` is the same art darkened 15% (Spruce read) |
| Log | Block_OakLog | side cell; the top cell is kept as `LogTop` for the next_planned top face |
| Wool and Bed | Block_WoolWhite | side cell, desaturated to light grey so the team colour still tints (rev 3 rule) |
| TNT (new row, unused until the Bomber class) | Block_TNT | variant `VW_TNT` from the side cell, face `TNTTop` from the top cell; `Blocks.TNT` row with Hardness 0, `Variant`, `TopFace` |
| Clay, Gravel, Snow, Brick, Quartz, Leaves, Chest, Bedrock | none | keep our art |

**Resolution decision:** upload these at **512** (the 16-px art nearest ×32), not the pack's 128.
- It is the same art, pixel for pixel.
- 512 keeps the bilinear edge 4× sharper up close, which was Aiden's "blurry" complaint, and the stud colour layer needs the resolution.
- The pack's 128 stays as memory fallback step F4. It is an asset swap only.

The generator gains `--pack <dir>` to read these cells. Our seeds still produce the 8 blocks the pack lacks. The look pass judges the mix of art styles.

### C. Item meshes (new; replaces revision 1 next_planned "held-item sprites")
The pack's `Items/DiamondSword.fbx`, `DiamondPickaxe.fbx` and `Bow.fbx` are voxel-extruded 16-px sprites. The MCP cannot persist an imported mesh, so **Aiden imports them once** (gate below):
- Studio 3D Importer, with the three FBX files.
- Place them as MeshParts in `ServerStorage.ItemModels`, named `Sword`, `Pickaxe` and `Bow`.
- Leave each one's TextureID as the import sets it, then save.
- This is a named exception to the voxel rule: 3 imported meshes, within the 10-mesh limit.

**Tier recolours.**
- `make_skins.py` (items section) palette-swaps the pack sprites' diamond keys (`d`, `D`, `e`): Wood #8A6A3A/#B08850/#6E5530, Stone #8E9097/#B0B2B8/#6E7076, Iron #D8D8D8/#FFFFFF/#A8A8A8; Diamond = the pack as is.
- Output: 6 PNGs of 16×16 art ×8 = 128²: WoodSword, StoneSword, IronSword, WoodPickaxe, IronPickaxe, and DetectiveBow (blue tint of the bow string and grip).
- These are uploaded with carriers `ReplicatedStorage.Assets.ItemSkins.<ItemId>` (Decal; the same pattern as revision 1, so no ids live in Luau).

**InventoryService.updateHeld (CHANGE):**
- If `Items[id].Model` is set and `ServerStorage.ItemModels.<Model>` exists: clone it, set `TextureID` from the ItemSkins carrier when present, scale by `Config.Inventory.HeldModelScale = 0.75`, then weld it to `Right Arm` with C0 = `CFrame(0, −1.125, −0.25) * CFrame.Angles(math.rad(−90), 0, 0) * Items[id].GripOffset`.
- It keeps `Name = "HeldItem"`, the `Item` attribute, and CanCollide, CanQuery and CanTouch false with Massless.
- **Block items** become a 0.75-stud Part with the block's MaterialVariant and tint, so the held block shows its own texture.
- Everything else (food, shears, axe, shovel, knife) keeps today's box.
- If a model is missing, it falls back to today's box (graceful absence).

**`Items` rows gain `Model: string?` and `GripOffset: CFrame?`:**
- Swords (Wood, Stone, Iron, Diamond) → "Sword".
- Pickaxes → "Pickaxe".
- Gun (Detective Bow) → "Bow".
- GripOffset default `CFrame.identity`. experience-designer tunes it from frames.

Part count is unchanged: one held part either way.

### D. Blender pipeline (amends revision 1 §7, step 1 and step 2)
- **Step 1 (rig).** Instead of rebuilding, the Game Master copies the pack's `Character/Steve.blend` to `T-Interactive/games/voxelwars/art/blender/vw_pack_rig.blend` and uses its `SteveRig` armature as the authoring rig.
  - Its conventions are exactly revision 1's: 1 BU = 1 block, PX 1/16, front −Y, right arm −X, legs parented to Root, rolls 0, euler XYZ.
  - Inspect it first, per the Blender MCP instructions: bone names, heads and parents must match the pivot table.
  - `README.md` names it the authoring rig. `vw_mc_rig.blend` and `vw_r6_rig.blend` are reference only.
  - The exporter's bone map is unchanged: Torso → RootJoint, Head → Neck, RightArm → Right Shoulder, LeftArm → Left Shoulder, RightLeg → Right Hip, LeftLeg → Left Hip; Root is folded into the three root-children.
- **Step 2 (clips).**
  - The pack's actions are **used in place**: Idle → `Idle`, Walk → `Walk`, Run → `Run`, Attack → `Swing`, Sneak → `Sneak`. Rename the Actions to `VW_<Clip>`.
  - Clip lengths become the pack's, which revision 1's table already lists for these five.
  - The other 15 clips are authored as new Actions in the same file.
  - The pack's per-clip FBX files are not used: we play animations from code, so nothing goes through the Animation Editor.
- Steps 3-5 (export math, `clips.json`, `clips_to_luau.mjs`, sanity frames) are unchanged.

### E. Assets and memory (replaces revision 1 §8 rows for skins, hair, eyes and items; block rows stand)

| Asset | Count | Uploaded size | Raw upper bound (×1.33 mips) |
|---|---|---|---|
| Block colour v2 (pack art where available) | 23 (22 + TNT side) + 1 TNTTop | 512² | 32 MiB |
| Block normal / roughness | 22 / 22 (+TNT) | 512² / 256² | 30 / 7.5 MiB |
| Skins | 6 | 512² | 8 MiB |
| Hair overlays | 7 | 384×64 | 0.9 MiB |
| Eyes overlays | 5 | 128² | 0.4 MiB |
| TeamBand | 1 | 512² | 1.3 MiB |
| Item recolours | 6 | 128² | 0.4 MiB |
| Icon atlas v3 (look icons re-rendered from the new rows) | 1 | 1024 wide | replaces v2 |
| Skin_Debug | 1 | 512² | Studio only |

- Uploads total **96**.
- The item meshes come via Aiden's import, not `upload_image`.
- Raw upper bound added over today ≈ 51 MiB, measured in W4 against `TextureBudgetMb 160`; the F1-F4 ladder stands.

## Script Modifications (additions to revision 1)
- **SkinLayout:** the pack cell grid, the Blender → Roblox face map, NX/NY per image kind (skin 8×8, hair strip 6×1, eyes 1×1), and the crop math above. It replaces the 64×64 regions.
- **CharacterSkin:** uses the per-image-kind crop. A default row adds no overlay Texture.
- **MetaConfig:**
  - Look rows per §A (ids above; `Fallback` colours).
  - `DefaultLook`.
  - `BotLooks` and `NpcLooks` re-picked.
  - Classes `Look.Skin = "Skin_Default"` for all eight. The TeamBand carries the class colour.
- **Blocks:** add a `TNT` row (Material Fabric, Hardness 0, Tool none, Variant `VW_TNT`, TopFace `TNTTop`, Drop TNT). It is not in any mode's loot or shop yet, and no Mode reads it.
- **Items:** `Model` and `GripOffset` fields (§C). The `TNT` block item comes automatically from Blocks, as Items does today.
- **InventoryService:** `updateHeld` per §C.
- **MetaHarness:**
  - C40 (b) ids become `Skin_*`, `Hair_*` and `Eyes_*` from §A.
  - C43 (b) expects Skins 6, Hair 7 (the default has no carrier), Eyes 5, Band 1, plus ItemSkins 6.
  - New clause C43 (e): when `ServerStorage.ItemModels.Sword` exists, a harness `Inventory_SelectSlot` to a WoodSword gives a `HeldItem` that is a MeshPart with a non-empty TextureID. If ItemModels is absent, clause (e) records "skipped: import pending" and passes. The import is a gate, not a code fault.
  - The expected `ChecksPassed` stays **43**.
- **experience-designer chunk `apply-character-assets.luau`** also builds `ReplicatedStorage.Assets.ItemSkins.<ItemId>`.

## Build Order (amendment)
| Step | Owner | Change |
|---|---|---|
| G1 | Game Master | Copy and inspect the pack `Steve.blend` as `vw_pack_rig.blend`; rename the 5 actions; author the 15 new clips; export (no rig rebuild) |
| E1 | experience-designer | `make_textures.py --pack` (pack cells for 10 blocks + TNT; ours for the rest) |
| E2 | experience-designer | `make_skins.py` from `Character_Steve.png`: Roblox-oriented default, 5 tones, 7 hair, 5 eyes, band, debug, 6 item recolours, look icons |
| G2 | Game Master | 96 uploads + carriers' ids in `art/uploaded.json` |
| A1 | **Aiden** (gate) | One-time 3D import of the three item FBX files into `ServerStorage.ItemModels` (`Sword`, `Pickaxe`, `Bow`), then save. Everything else proceeds without it (box fallback) |
| S2 | luau-scripter | Add the InventoryService held-model path and the Items/Blocks rows to its S2 list |

Everything else in revision 1's build order is unchanged.

## Risk Areas (additions)
- **[HIGH, accepted by Aiden 2026-10-29] IP takedown risk.** The default skin is a Steve lookalike, and the Diamond Sword, Pickaxe, Bow and TNT copy Minecraft's iconic designs. A Mojang/Microsoft claim could get assets moderated or the experience taken down. Aiden was told and accepted it, so this is not a gate. Mitigations that do not override him:
  - Every pack asset sits behind config rows and carriers. Reverting to original art is an asset and row swap with no code change; revision 1's original-look generator spec stays on file for that.
  - The default skin displays as "Classic", not "Steve".
  - Metadata (title, description, icon, keywords) never says Minecraft, Steve or Mojang.
  - The decision is recorded in `decisions.md`.
- **[MEDIUM] Art-style mix** between the pack blocks and our 8 others. Mitigation: the look pass; recolour or re-draw ours to the pack's palette if they jar.
- **[MEDIUM] Item import gate stalls.** Mitigation: the box fallback ships; C43 (e) skips cleanly.
- **[LOW] Atlas cell flips.** Mitigation: Skin_Debug and the generator's pre-flip table.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "One-time Studio 3D import of the pack's Items/DiamondSword.fbx, DiamondPickaxe.fbx and Bow.fbx as MeshParts into ServerStorage.ItemModels named Sword, Pickaxe and Bow, then save the place.", "since": "2026-10-29" }
- Revision 1's three entries stand: the `studio_ui` Technology = Future switch, the `studio_ui` save after the build, and the `live_publish` of the fidelity update.

Recorded decision, not a gate: Aiden 2026-10-29 chose to use the mc_pack as is (Steve-style default skin, Diamond Sword/Pickaxe/Bow/TNT designs, pack textures and clips) knowing the Mojang/Microsoft takedown risk, and accepted it.

ARCHITECTURE COMPLETE
