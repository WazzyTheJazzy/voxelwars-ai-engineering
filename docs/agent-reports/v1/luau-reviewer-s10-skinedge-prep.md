=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, Slice 10 (R2-S10-SKINEDGE), offline review of a PREPARED change (nothing applied)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s10-skinedge-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s10-handend.md (fix 3 is this change; fix 1 is live in Studio and the mirror)
Task: review the half-art-pixel crop inset (SkinLayout, MetaConfig, CharacterSkin variant A or B) and the C81 fix (TrainingHarness) before the Game Master applies them.
Scope: FOCUSED. I read these in full: new SkinLayout (174 lines) and variant B CharacterSkin (454 lines). I also diffed both variants against src-mirror and read the changed ranges with their context: MetaConfig's Character table (lines 374-412); TrainingHarness header 1-60, constants 140-160 and all of C81 (2802-2865); ViewModel 1-80 and 240-330; TrainingProbe 880-950. 9 integration points checked. Out of scope: everything outside the change set and its consumers.
Completeness: SkinLayout and CharacterSkin (A and B) were read to the last line. MetaConfig (3412 lines) and TrainingHarness (4833 lines) were reviewed by range only. That is enough because I replayed every multi_edit list on orig/: each old_string is unique when its turn comes, the results equal new/ byte for byte (bytes and djb2 match summary.json), and orig/ equals src-mirror (cmp).
Play session: none. get_studio_state shows Edit only; my Edit reads were all read-only.

FOREMAN FINDINGS: none received: gate not run yet this cycle on the applied change. The real mirror has none, and the scripter's scratch preview reported PASS. My own checks on the prepared files, using the game's configs from T-Interactive/games/voxelwars, are both clean:
- StyLua 2.5.2 --check passes on SkinLayout, MetaConfig, CharacterSkin (B) and TrainingHarness.
- Selene: 0 errors and 0 warnings on SkinLayout, CharacterSkin (B) and TrainingHarness.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: C81 no longer proves the first-person arm is painted at all
Location: ServerStorage.VoxelTest.TrainingHarness:2843-2852 (prepared new/TrainingHarness.luau); StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe:922-929   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/TrainingProbe.luau:922)
Expected: when there is no fist reading, the check can still tell two cases apart: a correctly bare hand end, and an arm that is missing or has no skin at all.   Actual: fistFirstV is nil for both "Bottom hidden" and "no ViewModel arm or no Textures". With the Hidden entry present, both now pass. Before HANDEND fix 1, the second case failed.
Impact: Studio only. If CharacterSkin.Apply or cropArm stopped painting the first-person arm, C81 would not notice. Nothing changes for players.
Fix: luau-scripter, at the next touch of TrainingProbe and TrainingHarness, both in the same build. Do not hold this change for it. Have the probe report the arm's Texture count, and have C81 fail when it is 0.
Current code (TrainingProbe:922-929):
```lua
	local hand = workspace.CurrentCamera:FindFirstChild("ViewModel")
	local arm = hand and hand:FindFirstChild("Right Arm")
	for _, child in if arm then arm:GetChildren() else {} do
		if child:IsA("Texture") and child.Face == Enum.NormalId.Bottom then
			out.fistFirstV = child.OffsetStudsV / child.StudsPerTileV
		end
	end
	return out
```
Replacement code (TrainingProbe, paste as-is):
```lua
	local hand = workspace.CurrentCamera:FindFirstChild("ViewModel")
	local arm = hand and hand:FindFirstChild("Right Arm")
	local armTextures = 0
	for _, child in if arm then arm:GetChildren() else {} do
		if child:IsA("Texture") then
			armTextures += 1
			if child.Face == Enum.NormalId.Bottom then
				out.fistFirstV = child.OffsetStudsV / child.StudsPerTileV
			end
		end
	end
	out.armTextures = armTextures
	return out
```
Current code (prepared TrainingHarness, C81):
```lua
		local fistV = client.fistFirstV
		if fistV == nil then
			if not SkinLayout.IsHidden("Right Arm", Enum.NormalId.Bottom) then
				table.insert(fails, "the fist has no skin Texture")
			end
		elseif fistV < FIST_SKIN_FROM then
			table.insert(fails, string.format("the fist shows sleeve: %.3f", fistV))
		end
```
Replacement code (TrainingHarness, paste as-is):
```lua
		local fistV = client.fistFirstV
		if (client.armTextures or 0) == 0 then
			table.insert(fails, "the first-person arm has no skin Texture")
		elseif fistV == nil then
			if not SkinLayout.IsHidden("Right Arm", Enum.NormalId.Bottom) then
				table.insert(fails, "the fist has no skin Texture")
			end
		elseif fistV < FIST_SKIN_FROM then
			table.insert(fails, string.format("the fist shows sleeve: %.3f", fistV))
		end
```

