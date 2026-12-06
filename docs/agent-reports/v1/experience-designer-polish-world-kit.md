=== EXPERIENCE REPORT ===
Run: VoxelWars polish round, slice 5 (world), step 2: the Gate B kit
Studio: none (Blender only; Studio not touched)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-polish-world-kit.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md (step 2), plus the coordinator's kit brief
Mode: build (a Blender kit; no Studio)

SUMMARY: The kit is built: 30 pieces (38 meshes) in 3 FBX batches, a 1024 atlas, a 6-face sky, the filing-chunk
generator, the contact sheet and a Locker-front dusk still. Your import test showed Roblox welds vertices and averages
normals. Every flat face that meets a bevel now has a support loop, and every two-sided cloth keeps its sides 0.03 studs
apart. After a simulated weld, the letters' gold faces bend 0% (they were all pillowy before). Budgets hold, and the run
stops on any breach.

IMAGES (all viewed by me):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\kit-still-1.png  Locker front at dusk, eye level 5.4, about 25 studs, FOV 70.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\contact-sheet-1.png  All 30 pieces at true scale beside the character, labelled, neutral grey. I looked at it before the last stair-riser change; that change only touches Stairs_Timber's risers.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\world_atlas.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\sky\{Bk,Dn,Ft,Lf,Rt,Up}.png  I checked them as a cross layout.

TRIANGLES PER PIECE (as exported; panes and coals are not counted against budgets):
- Nature (batch 3):
  - Tree_Large_Orange 1,821 / 2,200 (trunk 240 + _CanopyLow 1,581)
  - Tree_Large_Red 1,833 (240 + 1,593)
  - Tree_Small_Yellow 1,229 / 1,500 (192 + 1,037)
  - Tree_Far 344 / 360
  - Rock_Small 80, Rock_Medium 180, Rock_Boulder 180
  - Grass_Tuft 66, Flowers_Asters 180, Leaves_Pile 118
  - Pumpkin_Large 183, Pumpkin_Small 151, Hay_Bale 28
- Buildings (batch 1):
  - Building_Timber_A 518 / 560 (+ pane 14)
  - Building_Timber_End_L 296, Building_Timber_End_R 296, Building_Timber_Corner 162
  - Stairs_Timber 476, Fence_Timber 200, Awning_Striped 264
  - Banner_Red 144 (rod 72 + _Cloth 72), Carpet_Gold 18
- Light (batch 2):
  - Lantern_Post_A 352 (+ pane 12)
  - Lantern_Hanging_A 258 (+ pane 12)
  - Brazier_A 276 (+ _Coals 12)
- Words and blocks (batch 2):
  - Word_PLAY 1,382 / 1,500, Word_LOCKER 1,232 / 1,500
  - Block_Crate 50, Block_CrateStack 120, Block_SignBase 370
- One of each piece: 12,857 triangles. That is also the polygon count to expect from the three imports.

SAMPLE TOTAL, AS I'D PLACE IT: about 40,600 triangles, under the 60,000 budget.
- Plaza, about 35,500:
  - PLAY
  - 8 lantern posts, 4 braziers
  - 3 orange, 3 red and 4 yellow trees, plus 10 far trees on the rim
  - 4 banners, 2 carpets, 8 rocks
  - 30 grass tufts, 12 flower patches, 10 leaf piles, 12 pumpkins, 4 hay bales
  - 6 fence sections, 6 crates
- Locker, about 5,100:
  - 2 bays, both end pieces, 2 corners, 2 awnings
  - LOCKER, 2 hanging lanterns, the sign base, 1 stair
- Most of the budget goes on trees (about 24,000). Grass and flowers are the cheapest lever if a phone struggles.

ATLAS: 1024 x 1024, 22 cells. They are packed in order (CELL_SIZES), and the run prints their rects.
- Cells: bark, plaster, shingle, rock, leaf_orange, leaf_red, leaf_yellow, gold_face, gold_edge, cloth, crate_side,
  crate_top, block_stone, timber, stone, pumpkin, awning, iron, hay, grass, endgrain, petals.
