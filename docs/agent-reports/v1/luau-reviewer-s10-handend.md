## R2-S10-HANDEND: cause of the cyan band on the hand end

This was an offline, read-only check. I made no Studio calls, edited no repo files and wrote no report file. My scripts and crops are in `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/handend/`: `cells.py`, `audit.py`, `audit-out.txt`, `edge.py`, `line.py`, `crop.py` and two crops.

**The mirror changed during the run.** At 11:39:38 the mirror was rewritten with the post-fix `SkinLayout` (152 lines) and `CharacterSkin`. `Crop`, `Region` and `FaceSize` are unchanged, so the diagnosis holds for both versions. Line numbers below are from the current mirror.

### Cause
**(a) The art itself.** In every skin atlas, the arm's Bottom cell carries the shirt's short-sleeve rows.
- **Where it starts:** the pack builder, `art/mc_pack/extracted/mc_pack/build_pack.py:346-351`. For arms, only the `+Z` face (Top) is filled with shirt (line 348). Every other arm face gets the 5-row sleeve band (line 349), and that includes `-Z`, the Bottom face, which is the hand end.
- **Why it survived:** `tools/skins/make_skins.py` copies `-Z` untouched (`TRANSFORMS`, line 53). Its header (lines 17-18) assumed the Top and Bottom art was uniform, but the arm Bottom is not.
- **(b) is only a secondary edge effect,** and only on the Right Arm (see Evidence, point 4).
- **(c) is ruled out:**
  - The arm part colour is the skin tone, not cyan: `CharacterRig.luau:207-208` sets it from `Fallback.Arms`, which `MetaConfig.luau:2057` sets to `s.Tone`.
  - All six uploads are fully opaque (alpha 255 everywhere), so the bare part never shows through a Texture.

### Evidence
1. **The atlas cells.** The art and upload PNGs (`art/skins`) are 128 px art and an exact 4x copy at 512 px.
   - Right Arm Bottom is cell 17, at (1,2). Left Arm Bottom is cell 23, at (7,2).
   - Art rows 0-4 are shirt (`#00A8A8` / `#009A9A`) and rows 5-15 are skin (`#C69680` / `#BC8E79` in Skin_Default).
   - On the upload that is 20 of 64 rows, or 1280 of 4096 px: **31.2% cyan**.
   - All six tones are identical, because the retone step only changes skin pixels.
   - The Top cells, (0,2) and (6,2), are 100% shirt.
2. **The crop stays exactly inside the cell.** The arm is 4×12×4 px × 0.1875 (`Config.luau:150,165-166`), so the Bottom face is 0.75 × 0.75 studs (`SkinLayout.luau:138`).
   - `Crop` (`SkinLayout.luau:143-149`) gives StudsPerTile 6 × 6.
   - Right Arm: offset (0.75, 1.5), which is UV [0.125, 0.25] × [0.25, 0.375], or upload px x64-127, y128-191. That is exactly the cell.
   - Left Arm: offset (5.25, 1.5), which is px x448-511, y128-191. That is exactly the cell too.
   - Colours inside the rectangle: the top edge row (y128) is shirt, the bottom edge row (y191) is skin, and the side columns are shirt for y128-147 and skin for y148-191.
3. **The Forager close-up matches the art, not a filter blur.** I measured `frames/fix/forager-ls-crop.jpg` along three lines across the face. Cyan takes 31%, 36% and 40% (perspective), and its mean colour is (2, 205, 212), a solid, fully saturated band. `scout-arm-x4.png` shows the same solid band, about (0, 205, 175) and about 6 px wide at 1x, on the edge of the hand-end face.
4. **The thin edge in standing views is a different, smaller effect: texture filtering at the cell border.**
   - In `fix-confirm-before.jpg` we see the character's back and right side, so the arm in the crop is the **Right Arm**. The camera is above the hand (the hand is below the horizon), so the Bottom face points away from the camera and is not drawn.
   - The line is therefore inside the side faces' own Textures. It is 1-2 px of partial blend, about (135-166, 167-181, 165-172), against skin of about (190, 178, 176). That is a mix of skin and cyan, not solid cyan.
   - Why only the Right Arm: its four side cells sit at cy=1. The cells directly below them are Left Arm Back, Front, Top and Bottom, and their top row is 100% shirt (64 of 64 texels). Linear filtering pulls that row into the Right Arm's hand-end edge.
   - The Left Arm's side cells have Right Leg cells below them (pants or shoe), so they get no cyan.
   - The arm Bottom faces are also flanked by all-shirt Top cells: on one side for the Right Arm, on both sides for the Left Arm (once through wrap-around).

### Rigs with no outfit
**They have the band too,** because it is in the base skin that every rig wears.
- It also shows on the first-person hand: `ViewModel.luau:51,299-304` paints the Right Arm through `CharacterSkin`.
- No still I found shows it on a rig with no outfit, because every camera there is above the hands:
  - `crouch-front-hub.jpg` (Slice 1, default look): too small and tinted to judge.
  - The bots in `w5-teams.jpg` all wear outfits.
- It stands out under outfits because the garment covers the cyan sleeve rows on the sides, leaving cyan only at the hand end.
- To see it on a bare rig: a jump or raised-arm pose with the camera below the hand, or by orbiting the Locker preview.