#2 [LOW]: ViewModel.cropArm's Bottom branch is dormant and does not say so (scripter issue #3, agreed)
Location: StarterPlayer.StarterPlayerScripts.Controllers.ViewModel:276-287   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/ViewModel.luau:279)
Expected: a reader can see that the branch does not run.   Actual: SkinLayout.Hidden gives the arm's Bottom no Texture, so the branch never runs.
Impact: none for players. Keep the branch: with the inset it stays inside the cell (U 1.25-14.75 and V 6.125-14.75 art px; fistFirstV would be 0.297852, above 0.289063). It becomes the right code again if the Hidden entry is removed after the art fix.
Fix: luau-scripter, at the next ViewModel edit. Above line 279, add `-- Dormant while SkinLayout.Hidden keeps the arm's hand end bare (R2-S10-HANDEND); runs again if that entry goes.`

#3 [LOW]: the check-skin-debug.luau header no longer matches SkinLayout exactly (scripter issue #4, agreed; with variant B it applies to every layer)
Location: T-Interactive/games/voxelwars/art/skins/check-skin-debug.luau:2-3 (a repo tool, not a place script)
Expected: the header describes the crop accurately.   Actual: "cropped exactly as SkinLayout will" is now true only of SkinLayout without its inset. The debug rig should keep exact cells: its proof is about orientation and cell choice, and an inset would trim its 1-px corner marks.
Impact: none.
Fix: experience-designer, at its next edit. Append "(SkinLayout without its crop inset)" to that header line.

VARIANT DECISION: B (alt-all-layers/new/CharacterSkin.luau, applied with alt-all-layers/edits/CharacterSkin.json). This PASS covers variant B only. Applying variant A would be a MEDIUM.
- **Issue #1 is real, and its numbers check out against the art.** I decoded art/skins/art with my own decoder; the code is at the scratchpad path at the end of this report.
  - The Head-front cell of Skin_Default has baked eyes at rows 8-9: white at x 2-3 and 12-13, and the purple iris #4b3b9b at x 4-5 and 10-11. Every Eyes overlay uses exactly the same footprint.
  - Under A, a skin feature at art px a moves (a-8)/15 art px against the overlays. At the outer eye edges (a = 2 and 14) that is 0.400 art px: the eye white looks wider on the outer side. At the eyes' lower edge (a = 10) it is 0.133 art px: a purple sliver of the baked iris shows under a chosen amber, green, grey, hazel or brown iris.
  - On the 1.5-stud head that is 0.0375 and 0.0125 studs, which is visible in the Locker close-up.
  - Hair exposes nothing under A. Every baked-hair edge (rows 0-3, sideburns at columns 0-1 and 14-15 down to row 5) sits on the outer side of the centre, so it shrinks under the overlay.
- **B keeps every layer registered exactly.**
  - Every kind's cell is 16 art px: Skin 128x128 over 8x8, Hair 96x16 over 6x1, Eyes 16x16, TeamBand 16x16.
  - The inset is applied in fractions of a cell (inset / CellPixels), so the upload scale does not matter (Skin and Hair 4x, Eyes 8x, TeamBand 32x). The same affine map lands on every layer.
- **B also removes overlay bleed that A leaves in place.** Roblox Textures repeat, so a whole-strip V span wraps.
  - All 7 hairs: the Hair Front cell's transparent bottom row reads wrap-around hair on 12-16 of 16 columns. That is a faint line at the chin.
  - 5 of 7 hairs: the Front cell's side columns read 4-10 rows of the neighbouring strip cells.
  - The Right cell's right edge reads 8-12 rows.
  - B gives each of these at least 2 texels of margin at mip 0 (scratchpad hairbleed.py).