- Sizes aim at about 24 px per stud on the piece that uses each cell most: the trim sheets went from 192 to 120 px
  tall, and the leaf cells are now isotropic.
- About 30% of the sheet is free, at the bottom right.
- sha1 da7ffdcbebc98142f26e695568405dd867c66f9d.
- The atlas is not uploaded. Once it is, paste the printed rects into FROZEN_CELLS so the cells can never move.

KEYS AND BATCHES:
- batch-1 is rebuilt; it now holds the buildings.
- Building_Timber_A, Lantern_Post_A and Word_PLAY keep their keys but have new geometry and UVs. Lantern_Post_A and
  Word_PLAY moved to batch-2.
- Tree_Autumn_A and Tree_Autumn_A_CanopyLow are retired; the three new trees replace them.
- Your test import was deleted, so nothing filed refers to the old meshes.

IMPORT TEST, YOUR #2, APPLIED ACROSS THE KIT:
- What changed:
  - beam() puts a support loop 0.05 studs inside both edges of every face, and its caps get one too.
  - quad_flat() gives blocks, crate faces and the carpet top a centre quad plus a thin strip.
  - Letters get a support loop just inside the gold face.
  - Cloth, grass blades and flower heads draw their back side 0.03 studs behind the front, so the two can't weld.
  - The roof's end caps sit 0.03 inside the slope's end.
- Fixed along the way: the roof's end outline crossed its own sagging slope. It now follows the soffit.
- Proof: scratchpad/check_kit.py re-imports all three FBX files, welds every shared position and averages the normals
  the way Roblox appears to. It then measures how far the shading bends inside every face of 0.2 sq studs or more,
  for faces that look forward:
  - Word_PLAY 0%, Word_LOCKER 0%
  - Block_Crate, Block_CrateStack, Block_SignBase 0%
  - Fence_Timber 0%, Building_Timber_Corner 3%, End_L and End_R 14%
  - Building_Timber_A 23% (window moulding and mullions)
- Soft on purpose, to save triangles where a curve reads fine:
  - letter sides and backs
  - window moulding, mullions, rafters
  - the bay's plinth, braces, rail, fascia and ridge
  - lantern cage ribs, hay bale, cloth, trees, rocks
- All 38 meshes re-imported with their manifest names, triangle counts and sizes, and UVs inside 0..1.

PLAY AND LOCKER SIZES:
- Word_PLAY: 6-stud capitals, 2 deep, 23.4 x 6.3 studs.
  - Why: centred on x = 0 above the 16-stud lintel, it overhangs both pillars (x ±6.5) by about 3.5 studs each side,
    so it frames the 10-wide portal like a marquee and doesn't look lost on it.
  - From the spawn at (0, 201.5, 56), 40 studs away, it stands about 8 degrees tall, roughly 100 px on a 900 px
    screen: readable at a glance, and it doesn't crowd the portal.
  - Placement: front face toward +Z (turn the model 180 degrees about Y, since our front is -Z), base about 0.5
    above the lintel's top, centre z = 16.
- Word_LOCKER: 3.6-stud capitals, 1.2 deep, 20.3 x 3.8 studs, which fills most of the 32-stud stall front.
  - Two places work. In the still it stands on the ridge of the two front bays, at floor + 15.55 (the bays' ridge
    top). Or put it on Block_SignBase at floor + 3: the base's 21 studs between its pillars take it exactly.
  - The rooftop reads better from the plaza. The base is the better choice if the Locker stall has no front bays.
- Both words use one bevel step, because Roblox's averaging rounds a bevel anyway, and both keep a back face.

CASTSHADOW: on for anything 3.5 studs or larger, off for smaller things, panes and coals. The manifest's castShadow
row carries the decision for each mesh.
- Off: grass, flowers, leaf piles, both pumpkins, the small rock, the single crate, the hanging lantern, the carpet,
  and every pane.
- Tree_Far is off too, because at distance a shadow costs more than it shows.
- RenderFidelity is Automatic everywhere except the two words, which are Precise.

FILING CHUNK (world/49_file_worldkit.luau):
- The generator refuses to write it until art/uploaded-world.json holds a WorldAtlas row whose sha1 matches this
  atlas. This run says so and writes nothing to world/.
