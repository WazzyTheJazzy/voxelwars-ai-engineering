=== EXPERIENCE REPORT ===
Run: VoxelWars one-shot, round voxel3d, slice 1 (game root T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704), used only for the palette upload and read-only checks
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-voxel-models.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md
Mode: build

SUMMARY: All 87 meshes are generated, exported and checked, and I read every model on the contact sheets. The two chests are the strongest work. Nothing has been imported into Studio, so everything below is judged from Blender renders: Roblox lighting, the texture on a real MeshPart and viewport cost are still unproven.

SPEC: none

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none (this run makes models, not GUI)
- Mobile check: not applicable   Console clean: not applicable, no script ran and no play session started
- Script Source: none edited. Studio: only the upload and two ContentProvider checks; no instance created.

OUTPUTS (under T-Interactive/games/voxelwars/):
- tools/models/make_voxels.py: the generator
- art/models/batch-1.fbx, batch-2.fbx, batch-3.fbx
- art/models/voxel_palette.png: 1024 px, 514 colours, 662 of 1024 cells used, so there is room for more
- art/models/manifest.json
- art/models/contact-sheet.png (batch 1), contact-sheet-2.png (batch 2), contact-sheet-3.png (batch 3)
- art/models/hero-chests.png: closed on the top row, open below
- world/41_file_models.luau: generated from the manifest, not run. Palette id baked in; Theme.Art.VoxelPalette wins once it exists.
- art/uploaded-voxel.json, and content/assets.json (id added to verified, note extended)
- world/README.md: one short section for the new chunk

PALETTE ID: rbxassetid://133331867971651 (the scripter adds Theme.Art.VoxelPalette). Uploaded with upload_image from 127.0.0.1; the server is stopped. PreloadAsync did not answer in Edit in two tries (12 and 15 seconds), the same silence an earlier round recorded, so the id is uploaded but not yet proven to load. The file's sha1 is in art/uploaded-voxel.json and the manifest; the generator warns if the palette changes after upload.

REGENERATE EVERYTHING (from T-Interactive/games/voxelwars/, about 15 seconds):
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_voxels.py
Add VW_VOX_NO_RENDER=1 to skip the sheets. Changing a colour changes the palette, which then needs uploading again.

COUNTS:
| Batch | Meshes | Tris | Contents |
|---|---|---|---|
| 1 | 20 | 38,268 | 6 chest parts, 6 Upgrade_, the 8 Item_ models in class kits (read from MetaConfig) |
| 2 | 34 | 39,268 | the other 17 Item_, 4 Res_, 6 Mode_, 7 Slot_ |
| 3 | 33 | 33,064 | 5 Cos_Name, 8 Cos_Title, 4 Cos_Frame, 5 Cos_Kill, 5 Cos_Trail, 5 Head_, Cape_Voxel |
- Total 87 meshes, 110,600 tris. Budget: nothing over.
- Chest_Wood: Body 4,744, Lid 5,700, Lock 496. Chest_Gem: Body 4,692, Lid 5,700, Lock 496. Limit 8,000 per part.
- Other meshes: 380 (Item_DiamondShovel) to 2,646 (Mode_TNTRun). Limit about 3,000.

HOW THE 87 WERE MADE:
- Automatic, icon inflated (13): the 4 swords, Item_Knife, Item_DiamondShovel, Mode_MurderMystery, Slot_NameColor, 5 Cos_Name. The letters also get their counters opened, because the outline had filled them black.
- Redrawn in pixels, then inflated (20):
  - 3 pickaxes: the icon's head read as a hook.
  - Item_IronAxe: a white blob.
  - Item_Gun: the bow became a tangle.
  - Item_Steak: read as a red ball, now plump meat on the bone, the icon's own idea.
  - 3 armours: a plain rectangle became a pillow; now shoulders, waist and neck.
  - Upgrade_ApplePouch: the gold circle read as a coin, now a golden apple on a tied sack.
  - Upgrade_ToughSkin: the plus merged into the heart, now embossed.
  - Upgrade_SharpStart: stone sword plus two glints, so it differs from the item.
  - Mode_Duels: two real swords crossed in depth.
  - Item_Shears: finger loops opened and a pivot added.
  - Slot_KillMessage and 5 Cos_Kill: every kill message was the same bubble recoloured; each now has its own emblem.