- **No downside of B was found.**
  - Band: TeamBand's opaque rows 4-10 run the full width, so wrapping in U joins band to band and its top and bottom rows are transparent. No tiling and no seam either way; B only keeps it aligned with the torso skin.
  - Eyes (1x1): its edge rows and columns are transparent, so it is unaffected by wrapping.
  - Hair continuity across the Head's side faces: every face, skin and overlay alike, loses the same outer half pixel, so the colours that meet at a cube edge are the same edge pixels as today.
  - No check reads overlay crop values.
- **Naming.** In B, `SKIN_CROP_INSET` and `SkinCropInsetPixels` cover every CharacterSkin layer. "Skin" reads as the module, and the B comments say "every layer", so this is acceptable.

KID SAFETY:
- Paid grants: no purchase code in this change set (no MarketplaceService, no remote).
- ProcessReceipt count: not touched by this change. Nothing here adds or edits a ProcessReceipt assignment.
- PolicyService: not applicable. No paid random items or trading in this change.
- Free text between players: none. No TextBox, no text path.
- Client-supplied amount/reward/position/outcome: none. No handler or remote is added or changed. CharacterSkin is display-only client code driven by server-set attributes.

VERIFIED CORRECT:
- Security: no remote, handler, DataStore, product or asset id is touched (R1-R3, E1-E5, C1-C3 n/a). The client change is purely visual; the server only sets attributes, as before.
- Data: no saved-data change. The schema module is untouched.
- Memory and lifecycle: no new connections, tables or instances. The Texture count per rig is unchanged (29 with no outfit), so CharacterSkin.Count and WardrobeProbe's counts by name, ZIndex and face hold. paint() still clears VW_Skin before repainting, so Apply'd clones (RigPreview:126/163/293, WardrobeStage:488/499/504, MetaUI:969, ViewModel:304) get the new crop. Clones of painted rigs copy Textures that the new code made.
- Cross-system:
  - Q1, SkinLayout.Crop:
    - Formula: span = 1 - 2*inset/16, tile = faceSize*n/span, offset = (c + inset/16)*tile/n. At p = 0 it samples (c + e)/n and at p = W it samples (c + 1 - e)/n, which I derived from the existing rule "Roblox samples at (position + offset) / tile".
    - Signs: they match today's no-inset terms (offset = c*W when e = 0). The inset is symmetric, so it is right whichever way U or V runs on a face.
    - Early return: `not (inset > 0 and inset*2 < CellPixels)` catches nil, 0, negatives, NaN, +inf and inset >= 8, and returns the old four expressions verbatim. So nil or 0 is bit-identical to today: I checked 29 of 29 visible skin faces, and the scripter checked 36 of 36 in Studio Luau.
    - Floats: span 15/16 is exact and 1/32 is exact. Stored as float32, every face of every kind shows art px 0.499995-15.5 of its cell (scratchpad crop.py). span > 0 is guaranteed on the inset path.
    - CellPixels = 16 holds for every Grids entry; atlas sizes are measured in the VARIANT DECISION block.
  - Q3, first-person arm (ViewModel.cropArm): the side branch's *1.05 keeps the start of V. The numbers are confirmed: Front (7,1) goes from U 0-16, V 0-15.238 today to U 0.5-15.5, V 0.5-14.786 after. The shoulder edge is 0.5 px in and the hand end 1.214 px in, both inside the cell. The hand-end rows of the side cells are skin (rows 5-15), so no feature is lost.
  - Q4, C81: the regression is real. SkinLayout.Hidden has Right Arm Bottom, so CharacterSkin paints no Bottom Texture on the ViewModel "Right Arm". TrainingProbe:925-926 then leaves fistFirstV nil, and `(nil or 0) < 0.289063` fails with "the fist shows sleeve: 0.000". The fix is correct:
    - It requires `Shared:WaitForChild("SkinLayout")` with the `Shared` already resolved at line 39 and used for five other requires.
    - SkinLayout has no requires of its own and uses only Enum, so it is safe on the server.
    - TrainingHarness is required at runtime only, by MetaHarness:4156, which asserts RunService:IsStudio() at :219. Shared is a static folder, so nothing loads before it.
    - There is no other `SkinLayout` local in the file. The weakness is issue #1.
  - Q5, consumers: Studio script_grep on "OffsetStuds" and "SkinLayout" agrees with the mirror. The only readers or writers of skin crop values are:
    - CharacterSkin.paintLayer (the only Crop caller);
    - ViewModel.cropArm;
    - TrainingProbe:926.
    `Instance.new("Texture")` appears only in CharacterSkin and BlockCube. The other Texture readers are all blocks, chests or arena faces: MetaHarness 1330/1341/1368/1402/2097, TrainingHarness 2995/3060, TrainingProbe 819, SkyWars 97 and ArenaDecor 504-546. No rig paints Skin Textures outside CharacterSkin, and no UI crops a skin atlas with ImageRect.
  - Config: `Meta.Character.SkinCropInsetPixels = 0.5` sits inside `Character = {` (MetaConfig:374-412), and Config.luau:805 maps `Meta = require(MetaConfig)`. Every apply order is fail-safe: a missing key gives a nil inset, which is the exact crop, and the old Crop ignores a third argument.
