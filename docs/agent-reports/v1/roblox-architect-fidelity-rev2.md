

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
  - `OffsetStudsU = −cx × w`
  - `OffsetStudsV = −cy × h`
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