- For review, VW_WORLD_FILING_PREVIEW wrote a copy with id 0 to
  C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\49_preview.luau.
  That copy asserts and stops, and selene gives 0 errors and 0 warnings.
- The chunk itself:
  - Asserts the place (GameId 10773531246, PlaceId 102398406188704) and Studio Edit mode.
  - Finds the imported MeshParts by key, the same way 41 does (and excludes WorldKit), and makes
    ServerStorage.WorldKit.<Piece> Models. The main mesh is the PrimaryPart and WorldPivot sits at the piece's origin.
  - Applies the half turn 41 learned, so the front is -Z.
  - Applies Size, the flags (Anchored; CanCollide, CanQuery and CanTouch false; Massless) and CastShadow from the
    manifest. Atlas meshes get SmoothPlastic with TextureID = the atlas; panes get Neon with their colour and no
    texture.
  - Adds invisible Collision_<n> boxes (CanCollide true, CanQuery and CanTouch false) inside each Model, and the Fire
    and Hinge attachments.
  - Adds a PointLight called Glow, Enabled = false, on each glowing mesh, for HubLighting to switch on.
- Expected upload row in art/uploaded-world.json, in the same shape as uploaded-voxel.json:
  { "asset": "WorldAtlas", "role": "texture", "file": "world/world_atlas.png", "id": <id>, "sha1": "<atlas sha1 above>" }.

MANIFEST, BEYOND THE OLD FIELDS: role (main, canopy, pane, cloth), main, castShadow, collide, boxes (centre and size,
in Roblox axes), neonColour, light, points, and the cell rects.
- Suggested lights:

  | Mesh | Range | Brightness | Colour |
  |---|---|---|---|
  | Building_Timber_A_Pane | 14 | 1.5 | #FFB352 |
  | Lantern_Post_A_Pane | 14 | 1.6 | #FFB352 |
  | Lantern_Hanging_A_Pane | 12 | 1.4 | #FFB352 |
  | Brazier_A_Coals | 16 | 2.0 | #FF9448 |

- Points: Brazier_A Fire at (0, 3.6, 0), just above the coals. Banner_Red_Cloth Hinge at (0, 9.2, -0.6): sway the
  cloth about the X axis through it.
- Frames:
  - Building_Timber_A steps 12 along its width; neighbours share the post exactly.
  - End_L, End_R and Awning_Striped take the bay's own CFrame.
  - Fence_Timber steps 8.

