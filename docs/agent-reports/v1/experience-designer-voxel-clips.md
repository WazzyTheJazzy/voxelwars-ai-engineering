=== EXPERIENCE REPORT ===
Run: VoxelWars one-shot, round voxel3d, slice 1, first clips (game root T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704), read-only: scripts and vault numbers. No writes and no play session of mine. A later check found Studio in Play mode, from someone else's session.
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-voxel-clips.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md
Mode: build

SUMMARY: All 15 character clips and all 4 chest clips are authored, exported and checked on strips, and the existing 20 clips are unchanged. Nothing is installed or seen in the game yet, so I judged poses and spacing from stills, not how it feels at speed. One decision is yours: the stagger at the end of Cut_LidHeave gets only about 0.2 s on screen (issue #1).

SPEC: none

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none (this run makes clip data)
- Mobile check: not applicable   Console clean: not applicable, nothing ran in Studio
- Script Source: none edited.

FILES FOR THE SCRIPTER:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\AnimationData.luau (ReplicatedStorage.Shared.AnimationData, Version 1f5b66f2e61d, 35 clips, 181 KB, 7,216 lines: write it in chunks)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\PropClipData.luau (ReplicatedStorage.Shared.PropClipData, Version 58fcc8e9bbab, 4 clips, 52 KB, 2,017 lines)
Both are StyLua-clean with the game's config, and Selene reports 0 errors.

STRIPS (under art/anim/):
- strip-cut.png: the first three rows stand in the vault's real staging, with the real chest playing its real clip at the same storyboard time. Those rows use Cam_Medium's direction, widened to hold both the chest and the character.
- strip-class.png: each row starts with the card's own camera on the held first frame.
- strip-chest.png

HANDS IN Cut_HoldAloft (the rig faces the camera, feet at 0):
- Hand tips: 5.53 to 5.85 studs above the feet, mean 5.66.
- Forward of the body: 0.44 studs on average. The script's HandsForward 0.4 is fine.
- Apart: 3.3 studs. Head top: 5.89 at most.
- The arm reaches only 10 px (1.875 studs) from its shoulder pivot, so hands straight up stop at head-top height and press against the head. I used a slight V so they clear it.
- Item.HandsHeight: the script uses this number as the item's centre, so the head is what limits it, not the hands. A 3.2-stud-tall item needs at least 5.89 + 1.6 = 7.49. Keep 7.6: it clears the head by 0.11 and sits 0.15 to 0.47 above the hands as they bob.
- A flat item scaled to 3.2 across will float higher than that. If that looks wrong, use 5.9 + half the item's real height.

CHARACTER CLIPS:
| Clip | Seconds | Loop | Beats |
|---|---|---|---|
| Cut_WalkIn | 0.533 | no | two quick steps and a third to plant, rocks back on the stop, ends looking at the chest |
| Cut_Recoil | 0.6 | no | thrown up and away in 2 frames, arms up; lands wide; looks back by 0.3 s |
| Cut_LidHeave | 1.2 exactly | no | reach to 0.27 s; yanks peak at frames 11, 20, 29 = the RattleTick times; gathers at frame 34; blown back at frame 36 |
| Cut_HoldAloft | 1.6 | yes | V arms, chest out, chin up, a double bob |
| Cut_CheerSmall | 1.0 | yes | two fist pumps, the second with a hop |
| Cut_CheerBig | 0.9 | yes | crouch, launch 2 studs, arms in a V at the top, heavy landing that loads the next jump |
| Cut_Shrug | 1.1 | no | dip, arms out, head tilts, soft sigh down; arms down by 0.83 s |
| Class_Brawler | 1.4 | yes | guard, jab, jab, cross from the hips, slip |
| Class_Builder | 1.6 | yes | block held high on tiptoe, sets it, nods, bends for the next |
| Class_Miner | 1.4 | yes | arm cocked high, a heavy strike that jars the body, a lighter one |
| Class_Scout | 1.2 | yes | three strides on the spot, head scanning |
| Class_Knight | 1.6 | yes | shield across the chest, sword raised, gathers, lunging thrust |
| Class_Forager | 1.6 | yes | wide wind-up, two sweeps across at a trunk, wipes his brow |
| Class_Medic | 1.8 | yes | looks up from the wound, hands circle wrapping a bandage, two pats, nods |
| Class_Tank | 1.8 | yes | huge stance, stomp drops the whole body, two chest thumps |

How the motion is built: the feet are solved to planted targets and the hips drop to fit, so wide stances are really lower and feet do not slide. Head and arms lag a frame or two behind the torso. Each key has an ease with overshoot or spring, baked per frame. The existing 20 clips compare equal to the saved clips.json.

CHEST CLIPS (Body, Lid, Lock; dense Linear keys, so nothing relies on how CFrame:Lerp treats an overshoot):
| Clip | Seconds | Events | Beats |
|---|---|---|---|
| Chest_Drop | 0.7 | Land 0.35 | from +21 studs with stretch; squashes to 60% height on impact; bounces 1.05 studs; second hit at 0.56; the lid jumps 13 degrees and slaps shut; at rest by 0.70 |
| Chest_Rattle | 1.2 | RattleTick 0.3667, 0.6667, 0.9667 | lid strains 5, 9, 14 degrees and slams; rock 2.4, 3.8, 5.6 degrees; lock rattles 9, 15, 24 degrees; the last 0.18 s swells and shakes |
| Chest_Burst | 0.6 | LockPop 0, LidOpen 0.03 | lock flies off spinning, Scale 0 by 0.47; lid to 128, 106.5, 114, settles at 112 by 0.43; body squashes to 70% height, hops, settles |
| Chest_IdleBreath | 2.4, loop | none | Body only |

Chest_Rattle ends on the pose Chest_Burst starts from, to within under 1 degree of leftover rock. Nothing in any chest clip reads a rarity.

CHECKS RUN:
- The exported keys go through PropClips' sampling formula in Python: worst part-centre error 0.006 studs against the authored pose. This is my re-implementation, not the game's module.
- Lid contact, hand tip to the rim at rest: 0.02 to 0.47 studs on most frames; 0.81 and 0.69 at the third yank, where the rim itself has risen about 0.8.
- Blender re-export: the old 20 clips compared equal to the saved clips.json.

REGENERATE (from T-Interactive/games/voxelwars/, about 45 seconds in all):
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/author_clips.py --python tools/anim/export_clips.py
node tools/anim/clips_to_luau.mjs art/anim/clips.json > art/anim/AnimationData.luau
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/export_prop_clips.py
../../pipeline/vendor/stylua.exe --config-path stylua.toml art/anim/AnimationData.luau art/anim/PropClipData.luau
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/render_strips.py

CODE CHANGES:
- tools/anim/author_clips.py: pose-key system and the 15 clips added; old tables untouched.
- tools/anim/export_clips.py: a stricter key reducer for Cut_ and Class_ only. The old reducer checks one frame at a time, so it can erase a slow curve: the same method reduced Chest_IdleBreath to two identical keys before I replaced it in the chest exporter. The old clips keep it so they stay unchanged, and they may carry that flattening; I did not check them.
- tools/models/make_voxels.py: main() is now behind a __name__ guard so the chest can be imported. No output change intended; models not regenerated.
- New: tools/anim/export_prop_clips.py, tools/anim/render_strips.py, art/blender/vw_chest_clips.blend. art/blender/README.md has a short note.

STILL WEAK, IN MY HONEST OPINION:
- All of it needs seeing in motion. Strips show poses and spacing, not feel.
- Cut_HoldAloft's bob is gentle, as asked, and may read as nearly still at Cam_End's distance.
- Class_Medic's held frame reads as "hunched, hands low" more than "medic" until a prop arrives.
- Class_Builder's held frame has both hands beside the head; it will read better with a block in them.
- Class_Miner and Class_Knight both have one arm raised on the card; stance and the shield arm separate them, but they are the closest pair.

PRINCIPLES CHECK:
- 1 World first: PASS — the body and chest carry the moment; no panel is involved.
- 2 Show, don't tell: PASS — each class card names its job by pose before any motion, with the two soft ones noted above.
- 3 Every action answers back: PASS — the character reacts to the slam, each rattle and the burst; sounds hang off the events.
- 4 One clear goal: PASS — no goal UI touched.
- 5 The fair is alive: RISK — class loops depend on Icon3D's budget; unmeasured.
- 6 Players' words: PASS — no player-facing text.
- 7 Phone first: RISK — clip cost on a phone is unmeasured; AnimationData grew from 29 KB to 181 KB, all loaded on the client at start.
- 8 Calm, kind and honest: PASS — chest clips are identical for every rarity before and after the lid opens.
- 9 Test hooks never shape the UI: PASS — clip names and events only.

HANDOFF:
- none as a separate file: this run's prompt named no Handoff out. 19 clips, 0 open questions beyond the issues below.
- Shared.AnimationData <- art/anim/AnimationData.luau : replace the module | motion in data | sound none | fx none
- Shared.PropClipData <- art/anim/PropClipData.luau : replace the module | motion in data | sound via events | fx via events
- Theme Cutscene Item.HandsHeight <- keep 7.6 | HandsForward keep 0.4 (see above)
- Theme Cutscene Effects.Rattle and Burst fallback rows <- now unused while the clips load; ChestCutscene already reads event times from the data

ISSUES:
#1 [MEDIUM]: The stagger is on screen for about 0.2 s, then he stands idle through the reveal
Location: Controllers/AnimationPlayer advance(), the row made in publicRow; ChestCutscene rattleStart and lidOpen
Expected: blown back at the burst, then reacting while the item rises   Actual: from the code, Cut_LidHeave ends at 2.2, its row has no HoldLast, so it fades to Idle in 0.12 s and he idles from about 2.3 to 3.4. HoldLast would not fix it: the Action layer lets go after BowDrawSlack.
Impact: the biggest moment in the cutscene has a character standing still beside it
Fix: Game Master decides. My pick: I author a 1.2 s Cut_Stagger (recovers from the blow, watches the item rise), the name goes in contract section 5, and the scripter plays it in lidOpen. Without it, nothing breaks.

#2 [LOW]: He walks to the lid, because he cannot reach it from the anchor
Location: Cut_LidHeave, constants at the top of that clip in tools/anim/author_clips.py; Anchor_Character (6.5, 0, -0.8)
Expected: your brief: reach slightly forward and to the side   Actual: the anchor is 3.9 studs from the lid's corner and the arm is 1.875, so he steps about 2.2 studs and turns about 57 degrees to face it, front foot on the pedestal's lower step. From Cam_Medium he is in profile. The stagger lands him back over the anchor, so nothing slides when the clip hands over.
Impact: reads well on the strip, but it is more turn than the brief describes
Fix: none needed; if the anchor or chest moves, the grab, hips and feet points in that clip must move too (experience-designer)

#3 [LOW]: Two clips are cut short by the storyboard
Location: ChestCutscene land, rattleStart, finish
Expected: full length   Actual: Cut_Recoil plays only 0.35 s (0.65 to 1.0), Cut_Shrug 0.9 s of 1.1 before the cheer takes over
Impact: none: both were built for it. Recoil peaks by 0.07 s and has looked back by 0.3 s; Shrug has its arms down by 0.83 s
Fix: none

SECOND PASS (2026-11-03): Cut_Stagger, capes, helm and shovel, rendered atlas. Issue #1 above is resolved by Cut_Stagger.

IDS AND VERSIONS:
- AnimationData Version f63cefbae977 (36 clips, 193 KB, 7,664 lines). The old 20 clips still compare equal.
- New palette rbxassetid://109967565793613. PreloadAsync Success in Edit.
- Atlas rbxassetid://97374528959585. PreloadAsync Success in Edit.
- Both ids are in content/assets.json and art/uploaded-voxel.json. The local server is stopped. No script edited.

DO THIS FIRST: set Theme.Art.VoxelPalette to the new id before running world/41_file_models.luau. The chunk prefers Theme, and the old texture has grey where batch 4's colours live. It warns in its return line if Theme is stale. Batches 1-3 look the same on either id.

Cut_Stagger (1.2 s, no loop, a strip-cut.png row beside Chest_Burst):
- Still flying back, arms wheeling; plants the rear foot by 0.17 s; front foot down at 0.27 s; rocks forward over his feet at 0.37 s; steadies by 0.5 s.
- From there his head climbs and comes round as the item arcs overhead, and his arms lift to meet it.
- Pose gaps: Cut_LidHeave's end to this clip's start, largest joint 0.6 degrees, no position gap. This clip's end to Cut_HoldAloft's start, largest joint 1.5 degrees, no position gap. A 0.12 s fade will not show.
- Yaw unwinds to 0 by the end, so the script's RigTurn at ItemLand starts from the anchor's facing.

BATCH 4 (art/models/batch-4.fbx, 9 meshes, 8,272 tris; art/models/contact-sheet-4.png):
| Mesh | Tris | Character |
|---|---|---|
| CapeMesh_Red | 952 | folds, deep hem, gold collar |
| CapeMesh_Autumn | 952 | amber and rust leaves, amber hem |
| CapeMesh_Knight | 952 | steel hem and riveted collar, a white cross down the back |
| CapeMesh_Emerald | 952 | staggered scales, gold band, a pale gem at the collar |
| CapeMesh_Phoenix | 952 | fire climbing in tongues, pale at the hem to dark red at the shoulders, feather lines |
| CapeMesh_Starfall | 952 | navy, scattered stars, a shooting star, violet hem |
| CapeMesh_Starter | 952 | amber, pale band, pink gem clasp |
| Head_KnightHelm | 1,052 | domed great helm, raised brass brow and nose guard, dark eye slit, red crest. Same size and centre as before |
| Item_DiamondShovel | 556 | spade with shoulders, a dished blade, a steel neck and a T-grip. Now 3.2 x 3.2 x 0.4 studs (was 2.2 x 2.6 x 0.4) |
- Capes use each row's Color from MetaConfig as the main colour, and Cape_Voxel's size [1.875, 3, 0.375] and centre [0, 0, 0.0938]. Their outside is the back, so sheets and icons show that side.
- Head_KnightHelm and Item_DiamondShovel left batches 3 and 2, so a re-import of those batches cannot bring the old ones back. Filing should replace them from batch 4. The chunk's logic for that is unchanged and has not been run on batch 4.
- world/41_file_models.luau is regenerated with all 94 rows and your half-turn and ToObjectSpace edits intact. Selene: 0 parse errors. I added only the stale-Theme warning. Not run, as you asked.

PALETTE IS APPEND-ONLY, CHECKED THREE WAYS:
- 741 cells now: the 662 uploaded plus 79 new after them, 283 free. art/models/frozen.json holds the table.
- Pixels: every one of the 662 old cells compares identical to the uploaded file, RGBA, in Blender and again in PIL. The uploaded file is kept as art/models/voxel_palette_v1.png.
- UVs: batches 1-3 re-imported from the new FBX files against the ones you imported: 85 meshes, 654,840 UV values, 0 differ, worst difference 0.0; vertices and polygons the same too.
- make_voxels.py now runs the pixel check and a per-mesh digest on every run, and stops if either differs. A new colour adds a cell and needs another upload.

ATLAS (art/icons/atlas-v4.png, 1024 x 512, 64 px cells, IconRects' positions; art/icons/atlas-v4-proof.png; art/icons/icons-v4.json records each cell's source):
- 123 cells: 72 model, 28 rig, 23 kept.
- Rig cells use the existing rig in the game's own skin, hair and eye art, through the same camera. Skin is a bust, Hair a head, Eyes a closer head. Class is the upper body on the first frame of its Class_ clip, with the class chest band, as RigPreview dresses it.
- Kept, byte-identical to v3: the 20 keys with Theme.Icons rows (Gold, Gems, Xp, Goal, Classes, Locker, Upgrades, Index, Shop, Crates, Play, Lock, Heart, Armor, Crate_Wood, Crate_Gem, 4 Pack_), and 3 particle sprites with no model (Glow, Fx_Leaf, Fx_Confetti).
- Your call at the swap: Theme.IconResample.Atlas is Pixelated, which suits pixel art and will make these smooth renders blocky when scaled up. I expect Default to look better; not seen in-game.

REGENERATE (from T-Interactive/games/voxelwars/), after the clip commands above:
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_voxels.py
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_atlas.py
python tools/models/atlas_proof.py

STILL WEAK, SECOND PASS:
- Cut_Stagger's middle (about 0.3 to 0.5 s) is plain standing on the strip. It is brief, and the crane shot is the focus then, but judge it in motion.
- CapeMesh_Knight's cross breaks across the folds, so it reads less cleanly than the others.
- Item_DiamondShovel's T-grip looks more like a bent end at icon size; the blade reads well.
- At 64 px Item_GoldenApple's highlight reads as a pale scribble. That mesh is frozen, so fixing it means another batch 4 entry; say if you want it.
- The atlas cells have only been looked at on the proof sheet, not in the game's UI.

HELM, THIRD PASS (Head_KnightHelm was reading as a chicken):
- art/models/batch-5.fbx: this one mesh, 1,292 tris. art/models/contact-sheet-5.png shows it from the front, three-quarter, back and side, and on the rig.
- The design: a flat-topped bucket of dark steel with one bright cross of straps on its face. A horizontal eye slit runs along the cross's arm, with the straps above and below it. There are two breath holes in each cheek, and riveted bands go round the bucket. No crest, no plume, no dome, no brass, and nothing warm-coloured.
- Does it still read as a chicken? No. Rendered front and three-quarter, I read it as a crusader's great helm. The old 64 px cell, side by side with the new one from the same camera, really was a chicken: white body, red comb, yellow beak. The new one has none of those.
- Weak spots:
  - It is square-sided, not a true barrel. Cutting the corners back by two made the top a plus shape and let the head poke through when lowered.
  - At 32 px it is a grey box with a pale cross. That still doesn't read as a chicken, but the slit and rivets are gone at that size.
- Same size and centre: re-imported, its dimensions are 1.875 x 1.875 x 2.0625 and its bounds match the batch 4 mesh exactly. Same facing. Its row in world/41_file_models.luau is now batch = 5.
- Palette unchanged: 741 cells, 0 new, id still 109967565793613, and voxel_palette.png is byte-identical to the file before this pass. The helm uses 6 existing cells.
- Imported meshes unchanged: batches 1-3 against the FBX files you imported first, and batch 4 against your batch 4 import. 93 meshes, 698,160 UV values, 0 differ, worst difference 0.0; vertices and polygons the same. The only change is that Head_KnightHelm left batch 4.
- Atlas: the Cos_Head_KnightHelm cell changed, so I uploaded it. New id 127599674769680 replaces 97374528959585, and PreloadAsync in Edit returned Success. A pixel diff of the old and new files stays inside that one cell (x 199-248, y 261-316). art/icons/atlas-v4-proof.png, art/uploaded-voxel.json and content/assets.json are updated.
- Not run: the importer and the filing chunk. Studio still holds the chicken mesh (Assets.Models.Head_KnightHelm, mesh 73070711355275). IconRects.Atlas is still the v3 atlas 77323326422392, so it needs the new id.
- Selene on world/41_file_models.luau: 0 parse errors. Its 1 error is the place guard's one-argument assert on line 6, which is fine.

WORN HATS ARE A SEPARATE MODEL (read from source, not seen in play):
- This mesh does not change what a player wears. It reaches the chest cutscene (ChestCutscene's itemTemplate looks in Assets.Models) and the atlas cell comes from it. CosmeticService clones ServerStorage.Cosmetics.Head.Head_KnightHelm, a saved UnionOperation. world-builder-fidelity.md describes it as "crest and visor". I have not rendered it, but it may have the same problem.
- CosmeticService line 118 reads AttachOffset from the Handle, and the saved hats keep that attribute on the Model. So all 5 hats fall back to Meta.Cosmetics.HeadOffset (0, 0.85, 0). The saved offsets are not used, which also makes the line in my models report about the saved AttachOffset fitting wrong in practice.
- On contact-sheet-5.png the mesh at that offset covers the eyes and leaves the nose, mouth and chin showing, with a few eye pixels just under the rim. Lowered over the head, at Handle offset about (0, 0.1875, -0.09375), it encloses the head with no skin showing, and that is the strongest read. Both were checked with the default skin only.

YOUR CALL, not done (you asked to keep size, centre and facing, and I don't touch cosmetic templates or scripts):
1. Wear this mesh: its size and centre match the saved Handle by design, so it can replace the union as Handle.
2. Set AttachOffset on that Handle to CFrame.new(0, 0.1875, -0.09375) * CFrame.Angles(0, math.pi, 0). The half-turn is required: the mesh's own front is +Z (the filing chunk turns it to face -Z), and CosmeticService sets the Handle to the head's CFrame times the offset, so without it, or on the HeadOffset fallback, the face points backwards. The value is worked out from the rig numbers, not tried in-game.
3. Fixing the attribute lookup in CosmeticService would move all 5 hats to their saved offsets at once. Those put the helm on top of the head, so look at them before changing it.

REGENERATE, in addition to the commands above:
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/render_batch5_sheet.py
VW_ATLAS_ONLY=Cos_Head_KnightHelm "C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_atlas.py

WAITING ON AIDEN:
- None (he judges the feel at the slice gate, in his hands)

READY FOR REVIEW