### Fix and owner
1. **Smallest correct fix: a code change (luau-scripter, then luau-reviewer).** Paint no Skin Texture on the arm Bottoms. The bare part there already has the look's skin tone (`Fallback.Arms`), so the hand end becomes flat skin. This also removes the bleed onto the Bottom face's own edges.
   - Applies to every kind of rig: players, bots, NPCs, statues, the Locker/RigPreview copies and the first-person arm.
   - It needs no upload and so no Aiden gate.
   - It breaks no check: WardrobeProbe counts only Torso Textures (`WardrobeProbe.luau:1528`).

   Current code, `SkinLayout.luau:52-58`:
   ```lua
   -- Faces nobody sees get no Texture (31 skin Textures per rig).
   SkinLayout.Hidden = {
   	Head = { Bottom = true },
   	Torso = { Top = true, Bottom = true },
   	["Right Leg"] = { Top = true },
   	["Left Leg"] = { Top = true },
   } :: { [string]: { [string]: boolean } }
   ```
   Replacement:
   ```lua
   -- Faces that get no Skin Texture (29 per rig): faces nobody sees, and the arms' hand ends, whose pack cell carries
   -- the short-sleeve shirt rows (R2-S10-HANDEND); the bare part there shows the look's Fallback.Arms skin tone.
   SkinLayout.Hidden = {
   	Head = { Bottom = true },
   	Torso = { Top = true, Bottom = true },
   	["Right Arm"] = { Bottom = true },
   	["Left Arm"] = { Bottom = true },
   	["Right Leg"] = { Top = true },
   	["Left Leg"] = { Top = true },
   } :: { [string]: { [string]: boolean } }
   ```
   The preview set `make_skins.py:59` `HIDDEN` can take the same two entries.

2. **Root art fix (optional; it keeps the skin texture on the hand end).**
   - **Owner:** experience-designer runs it. The re-upload is Aiden's gate.
   - **Code:** in `make_skins.py`, after line 99 and before line 144:
     ```python
     for p in ('RightArm', 'LeftArm'):
         cx, cy = cell_xy(p, '-Z')
         cell = ART[cy * 16:(cy + 1) * 16, cx * 16:(cx + 1) * 16]
         cell[0:5] = cell[5:10]  # hand end: skin only
     ```
   - **Running it:** use a scratch `--icons` folder, because the script also rewrites `atlas-v3` and `icons-v3.json`. Check that only the six `upload/Skin_*.png` files change.
   - **After the upload:** swap the Decal ids in `ReplicatedStorage.Assets.Character.Skins.*` (`apply-character-assets.luau:15` and on; `uploaded-fidelity.json`), and add the new ids to the C3 allow-list.

3. **Right Arm hand-edge line (LOW, optional; luau-scripter).** Inset Skin crops by half an art pixel so filtering never reads the neighbouring cell. That keeps edges clean up to the third mipmap level (where the 512 px atlas is drawn at 128 px).
   ```lua
   function SkinLayout.Crop(region: Region, faceSize: Vector2, insetPixels: number?): Crop
   	local inset = (insetPixels or 0) / 16
   	local span = 1 - 2 * inset
   	local tileU = faceSize.X * region.nx / span
   	local tileV = faceSize.Y * region.ny / span
   	return {
   		StudsPerTileU = tileU,
   		StudsPerTileV = tileV,
   		OffsetStudsU = (region.cx + inset) * tileU / region.nx,
   		OffsetStudsV = (region.cy + inset) * tileV / region.ny,
   	}
   end
   ```
   - Call it from `CharacterSkin.luau:159` with `if kind == "Skin" then 0.5 else nil`.
   - Cost: every skin face shows 15/16 of its cell (each edge pixel is half as wide).

### Live impact
**The defect is live now.** The skin ids have been unchanged since fidelity build 1 (commit `a37da8bf`; Skin_Default is `76983647211249`), so live players have it with no outfits involved. Slice 10 did not cause it; outfits only make it easier to see.
- **Any fix changes live on the next publish.** `SkinLayout` and `CharacterSkin` are shared client code that `Theme.KitArt` does not switch, so fixes 1 and 3 change every live rig once published. Fix 2 changes live through the swapped carrier ids.
- **Keeping it Studio-only** until K3b would mean deliberately wrapping the new `Hidden` entries in `Theme.KitArt.Enabled`. Since the bug already exists live, I would ship it ungated in the next release. That is the Game Master's call.

### Not confirmed
- Which edge of the Bottom face the band falls on (front or back). The `make_skins` orientation for Bottom faces was assumed, and the debug-rig check views only from above.
- That the place's carrier Decals still hold these exact ids. I took them from the repo json and luau files, not from Studio.

**To confirm in Studio:** with fix 1 applied, raise the arm of a default rig with no outfit and of an outfitted rig, view from below, and read `CharacterSkin.Count` (it should be 29 with no outfit).

---
Filed verbatim by the Game Master, 2026-11-14 (the reviewer has no report path for this read-only run). Game Master checks: build_pack.py 346-351 and make_skins.py 17-18, 53, 59 read and match; MetaConfig 2019-2024 Tone values equal the atlas SKIN colours (Skin_Default #C69680); every Skin Texture is painted at runtime by CharacterSkin.paintLayer through SkinLayout.IsHidden, and no check pins 31. Decision: fix 1, ungated (it fixes a live defect).