- Hand-built grids (42):
  - 7 block items (Wool, Wood, Clay, Glass, EndStone, Obsidian, Cobble): the icons are fake isometric cubes, so these are real cubes from the world's own textures, stud on top (Glass is drawn in code, no world texture).
  - Mode_TNTRun (real block, clean TNT letters), Mode_BedWars (real bed), Mode_SkyWars (floating island with a chest), Mode_Spleef (snow block and shovel).
  - Item_Boots (a real pair), Item_GoldenApple (true round form with a dimple).
  - Res_Iron, Res_Gold (cast bars), Res_Emerald, Res_Diamond (cut stones in a drawn silhouette, inflated; true 3D stones read as cabbage).
  - Upgrade_StartBlocks (a real pile of world blocks), Upgrade_StartIron, Upgrade_GoldRush (real bars with a plus or an arrow).
  - Slot_Title and 8 Cos_Title: the ribbon inflated to a table with legs, then read as a sofa; now a bowed panel with folded V-cut tails, each with its own emblem.
  - Slot_Frame and 4 Cos_Frame: a plain ring became bevels and per-material detail.
  - Slot_DropTrail and 5 Cos_Trail: the icon read as a golf club; now a head with a tail of floating cubes.
  - Slot_Head and Slot_Cape: same builds as the hat and the cape, in the slot's colours.
- Hero and cosmetics, as asked (12): 6 chest parts, 5 Head_, Cape_Voxel.

CHEST NOTES:
- 30 x 20 x 23 voxels at 0.2 studs: 6 x 4 x 4.6, lid seam at 2.6. COLOURWAYS is parsed from make_chest.py, not copied.
- The lid is a real shell, so the inside shows when it opens: stepped boards, brightest beside the hinge.
- I raised the glow floor to 0.8 studs below the rim. At the original 2-stud depth it could not be seen at all from a 26 degree camera.
- The Lock is the one part past the contract's depth: it reaches 0.2 studs in front of the 4-stud footprint, and Body and Lid stay inside it.

CHECKS RUN:
- Round trip: every batch re-imported into Blender and compared with the manifest. All 87 present, names exact, raw axes, sizes, centres and tris match, UVs in range, no image in any FBX. 0 problems.
- Filing chunk: Selene 0 parse errors. Its only complaint is the one-argument place guard assert, written as in world/36. Not executed, as told, so its logic is untested until the first import.
- Small icons at 96 px, and with the palette box-filtered to 256 px: both read, no visible colour bleed. Blender does not reproduce Roblox's mips exactly.
- Hats match the saved ServerStorage.Cosmetics.Head bounding boxes and centres, asserted at build time, and read from Studio this run.

STILL WEAK, IN MY HONEST OPINION:
- Head_KnightHelm: reads as a helm but has a boxy, toaster-like front. The first thing I would rebuild.
- Item_DiamondShovel: automatic, and its head is closer to a paddle.
- Upgrade_ApplePouch: busy at small icon size.
- Cos_Trail_Sparks: the thinnest of the trails.
- Res_Emerald and Res_Diamond: the silhouette is right, but the inflate leaves some streaking on the facets.
- Stud tops on Item_Wool and the other noisy block textures get grainy at small sizes. Dropping studs on them is a one-word change.
- Item_Steak is meat on the bone, not a flat steak. A flat T-bone read as a badge, so this is my choice; Aiden may want otherwise.

