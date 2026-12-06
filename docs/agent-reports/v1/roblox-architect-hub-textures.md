

---

# VOXELWARS HUB — Architecture Document
Cycle: voxelwars v1, feature design 2 (revision 3 amendment: pixel block textures) | Studio: not provided (state.json names 0024ab07-4008-44ca-a220-45f76f21806c, place "VoxelWars", placeId 102398406188704; I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-hub.md (Game Master writes it)
Architecture: T-Interactive/games/voxelwars/architecture.md (bots), plus my revision 2 hub document from earlier in this run. **File this amendment directly after revision 2, in the same file.** Every revision-2 section not named below is unchanged and still in force. | Task: TYPE B — the hub (lobby) expansion and the meta systems, with Aiden's 2026-10-29 change folded in: Minecraft-style 16×16 pixel textures on every ground and building block, in the hub and in the arenas.
Task type: B | Genre: Hypixel-style voxel minigame network (Aiden's choice). Kits: T-Interactive/kits/README.md. Content label target: Minimal (PvP violence already flagged; audience 16+).
HOOK: Six voxel minigames that always start (honest [BOT]s fill empty seats), and every match pays Gold and XP into an autumn island hub where you unlock classes, open crates and fight for a statue on the leaderboard podium.
ORIGINALITY CHECK: RISK
Originality source: carried from revision 2 (online, apis.roblox.com omni-search 2026-10-29). Textures change the look, not the loop, metadata or place structure, so the verdict stands. Minecraft-style pixel art is the genre's convention. All 21 textures are our own art.
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 3255 (hard limit 5000; actual before this cycle 2)

## Decisions
1. **One MaterialVariant per block type**, in `MaterialService`, named `VW_<BlockId>`. Each variant is set as follows:
   - `BaseMaterial` = that block's existing `Blocks[id].Material`, so friction, density and footstep sound are unchanged and Snow and Sand behave as today.
   - `ColorMap` = the uploaded PNG.
   - `StudsPerTile = Config.BLOCK` (3), so one 16×16 tile covers exactly one block face.
   - `MaterialPattern = Regular`. Organic would scramble the pixel grid.
   - Every block part's `Color` becomes the **tint**. The texture is multiplied by Color, so each block's `Tint` defaults to white `#FFFFFF`.
   - Wool and Bed keep team tinting: their PNGs are drawn light and near-grayscale, and `o.Color` (team colour) tints them exactly as today.
2. **Top vs side faces.**
   - **Grass:** the variant carries the **side** art (dirt with a green fringe), and one `Texture` instance (Face Top, `GrassTop` art) sits on the top face.
     - Cost: **0 BaseParts**, plus 1 Texture instance per Grass block.
     - Grass appears only as the surface layer of islands (`Kit.Island` layer 0). So it is roughly 700-1,000 Textures in the largest arena and 1 on the hub grass slab.
     - The alternative, 6 Textures per block, is about 6× the instances for no visible gain, because the bottom and inner faces are never seen. Rejected.
     - The overlay sits behind `Meta.Textures.GrassTopOverlay = true`. If roblox-playtester Test 7 shows a frame-time or memory problem in a full Bed Wars match, the fallback is `false`, which renders grass as side art on every face.
   - **Log:** bark on all faces in v1. Log ends are only visible under tree canopies.
     - `TopFace = "LogTop"` uses the same mechanism and is a one-row change later: next_planned.
   - **Glass and Barrier:** no variant.
     - Glass stays `Enum.Material.Glass`. A MaterialVariant ColorMap ignores alpha, so a framed see-through glass texture is not possible this way. next_planned: a pane-frame Texture overlay if Aiden wants the look.
     - Barrier is invisible.
3. **Hub world.** Every hub part whose palette key is a **ground or building block** gets the matching variant through the mapping table below.
   - Signs, Neon lights, the portal face, board screens and plates, prompt anchors, props under 6 studs, cosmetics, mannequins and NPCs stay SmoothPlastic.
   - This overrides voxel README rule 6 ("no textures on voxel faces") **for VoxelWars only**, by Aiden's 2026-10-29 decision. Record it in decisions.md.
   - Hub boxes are on the 8-stud grid while tiles repeat every 3 studs, so a partial tile can show at a merged-box edge. experience-designer `look` judges the seams from play screenshots. If a seam reads badly, world-builder rounds that box to a multiple of 3 where gameplay dimensions allow.
4. **Graceful absence.**
   - `VoxelService.Init` resolves each `Variant` once: `MaterialService:FindFirstChild(name)`, which must be a MaterialVariant with a non-empty ColorMap.
   - Missing ones are cached as absent and logged once as `[Voxel] texture variant missing <name>`.
   - Such blocks render exactly as today (Material plus `Color`), so the code, world and texture tracks can land in any order.
5. **Texture size.** 512 px nearest-upscaled PNGs, as specified, so Roblox's bilinear filtering keeps hard pixel edges.
   - Cost: 21 × 512² RGBA is about 21 MB of texture memory before mip and compression.
   - **MEDIUM risk on low-end phones.** roblox-playtester measures memory with all variants loaded. If it is high, experience-designer re-exports at 256 px (about a quarter of the memory) as a pure asset swap.

## Texture set
21 PNGs: 20 variants plus 1 face texture. All are drawn by experience-designer in `T-Interactive/games/voxelwars/art/textures/`.

| Asset | Block(s) | BaseMaterial (= Blocks.Material) | Tint rule |
|---|---|---|---|
| VW_Wool | Wool | Fabric | light grayscale art; team colour tints |
| VW_Clay | Clay | Slate | white |
| VW_Wood | Wood (Oak Planks) | WoodPlanks | white |
| VW_EndStone | EndStone | Limestone | white |
| VW_Obsidian | Obsidian | Basalt | white |
| VW_Cobble | Cobble | Cobblestone | white |
| VW_Grass (side) + GrassTop (Texture) | Grass | Grass | white; the top art can be tinted per palette (hub autumn green) |
| VW_Dirt | Dirt | Ground | white |
| VW_Stone | Stone | Slate | white |
| VW_Sand | Sand | Sand | white |
| VW_Gravel | Gravel | Pebble | white |
| VW_Snow | Snow | Snow | white |
| VW_Planks | Planks (Spruce) | WoodPlanks | white |
| VW_Brick | Brick | Brick | white |
| VW_Quartz | Quartz | Marble | white |
| VW_Leaves | Leaves | Grass | light grayscale; hub autumn tints #E07A2E / #C9462C / #E8B13A; arenas #3C782E |
| VW_Log | Log | Wood | white |
| VW_Bed | Bed | Fabric | light; red tint (`def.Color`) |
| VW_Chest | Chest | WoodPlanks | white |
| VW_Bedrock | Bedrock | Slate | white |

Two consequences of the BaseMaterial rule:
- Clay, Stone and Bedrock share Slate, and Wood, Planks and Chest share WoodPlanks. That is allowed: variants are told apart by name.
- Leaves keep `Transparency = 0.1`.

## Config (new rows)
- `Blocks.<id>.Variant: string?` ("VW_<id>"), `Blocks.<id>.TopFace: string?` (Grass only: "GrassTop"), and `Blocks.<id>.Tint: Color3?` (default white when Variant is set).
  - These go in `ReplicatedStorage.Shared.Blocks`.
  - The existing `Color` stays as the untextured fallback.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Meta.Textures.Enabled | boolean | true | VoxelService, world-builder chunk | master switch; false = today's look |
| Meta.Textures.GrassTopOverlay | boolean | true | VoxelService | the per-block top Texture; perf fallback |
| Meta.Textures.StudsPerTile | number | 3 (= Config.BLOCK) | the materials chunk, check C38 | one tile per block face |
| Meta.Textures.FacesFolder | string | "BlockFaces" | VoxelService | `ReplicatedStorage.Assets.BlockFaces` |
| Meta.Textures.HubPalette | rows | the table below | world-builder chunk, C38 | which hub parts are textured |

**`Meta.Textures.HubPalette`** (palette hex → block id + tint):

| Palette | Block | Tint |
|---|---|---|
| Grass #7FA34A | Grass (with TopFace) | top tint #B8D27A |
| Dirt #8A5A3B | Dirt | white |
| Stone #7D7D86 | Stone | white |
| Dark stone #5E5E66 | Cobble | #A0A0A8 |
| Cobble #A39E93 | Cobble | white |
| Trim #847F75 | Cobble | #C8C8C8 |
| Planks #A8743F | Wood | white |
| Dark wood #6E4527 | Planks | white |
| Cream #EFE3C8 | Quartz | white |
| Tree trunks | Log | white |
| Canopies | Leaves | autumn tints above |

Roofs (#9E3B2C) and all accent, sign and Neon keys stay SmoothPlastic.

## Script Modifications (additions to revision 2)
**Blocks (ModuleScript) — ReplicatedStorage.Shared.Blocks**
- CURRENTLY: `{Id, Name, Color, Material, Hardness, Tool, Transparency, Unbreakable, Drop}`.
- CHANGE:
  - `BlockDef` gains `Variant: string?`, `TopFace: string?` and `Tint: Color3?`.
  - Every row in the texture-set table gets `Variant = "VW_<id>"`; Grass also gets `TopFace = "GrassTop"`.
  - Glass and Barrier get no Variant.
- READS: none.
- EDGE CASES: Items.luau builds block items from Blocks. Item Color stays `Color`, the untextured value, so hotbar swatches are unchanged.

**VoxelService (ModuleScript) — ServerScriptService.Server.Services.VoxelService**
- CURRENTLY: `SetBlock` makes one 3-stud Part with `Color = o.Color or def.Color` and `Material = def.Material`.
- CHANGE:
  1. `Init` builds `_variantOk: {[string]: boolean}` and `_faceTemplates: {[string]: Texture}` once, from `MaterialService` and `ReplicatedStorage.Assets.BlockFaces`, when `Meta.Textures.Enabled`. Missing entries warn once.
  2. In `SetBlock`, when `def.Variant` and `_variantOk[def.Variant]` are both set:
     - Set `part.MaterialVariant = def.Variant`.
     - Set `part.Color = o.Color or def.Tint or WHITE`.
     - If `def.TopFace`, `GrassTopOverlay` and the template exist: clone the template (`Face = Top`), name it `TopFace`, and parent it to the part before the part is parented.
     - Otherwise, today's two lines exactly.
  3. `Remove` is unchanged: destroying the part destroys its Texture.
- READS: Meta.Textures.*
- EDGE CASES:
  - Team Wool and Bed keep `o.Color`, which now acts as a tint.
  - Breaking-progress visuals, if any read `part.Color`, get the tint value; nothing in the mirror reads it back.
- INTERACTION: the arena builders (`Match.SetBlock`, `Match.Fill`, `Kit.*`) all route through `VoxelService.SetBlock`, so **every mode is textured with no Mode edits**.

**MetaHarness:** add check C38 (below) and `C38` to its `checkIds`.

**Unchanged:** Items, the Modes, Kit, and the bots code.

## World Layout (amendment)
- **Hub texturing.** world-builder's replay chunks apply the HubPalette table to every part whose palette key is listed:
  - `Material = Blocks[block].Material`.
  - `MaterialVariant = Blocks[block].Variant`.
  - `Color = row tint`.
  - The single `HubIsland.GrassTop` slab also gets one `Texture` cloned from `ReplicatedStorage.Assets.BlockFaces.GrassTop`, with Face Top and tint `Color3 = #B8D27A`.
  - Each textured part carries the attribute `BlockType: string = <block id>`, which C38 reads.
- **New tag:** none. The `BlockType` attribute is the hook.
- **Part counts:** unchanged. A variant is a property, and a Texture is not a BasePart.
- **Instance cost added:** hub ≈ 1 Texture. Arenas ≈ 1 Texture per Grass block, at most about 1,000 per arena (measured in roblox-playtester Test 7).

## Build Order (amendment, with owners)
The steps join the parallel tracks of revision 2. Nothing blocks on them, because of graceful absence.

| Step | Owner | Work |
|---|---|---|
| T1 | experience-designer | Draw the 21 PNGs: 16×16 originals plus 512 px nearest-upscaled exports, in `T-Interactive/games/voxelwars/art/textures/`. Add `art/textures/manifest.json`: `{asset, block, baseMaterial, role: "variant"|"face", file}`. Wool, Bed and Leaves are drawn light and grayscale for tinting. |
| T2 | Game Master | `upload_image` each PNG. Record the ids in `art/uploaded.json` and add each to `content/assets.json` `verified` (content-lint C3). Preload-check each with `ContentProvider:PreloadAsync`. |
| T3 | experience-designer | Write the replay chunk `art/textures/apply-materials.luau` and run it with `execute_luau` (Edit). It is idempotent: create or update `MaterialService.VW_<id>` (BaseMaterial, ColorMap, StudsPerTile 3, MaterialPattern Regular) and `ReplicatedStorage.Assets.BlockFaces.GrassTop` (Texture, Face Top, StudsPerTileU/V 3). It returns a count. These are instances, not scripts, so there is no ownership overlap with luau-scripter. |
| T4 | luau-scripter | `Blocks` fields, `VoxelService` Init and SetBlock changes, `Meta.Textures` rows, MetaHarness C38. Order: after S1 in revision 2's scripter track. |
| T5 | world-builder | Apply HubPalette variants, tints and the `BlockType` attributes in the hub replay chunks. The material names can be set before T3 lands; parts render their base material until then. |
| T6 | Game Master / roblox-playtester | Run C38. Test 7 adds texture memory (Stats `GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)`) and the instance count during one Bed Wars match with GrassTopOverlay on. The experience-designer `look` pass judges seams and pixel crispness from screenshots. |

## PLAY-TEST WALKTHROUGH (amendment)
Proof changes to `ChecksPassed` expected **38** (`ChecksFailed` 0), read the same way.

Insert as **step 36a**, before revision 2's step 36 (`reset`):
- `H("start", {mode="BedWars", bots=1, brains="idle"})`; wait 3 s; `H("check", {id="C38"})`; then `H("stop", {})`.
- **C38**, all must hold:
  1. Every `Blocks` row with a `Variant` resolves `MaterialService:FindFirstChild(Variant)`, and that is a `MaterialVariant` with `ColorMap ~= ""`, `BaseMaterial == def.Material`, `StudsPerTile == Meta.Textures.StudsPerTile` and `MaterialPattern == Regular`.
  2. Every `TopFace` resolves to `ReplicatedStorage.Assets.BlockFaces.<name>`, a `Texture` with `Texture ~= ""`.
  3. In the live Bed Wars arena, a sampled block of each type present has `MaterialVariant == def.Variant`. Every Grass block has exactly one `TopFace` child while GrassTopOverlay is on. The Wool shell from earlier checks is tinted with the team colour.
  4. Every hub part with a `BlockType` attribute has the matching `MaterialVariant`, and `Workspace.Map.HubIsland.GrassTop` has its Top Texture.
  5. No `[Voxel] texture variant missing` line appears in LogService.
  - The evidence lists any unresolved names.

Step 37 then reads `ChecksPassed` = 38.

**Abort note:** if MaterialService has no `VW_*` variants (T3 not run), C38 fails by design. That is a texture-track gap, not broken game code; the rest of the walkthrough is unaffected.

roblox-playtester also gets the C38 rules 1-2 as a structural Edit-mode item under Test 6 (tags and config wiring).

## Risk Areas (additions)
- **[MEDIUM] Texture memory on phones** (about 21 MB at 512 px). Mitigation: measure in Test 7; a 256 px re-export is an asset-only swap.
- **[MEDIUM] Grass top Texture instance count in big arenas.** Mitigation: `Meta.Textures.GrassTopOverlay` toggle; measured in Test 7.
- **[MEDIUM] Hub tile seams on the 8-stud grid.** Mitigation: the experience-designer `look` pass; round flagged boxes to multiples of 3.
- **[LOW] Tint changes visible colour.** Gameplay-relevant colours (team Wool, Bed) still come from `o.Color`, now a tint over light art. C38 checks the Wool team tint. The bot brains read block types, not colours.
- **[LOW] content-lint C3.** Texture ids live only in instances and art json, not in Luau, so C3 scans nothing new. The Game Master still verifies every id in assets.json (T2).

## WAITING ON AIDEN
- None new. Revision 2's four entries stand (pricing, questionnaire, and two studio_ui). The texture change was Aiden's own decision (2026-10-29), so it opens no gate. The Gems rename, the class list, seasons, lighting preset, hub bots and originality RISK remain decisions for him to confirm or veto.

ARCHITECTURE COMPLETE