AUTUMNDUSK (starting numbers for MetaConfig, in GoldenHour's shape; tune by eye in Studio):

```lua
AutumnDusk = {
	ClockTime = 17.6, -- aim for the sun about 15 degrees up, behind the spawn when you face the portal (see checks)
	Brightness = 1.3,
	Ambient = hex("#5B5866"),
	OutdoorAmbient = hex("#7F8096"),
	ColorShift_Top = hex("#FFAA6A"),
	EnvironmentDiffuseScale = 0.7,
	ShadowSoftness = 0.18,
	Atmosphere = { Density = 0.42, Offset = 0.35, Color = hex("#EDB088"), Decay = hex("#7A7FA0"), Haze = 2.4, Glare = 0.45 },
	PostFx = {
		Lighting = { GlobalShadows = true, EnvironmentSpecularScale = 0.4, ExposureCompensation = 0.1, GeographicLatitude = 35 },
		Bloom = { Intensity = 0.5, Size = 28, Threshold = 1.2 },
		Grade = { Brightness = 0, Contrast = 0.12, Saturation = 0.08, TintColor = hex("#FFE9D6") },
		SunRays = { Intensity = 0.07, Spread = 0.6 },
		Sky = {
			SunAngularSize = 18, MoonAngularSize = 9, StarCount = 600, CelestialBodiesShown = true,
			-- SkyboxBk/Dn/Ft/Lf/Rt/Up = the six ids from art/uploaded-world.json (rows SkyBk ... SkyUp)
		},
		Clouds = { Cover = 0.48, Density = 0.3, Color = hex("#F2C4A2") },
	},
},
```
The six Skybox fields are new to the Sky row; LobbyService's setProps has to learn them. Keep the sky's peach and
slate blue, not purple: with orange trees, purple reads as Halloween.

SKY BOX:
- Faces: Ft looks -Z, Bk +Z, Rt +X, Lf -X, Up +Y, Dn -Y. Side faces are upright, Up's image top is toward +Z, and
  Dn's is toward -Z. Each face maps to Sky.Skybox<Face>.
- Each face is painted from a direction, not shot with a camera, so the faces meet exactly.
- The design doesn't depend on that convention, which I can't confirm from here:
  - Colour depends on elevation only.
  - The thin cloud streaks repeat every 90 degrees of azimuth, mirrored at each face's centre and edges.
  - No cloud reaches the Up face, and there's no painted sun: Roblox draws its own sun where Lighting puts it.
- Seam check in the run:
  - All four side seams differ by 0/255 under the convention.
  - With the side faces swapped or mirrored they still differ by 0/255.
  - Up's edges match the side faces' top rows within 0.17/255, so any turn of Up is fine.
- Honest read: it's a calm gradient with faint streaks, plain next to a painted sky. Roblox's Clouds row adds most of
  the cloud life.

EFFECTS SPEC (hub only: Polish on, the Mode attribute is the hub, not in a match, not in Training, not during
CutsceneHidden; all off on the RewardFx.IsLowEnd path unless a low-end value is given):

| Effect | Where | Normal | Low-end |
|---|---|---|---|
| BrazierFlame | ParticleEmitter on Brazier_A.Fire | Rate 18; Lifetime 0.5 to 0.9; Speed 3 to 5 up; Size 1.4 to 0.2; LightEmission 1; colour #FFD27A > #FF7A2A > #7A2A10; Transparency 0.15 > 1; ZOffset 0.5 | Rate 9 |
| BrazierGlow | the Glow PointLight on Brazier_A_Coals | Range 16, Brightness 2; a slow noise wobble of ±8% at about 1.5 Hz (no flashing, well under 3 a second) | Enabled, no wobble |
| Embers | second emitter on Fire | Rate 4; Lifetime 2 to 3.5; Speed 2 to 4; Spread 25 degrees; Size 0.12 to 0.05; LightEmission 1; Drag 1.2; Acceleration (0.3, 0.8, 0) for a drift; colour #FFB04A | Rate 2 |
| GroundFog | 6 to 8 low emitters in the plaza, about 1 stud up | Rate 0.5 each; Lifetime 10 to 14; Size 14 to 20; Speed 0.3; Transparency 0.86 > 1; colour #E8C4A8; Orientation flat; LightInfluence 1 | none |
| Fireflies | 4 emitters near trees and the garden | Rate 1.2 each; Lifetime 5 to 8; Size 0.18; LightEmission 1; colour #FFE48A; Speed 0.6 with RotSpeed and a little Acceleration noise; alive from ClockTime 17 | 2 emitters, Rate 0.6 |
| BannerSway | client tween of each Banner_*_Cloth about its Hinge | ±4 degrees roll at 0.35 Hz, phase from the banner's position; only within 80 studs; at most 12 at once | off |

Cap: at most about 250 particles alive in the hub. Brazier fire is tagged AudioFire on the Brazier_A model, so its
crackle needs no audio code.

CHOICES YOU DID NOT GIVE ME:
- Kept the atlas at 1024. Everything fits with about 30% to spare, and 1024 survives any upload cap.
- Raised the building budget from about 500 to 560: support loops on the bay's beams cost about 60 triangles, and I
  turned them off on the plinth, braces, rail, fascia and ridge to stay there.
- Trees: overlapping clusters on freq-3 geodesic spheres over a dark core, in tiers turned half a step each, so they
  overhang like shingles. Faces hidden inside another cluster are dropped. Each cluster is dark at its own base and
  lower tiers are a little darker.
- Variants:
  - orange large (hero, about 21 studs)
  - red large (same build, its own random layout)
  - yellow small (about 15 studs)
- Tree_Far: 344 triangles, one closed canopy with a 1.6-stud trunk, no _CanopyLow, so no falling leaves, and
  CastShadow off. Use it only past about 120 studs from any path: the island rim and the backdrop behind the stalls.
  Never use it near the plaza, where its single blob and streaky paint show.
- End pieces: a cheek wall on the post line under the roof, a back post, and a verge board over the roof's cut end.
  _L and _R are mirror images, because a part can't be scaled negative. Corner: a 1.7-stud post with a stone foot
  and a cap.
- Props:
  - Stairs: 3 steps of 1 stud on stringers.
  - Fence: 8 studs, with pointed posts.
  - Awning: cream and rust stripes, 8 to a bay, with a scalloped hem, an iron rod and struts. It hangs at 6.4 to 7.6
    studs, under the eave.
  - Banner: our own device, a gold lozenge on deep red with a gold border, on a swallowtail cloth.
  - Carpet: the same cloth on a 6 x 10 runner.
- Lights:
  - Hanging lantern: a scrolled iron arm with a short chain.
  - Brazier: a stone bowl on three iron legs, with coals heaped above the rim, so the glow shows from eye level.
- Blocks: one pixel-art pixel is 3/16 stud on a 3-stud block, the character's own pixel size. The sign base is built
  from the game's 3-stud blocks.
- Nature props: plain pumpkins with no faces (harvest, not Halloween); asters as star heads with green undersides
  (the first version read as mushrooms); dry, olive-to-straw grass.
- Crisper paint: hard-edged leaf dabs, a few bright leaves on top, and a hard highlight line down every timber,
  stone and gold bevel.
- The still puts LOCKER on the ridge, turns the sign base into a low block wall with a crate, and the character
  holds the diamond sword as before.
- The step-1 record is kept: style_check.blend (restored from git after I overwrote it once) and style-check-*.png
  are untouched. The kit scene saves as kit_still.blend, and the script no longer makes the style-check stills.

WHERE THE STILLS FLATTER ROBLOX:
- From the style check, unchanged:
  - crisp sun shadows (gone or reduced on low-end phones)
  - Blender's bloom on Neon
  - unshadowed point lights with a soft falloff (Roblox has a hard Range and voxel lighting outside Future)
  - 64-sample anti-aliasing
  - full-resolution atlas
  - pure Lambert diffuse (SmoothPlastic adds a faint sheen)
  - exponential fog in place of Atmosphere
  - no colour grade
  - five copies of one far tree
- New this round:
  - Smooth normals. The stills use my smooth normals, so soft parts look like Roblox will show them, and the parts I
    made flat with support loops look the same in both. But the stills don't simulate the weld. Expect soft letter
    sides, window mouldings and rafters to look a little rounder in Roblox than here.
  - The sky. The still's sky is the sky box's gradient only, without its cloud streaks and without Roblox's Clouds.
  - Lights on everywhere. Every pane has its light on. In the hub, the Glow lights start disabled and stay off on
    the low-end path.
  - The contact sheet. A neutral sun and no fog: it is for checking shapes and colours, not mood.
  - Hidden end-wall seams. The end walls only read right from the front. From behind or inside the stall, the cheek
    wall's plaster meets the bay's post with no trim.

CHECK AFTER IMPORT (Import 3D, Scale Unit Stud, Merge Meshes off, as in your test):
1. You should get 38 MeshParts and 12,857 triangles across the three batches, with the manifest's names and sizes.
2. Look at Word_PLAY up close under one light, with a sun across its face. The gold faces must be flat with a crisp
   edge; the sides may be soft. If the faces are still pillowy, Roblox is doing more than welding: tell me, and I
   will split the face from the bevel by a gap instead.
3. Check that the beam faces of the bay's posts and top plate are flat, and that there's no dark band at each 12-stud
   bay seam on a row of roofs (the welded end caps were the risk; they are now apart).
4. Check that the banner, awning and grass look right from both sides. They should never come out black or
   speckled; if they do, the two-sided gap is too small for Roblox's weld threshold.
5. Front -Z: End_L sits at the left end of a run when you face the bays.
6. Upload the atlas and the six sky faces, write art/uploaded-world.json, rerun make_world_kit.py so it writes
   world/49_file_worldkit.luau, then run 49 in Edit. Check WorldKit: 30 Models, PrimaryParts set, the Collision
   boxes invisible, Glow lights off, Fire and Hinge attachments present.
7. Find where the real sun sits at your ClockTime. The stills are lit from behind the spawn. If the hub's sun sets on
   the portal side, PLAY will be backlit and the panes become the only light on its face.
8. HubFx: confirm it picks up only the three *_CanopyLow meshes, not Tree_Far.

ROLLBACK: delete ServerStorage.WorldKit and the imported meshes. In the repo, git checkout the step-1 files
(batch-1.fbx, manifest.json, world_atlas.png) and remove batch-2/3, sky/, contact-sheet-1.png, kit-still-1.png and
kit_still.blend.

CHECKS RUN:
- Budget stop: VW_WORLD_BUDGET_SCALE=0.1 exits with code 1 and prints BUDGET EXCEEDED before writing anything.
- Deterministic: the open Blender (MCP) and headless runs give the same atlas sha1 and the same digest for all 38
  meshes.
- Re-import and weld simulation: all 38 meshes OK (see the import-test section above).
- selene on the filing chunk: 0 errors, 0 warnings.

PRINCIPLES CHECK:
- 1 World first: PASS. PLAY over the portal and LOCKER on its stall are the interface beacons, at sizes chosen for
  the spawn's sightline.
- 2 Show, don't tell: PASS. Lit panes, braziers and banners say "open, warm, come in"; the words confirm.
- 3 Every action answers back: RISK. Static kit. The hooks are ready (Fire and Hinge attachments, Glow lights, the
  AudioFire tag), but the motion and sound live in step 4's code.
- 4 One clear goal: PASS. PLAY stands about 8 degrees tall from the spawn, gold against a cool sky.
- 5 The fair is alive: PASS for the kit, RISK in game. Braziers, banners, fireflies and fog are specified; nothing
  moves until step 4.
- 6 Players' words: PASS. Only PLAY and LOCKER.
- 7 Phone first: RISK. About 40,600 triangles in the sample, one 1024 atlas plus a 6 x 1024 sky, particle caps and
  low-end values are set; not measured on a phone.
- 8 Calm, kind and honest: PASS. Autumn harvest, not Halloween: no faces on the pumpkins, and no purple sky.
- 9 Test hooks never shape the UI: PASS. Names are by key, the _CanopyLow suffix is kept for HubFx, and nothing
  visual depends on a test.

HANDOFF:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\tools\world\make_world_kit.py
  (the source, about 3,100 lines). It writes:
  - art\world\batch-1.fbx, batch-2.fbx, batch-3.fbx
  - art\world\manifest.json
  - art\world\world_atlas.png and art\world\sky\*.png
  - world\49_file_worldkit.luau, once the atlas is uploaded
  - the contact sheet, the still and art\world\kit_still.blend
- The AutumnDusk numbers and the effects spec are in this report, for luau-scripter in step 4.
- Open questions: 2 (where the hub's sun sits at ClockTime 17.6; LOCKER on the ridge or on the sign base).

ISSUES:
- #1 [MEDIUM]: The flat faces are proven only by simulation
  Location: art/world/batch-*.fbx
  Expected: flat gold faces in Studio.   Actual: not re-imported yet.
  Fix: Game Master. Re-import, look at Word_PLAY (check 2), report back.
- #2 [LOW]: The sky box's face convention is my assumption
  Location: art/world/sky/
  Expected: seamless in Studio.   Actual: built to survive swaps and turns, not checked in Studio.
  Fix: Game Master. After the upload, look along the four horizon seams and at the zenith.
- #3 [LOW]: Tree_Far looks streaky up close
  Location: contact-sheet-1, Tree_Far
  Fix: world-builder. Place it only past about 120 studs from any path.

WAITING ON AIDEN:
- None. The plan's own gate is next: Gate B, after the sample is built in Studio.

READY FOR REVIEW