PRINCIPLES CHECK:
- 1 World first: PASS — the items become real objects; a panel still frames them, but the art no longer depends on a flat icon.
- 2 Show, don't tell: PASS — every model reads without its label on the sheets, and titles and kill messages now differ by emblem, not only colour.
- 3 Every action answers back: RISK — these are static meshes; motion and sound belong to Icon3D, PropClips and the cutscene, none of which exist yet.
- 4 One clear goal: PASS — no goal UI touched.
- 5 The fair is alive: RISK — depends on the motion table and the budget of 6 animating, not on this run.
- 6 Players' words: PASS — no player-facing text added; the keys and tris on the sheets are for us.
- 7 Phone first: RISK — triangle budgets are met and small icons read, but viewport cost on a phone is unmeasured.
- 8 Calm, kind and honest: PASS — chest floor and stage colours are neutral, nothing on a chest hints at a rarity, the pumpkin is friendly.
- 9 Test hooks never shape the UI: PASS — hooks are names, attachments and manifest rows; nothing visual exists for a test.

HANDOFF:
- none as a separate file: this run's prompt named no Handoff out, so the facts the scripter needs are here. 87 meshes, 0 moments, 0 open questions beyond the issues below.
- Theme.Art.VoxelPalette <- rbxassetid://133331867971651 : add the row | motion none | sound none | fx none
- Icon3D camera <- every model's front faces -Z, +Y up : to match the sheets, place the camera from the model's centre along (0.476, 0.438, -0.762) | motion per Theme.Voxel3D | sound none | fx none
- Chest_Wood, Chest_Gem <- Model, PrimaryPart Body, pivot at the base centre : Hinge (0, 2.6, 2), Mouth (0, 2.6, 0), LockSeat (0, 1.9, -2), positions relative to the pivot, Attachments on Body | motion Chest_* clips | sound per contract | fx from Mouth
- Head_<Id> <- MeshPart, pivot at the hat's base on the head axis : bounding-box centre matches the saved handle, so the saved AttachOffset still fits a MeshPart placed where the Handle was | motion none | sound none | fx none
- Cape_Voxel <- MeshPart, row Color into MeshPart.Color : front plane aligned with the old handle's front, folds run back, so place it by manifest centre (0, 0, 0.0938) on top of the old offset, or it sinks 0.09 studs into the torso | motion cape joint | sound none | fx none
- Not in this run: PropClipData clips (contract section 5) and the rendered fallback atlas (plan section 1). Currency, Crate_ and Pack_ icons were not on the task's list and have no model.
- First import: run 41_file_models.luau and read its return line before importing batches 2 and 3. It reports the import scale and warns on rotation or swapped axes. An earlier import needed x3 scaling; Size is set from the manifest either way.

ISSUES:
#1 [MEDIUM]: Cape tint relies on the palette's alpha, unproven in Roblox
Location: art/models/voxel_palette.png tint cells, Cape_Voxel
Expected: MeshPart.Color shows through the alpha and tints the cape   Actual: previewed in Blender only; from my memory of Roblox, not tested here
Impact: if Roblox does not blend it, every cape shows as black and grey
Fix: experience-designer — on a failed check after batch 3, generate one opaque mesh per cape row instead; the shape code already takes colours (Slot_Cape uses it)

#2 [LOW]: Palette id not yet proven to load
Location: art/uploaded-voxel.json, content/assets.json
Expected: PreloadAsync Success   Actual: ContentProvider gave no answer in Edit, twice
Impact: none seen; a bad id would show as untextured white models at the first import
Fix: Game Master — confirm on first import by eye, then update the note in both files

#3 [LOW]: Flame halo no longer glows
Location: Head_FlameHalo
Expected: the old union used Neon   Actual: filing sets SmoothPlastic per contract, and Neon would ignore the texture
Impact: bright colours but no bloom in the world
Fix: luau-scripter — add a small effect at wear time if it looks flat; world-builder and art unchanged

#4 [LOW]: Glow floor is colour, not light
Location: Chest_*_Body floor
Expected: a warm pool when the lid opens   Actual: only as bright as the scene lights it; a dark vault or a viewport will dim it
Impact: the open chest could look dull before Stage lights turn on
Fix: luau-scripter — a neutral PointLight at Mouth in the cutscene, on from LidOpen for every rarity, so it stays honest

WAITING ON AIDEN:
- None (the Game Master runs File > Import 3D under the plan's approval)

READY FOR REVIEW