- Starting state:
  - Studio re-hashed by me just now. All bytes and djb2 values equal the scripter's table and the mirror:
    - SkinLayout 5587 / 385025030
    - MetaConfig 115960 / 1325207721
    - CharacterSkin 15312 / 1246779321
    - TrainingHarness 159243 / 2799381622
    - ViewModel 22181 / 3292014695
    - TrainingProbe 93630 / 2282731930
  - Edit lists: each has at most 2 edits with unique old_strings. Replayed on orig/, they reproduce new/ and alt-all-layers/new/ exactly: A 15568 / 230669273, B 15582 / 596731870.
- Conventions: `--!strict` on line 1 of every new Source. The tunable lives in MetaConfig and the 16 is `SkinLayout.CellPixels`, so there are no magic numbers. The types are right: `insetPixels: number?`, and in A `number?` passes through. LF endings; StyLua and Selene are clean.
- Q6, live impact (every rig changes on the next publish; safe):
  - **Intended:**
    - The cell-edge hairlines on skin faces go, including the Right Arm hand edge.
    - With B, the hair overlays' wrap and bleed lines at the chin and face sides go too.
  - **Also visible:**
    - Every face's art is scaled by 16/15 about its centre. The outer ring of art pixels is drawn half as wide (1/30 of the face instead of 1/16), and inner features spread outward by up to 0.47 art px.
    - Concretely, the fringe (rows 0-3) covers 23.3% of the head front instead of 25%. The eyes' outer edges sit 0.4 art px further out and the mouth 0.27 px lower. With B the overlays move with the skin, so the face reads the same, very slightly zoomed.
    - The first-person arm's hand end on the side faces stops at 14.786 instead of 15.238, which is skin only.
  - **Not blurred:**
    - The uploads are exact nearest-neighbour copies (4x, 8x or 32x), so art-pixel edges stay on texel boundaries and the filter width is unchanged.
    - The mip choice moves by log2(16/15), about 0.09 of a level.
  - **No other change:** counts, instances, fallback colours, statues, NPCs and bots behave the same.
  - **Rollback:** `SkinCropInsetPixels = 0` restores today's numbers bit for bit, without touching code.
- Not confirmed (needs a play session; roblox-playtester or computer-player):
  - Arms raised and viewed from below on a bare rig and on a Knight-outfit rig: no edge line, and CharacterSkin.Count is 29.
  - The Head front with Amber and Green eyes in the Locker preview: no purple sliver, and the hair shows no chin line.
  - The first-person arm.
  - A C81 run, which should now pass.
  - Anisotropic filtering at grazing angles can take samples past the 2-texel margin, and mip 3 and above keeps 0.25 texel. A faint line may remain far away or edge-on. Only the in-play look proves the fix.

WAITING ON AIDEN:
- None

FIX ORDER: apply the set in this order, one multi_edit per script: edits/MetaConfig.json, then edits/SkinLayout.json, then alt-all-layers/edits/CharacterSkin.json (variant B), then edits/TrainingHarness.json (independent; Studio only). Every intermediate state is fail-safe, which matters because Aiden publishes on sight. After each write, read back the bytes and djb2 against summary.json (CharacterSkin B: 15582 / 596731870). Then re-mirror and run mirror-gate. Issues #1-#3 are LOW and go to the next touch of those files.

VERDICT: PASS
