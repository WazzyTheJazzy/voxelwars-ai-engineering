<!-- Filed by the Game Master from luau-reviewer's read-only, offline diagnosis (hand-back), 2026-11-13. Condensed; numbers verbatim. -->
# Slice 10: the cyan strip at the outfit torso sides (W stills part 2, issue #1)

## Cause (inferred, to be confirmed by one Studio test)
Placement, rig sizes and garment geometry are all correct. The cyan is the client's skin Texture: CharacterSkin paints a Texture "VW_Skin" on every body face except SkinLayout.Hidden (SkinLayout.luau:53-58: only Torso Top/Bottom, Head Bottom, Leg Tops), so torso sides, limb inner faces and arm tops carry the default shirt/trouser texture (CharacterSkin.luau:114-135). W1 garments are deliberately thin on faces that slide past another part (make_wear.py:2297-2298, :2304): 0.003-0.010 studs proud of the body. A Roblox Texture draws with a depth offset larger than that, so the body texture wins on those faces. The Blender board used a material on the body mesh (exact depth), and the art's coverage check (110 exact-depth renders per outfit, 0 bad torso px) passes.

## Numbers (rig space; Scout; Tank and Knight the same within 0.006)
- Body: Torso x[-0.75,0.75] y[2.25,4.50] z[-0.375,0.375]; Right Arm x[0.75,1.50]; Right Leg x[0,0.75] y[0,2.25].
- Outfit Torso worn: x[-0.758,0.753] y[2.238,4.510] z[-0.462,0.445]: right side +0.003, left +0.008, top +0.010, bottom +0.012, back +0.020, front +0.022.
- ArmR: inner +0.006, top +0.010, outer/front/back +0.016. LegR: inner +0.006 to +0.008, outer/front/back +0.018.
- Every face clearing 0.016 or more draws clean; every face at 0.003-0.012 shows the body texture.
- Ruled out: torso box short (1.511 wraps 1.5), placement error (world/46 rows exact, Wear welds exact), live rig different from the art rig (no skin inflation, no overlay parts).

## Fix (smallest correct; luau-scripter; no art redo, no re-upload, no world/46 re-run)
- SkinLayout: HiddenUnderOutfit = { Torso: Front/Back/Left/Right; Right Arm: Left/Top; Left Arm: Right/Top; Right Leg and Left Leg: Front/Back/Left/Right/Bottom } and IsHiddenUnderOutfit(partName, face).
- CharacterSkin: outfitParts(model) = the KitPart values under Cosmetic_Outfit; paintLayer skips those faces for the Skin and Band layers; track's onChild also repaints when the Outfit child changes.
- WardrobeStage.luau:498: re-apply CharacterSkin after an Outfit change on the room clone, as after Head.
- Must be gated behind Theme.KitArt.Enabled (live keeps today's branches), like KitHidesHair.
- Residual: a line of 0.01 stud or less may remain along each sleeve's front and back inner edge (the hand texture must stay).
- Not recommended: thickening the thin sides in art (overlaps at sleeves and crotch, fails the art's clip check, needs a D4 redo of 8 images) or inflating parts in Wear.
- Optional LOW art item: the torso's right side is +0.003 in all 8 outfits (manifest Torso centre x -0.0025), below make_wear's own 0.005 floor; symmetric needs a re-upload; not required.

## Confirming test (Studio, play, Client)
With an outfit on the local character, set Transparency 1 on the Torso's VW_Skin Textures for faces Left/Right/Back and capture a rear three-quarter: garment colour = confirmed; plain torso colour = the garment really is behind the body (then compare MeshPart Size vs MeshSize and the CFrame against 46:547-548).

Evidence files: scratchpad/outfit-gap/probe_fbx.py, fbx-probe.json, walk-crop.png, tank-back-crop2.png, stretch-crop.png.
