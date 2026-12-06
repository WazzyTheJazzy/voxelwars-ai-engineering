=== EXPERIENCE REPORT ===
Run: VoxelWars polish round, slice 5 (world), step 1: style check
Studio: none (Blender only; Studio not touched)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-polish-world-style.md
Architecture: C:/Users/aiden/.claude/plans/start-the-world-cryptic-firefly.md (steps 1 and 2)
Mode: look

SUMMARY: The 4 smooth, hand-modelled pieces sit well beside the blocky character at dusk. The PLAY word, the lantern and
the timber bay are the strongest. The tree is the weakest: from 30 studs it reads as one lumpy orange mass rather than
separate leaf clusters. My verdict is yes, smooth works, on two conditions (below). The stills flatter Roblox in five
places: bloom, shadows, anti-aliasing, the pane lights and the sky. Each is listed.

STILLS (1600x900, rendered in the open Blender through the MCP, then re-rendered headless to the same result):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\style-check-1.png  eye level (5.2 studs), 25 studs from the character, FOV 70 vertical (the game's)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\style-check-2.png  close up: character, lantern and P side by side, 9 to 14 studs away

PIECES (triangles as exported; the FBX is triangulated, so these are Roblox's numbers):
- Tree_Autumn_A: 1,496 / 1,500 (trunk Tree_Autumn_A 216 + Tree_Autumn_A_CanopyLow 1,280). 19.8 wide, 21.3 tall (canopy 8.5 to 21.3, so a 6-stud player walks under it).
- Building_Timber_A: 452 / 500, plus Building_Timber_A_Pane 14. A 12-stud bay: 13.3 x 15.5 x 8.3 (posts sit on the 12-stud lines, so neighbours share a post exactly).
- Lantern_Post_A: 336 / 500, plus Lantern_Post_A_Pane 12. 3.4 x 9.6 x 3.4.
- Word_PLAY: 1,320 / 1,500, one mesh. 31.1 x 8.4 x 2.4.
- As placed in the stills (5 trees, 3 bays, 2 lanterns, 1 word): about 10,900 triangles.
- Atlas: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\world_atlas.png, 1024 x 1024, 10 cells (timber trim, end grain, iron, gold face, gold edge, shingle, bark, plaster, leaf, stone trim), about 60% of the sheet used, 8 px gutters. sha1 61f9d97fb548f727802ae62632ee3247fb68b8ca.
- Every colour on every piece comes from the atlas. The panes are plain Neon meshes (#FFB352, in the manifest as neonColour) with no texture.

FILES:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\tools\world\make_world_kit.py  (the source: atlas painters, mesh builder, pieces, export, the style-check scene)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\batch-1.fbx  (7 objects, each named by its key, custom smooth normals, Y-up, -Z front, same export settings as make_voxels.py)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\manifest.json  (key, piece, role, batch, tris, sizeStuds, centre, front, digest; Roblox axes)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\world\style_check.blend

CHECKS RUN:
- Budget stop: with VW_WORLD_BUDGET_SCALE=0.1, the headless run exits with code 1 and prints BUDGET EXCEEDED before writing anything. The FBX was byte-identical afterwards.
- Deterministic: the headless run (--factory-startup --background) and the MCP run give the same atlas sha1 and the same digest for all 7 meshes.
- FBX re-import in a clean Blender: all 7 names match the manifest, and so do the triangle counts and sizes. UVs are all inside 0..1. Custom normals are present on every mesh, and every vertex has one shared normal, so shading is smooth.
- Not touched: art/blender/*, art/models/*, make_voxels.py (git status shows only the new tools/world/ and art/world/). vw_mc_rig.blend was only read through bpy.data.libraries.load. No Studio, no Meshy or ForgeGUI credits, no computer use, no commit, no upload.
- The Blender MCP answered. The open Blender now holds the style-check scene, unsaved and with no file path; I saved a copy only to art/world/style_check.blend.

HONEST READ: DOES SMOOTH SIT WITH BLOCKY?
Yes, better than I expected, mostly because all the pieces are chunky. The trunk is 3 studs across, the letters are
2.4 deep with heavy stems, and the bevels on the timbers are 0.15 to 0.2 studs. They match the character's proportions,
and the warm low sun and the shared long shadows tie actor and set together. In style-check-2 the character reads as
someone who lives in this place, not someone pasted into it. It is the BedWars-style split: blocky actors, soft set.
Where it jars:
- Texture frequency. The skin is crisp pixel noise at about 8 px per stud, while the world is soft painted gradients
  at 16 to 38 px per stud. The character is the sharpest, noisiest thing in the frame.
- The diamond sword is the only cool colour in a warm world. That is good for reading combat and bad for harmony. It
  is a game asset, so leave it.
What would help, my two conditions:
1. Give the world a few blocky accents, so blocky is not only the player: voxel crates, the studded floor the plan
   already assumes, block-built signs beside the smooth words.
2. Paint the world a little crisper: harder-edged leaf dabs and a hard highlight line on each bevel, so its texture
   frequency moves toward the skin's.

WHERE THE STILL FLATTERS WHAT ROBLOX WILL SHOW:
1. Shadows. These are crisp, stable sun shadows on every object. On Roblox phones at low graphics quality, shadows are
   reduced or gone, and the long dusk shadows carry much of this mood. Without them the ground is flat khaki.
2. Bloom on the Neon. This is Blender's smooth, high-quality glare (threshold 1.0, strength 0.5). Roblox's Bloom is
   cheaper and is cut on low quality, so there the windows and the lantern become flat yellow plates.
3. Pane lights. Each pane has an unshadowed point light, so the warm spill on the plaster and on the lantern post
   falls off smoothly. A Roblox PointLight has a hard Range and, outside Future lighting, lands on a 4-stud voxel
   grid, so the pools come out blockier, or are absent on low settings. Nothing in Roblox adds these lights by itself:
   someone has to place them.
4. Anti-aliasing. 64-sample TAA gives the canopy outline, the letter bevels and the shingle lips clean edges. On a
   phone they will shimmer.
5. Sky and ambient. The sky is a painted gradient in the world shader, not the 6-face sky box from step 3. Ambient is
   a cool-over-warm hemisphere standing in for Ambient plus EnvironmentDiffuseScale. The real sky box will change both.
6. Texture quality. The full 1024 atlas is shown at mip 0. Roblox drops texture resolution on low quality and at
   distance, so the leaf dabs, wood grain and shingle edges soften to their gradients. They were painted so the
   gradients carry the read.
7. Material. Pure Lambert diffuse. A Roblox MeshPart on Plastic or SmoothPlastic adds a faint white specular, so the
   gold will look a little more plastic than painted.
8. Fog. Exponential fog per pixel in every material (starting at 14 studs, e-folding at 150). Atmosphere's Density,
   Haze and Glare will not match it one to one, and the distant trees melting into peach depends on that tuning.
9. Normals. The soft canopy and the crisp letter-face edge both depend on Import 3D keeping my custom normals and not
   welding the split vertices. That is not proven; check it first after the import.
10. No colour grade, and Blender's Standard view transform. Roblox's tone mapping and the ColorCorrection row
   (+0.1 contrast, +0.12 saturation) will push it somewhat warmer and more saturated.
11. Repetition. The 5 trees are one mesh turned. Up close this hides well; across a whole hub it will not.

CHOICES YOU DID NOT GIVE ME:
- Atlas at 1024, not 2048. I believe Roblox downsizes uploaded images above 1024, but I have not verified it. At 1024
  the still cannot show detail the game would lose, and it costs a quarter of the memory. Cell rects are measured on
  the 1024 sheet and are append-only once uploaded.
- Three cells beyond the five you named: end grain, iron (for the lantern), and stone (footing and lantern base).
  Timber and stone are trim sheets: one painted strip with four faces and four worn bevels dresses every beam.
- Colours: dark-stained timber, warm cream plaster, rust shingles, orange-to-gold leaves, cartoon gold with a bronze
  bevel, black iron with brass collar and finial, warm grey stone, amber Neon #FFB352.
- Building: an arched window with a cross mullion, corner braces, a stone footing and a mid rail. The roof slope is
  exactly 12 wide, with 5 rows stepping up from a scalloped eave, a slight bell-cast curve, rafter tails and a ridge
  beam. The posts are centred on the module lines (identical geometry, so neighbours overlap without flicker).
- Lantern: top-mounted, a 6-rib cage flaring out, a round cap. It is 9.6 tall including the finial.
- Lettering: my own chunky outlines with small flared feet. Each letter is tilted 1 to 2 degrees and lifted a little,
  to look hand-set. The face is flat with a crisp edge, inside a two-step rounded bevel.
- Tree: one closed canopy shrink-wrapped over 33 round clusters (a 1,280-triangle geodesic). Each cluster is painted
  dark at its base and gold on top, some clusters are riper than others, and the creases are painted darker in place
  of AO. The canopy squeezes the cell vertically, so the leaves are painted 3.2 times taller to come out round.
  I tried overlapping spheres first (they read as popcorn, with holes) and stacked cushions second (they read as a
  pagoda); both are dropped.
- Smooth normals weighted by area and angle, so flat faces stay flat and the bevels take the curve. Canopy normals
  lean 18% outward so the crown shades as one mass.
- Scene: the rig's 6 boxes carry the game's default skin (art/skins/upload/Skin_Default.png, mapped by the layout in
  art/skins/manifest.json). The sword is Item_DiamondSword from batch-2, at HeldScale 0.75 and the HeldGripsVoxel
  sword grip, with the right arm raised 38 degrees. I picked the diamond sword because its cyan is the worst case
  against autumn.
- Light: the sun sits behind the camera's right shoulder at 17 degrees, warm and strong, so shadows fall away from the
  word. Ambient is cool. The fog is peach (#EDB088).
- The sky first came out purple. With orange trees that read as Halloween, so I moved it to peach and slate blue.
- Scene layout: 5 trees, 3 tiled bays (which also proves the tiling), 2 lanterns flanking the word, on plain muted
  ground #8B8460. Backface culling is on, as in Roblox, so a flipped face would have shown as a hole. None did.

WHAT I WOULD CHANGE AT SCALE:
- The tree first (punch list #1), then 3 leaf colours (red, orange, yellow cells) and 2 sizes, so a grove does not
  repeat.
- A low-detail canopy (about 320 triangles) or RenderFidelity Automatic for distant trees. At 1,496 triangles each,
  trees are where the 60,000-triangle sample budget goes.
- An end piece for the building (gable or verge) and a corner post. Today the last bay ends in a cut roof slope with
  its post sticking out 0.65 studs (visible at the right end of the facade in still 1).
- Even out texel density: about 38 px per stud on timber, 20 on plaster, 16 on the canopy. Aim for about 24 everywhere
  when the atlas grows. Plaster needs a bigger cell.
- PLAY is 31 studs wide at 8 tall. LOCKER at the same height would be about 46 wide, so it needs a smaller size or a
  6-stud cap height. Check PLAY against the portal's real width before placing it.
- Invisible collision boxes, as the plan says, and CanCollide off on canopies and panes.

PUNCH LIST:
#1 [MEDIUM]: The tree reads as one lumpy mass, not as leaf clusters
Location: style-check-1 right; Tree_Autumn_A_CanopyLow
Expected: 5 to 8 distinct rounded clusters with dark undersides, layered   Actual: one smooth blob with painted creases ("cauliflower")
Impact: the hub's most repeated piece looks the least hand-made next to the bay and the word
Fix: experience-designer: in step 2, let a hero tree use about 2,200 triangles, with 6 to 8 separate overhanging cluster meshes, or keep the shrink-wrap and add 3 or 4 small outlier clusters off the mass. Then add the red and yellow leaf cells.

#2 [MEDIUM]: Custom normals may not survive Import 3D
Location: art/world/batch-1.fbx, all 7 objects
Expected: soft canopy shading, flat letter faces with crisp edges   Actual: not yet imported
Impact: if Roblox recomputes normals or welds the split vertices, the letters smear and the canopy facets
Fix: Game Master: on the first import, look at Word_PLAY and Tree_Autumn_A_CanopyLow under one light before the kit grows. If the normals are lost, tell me, and I will bevel geometrically instead.

#3 [MEDIUM]: The bay has no end piece
Location: Building_Timber_A, the open end of a run
Expected: a closed gable or verge   Actual: a cut roof end, with the post 0.65 studs proud of it
Impact: every stall corner will look unfinished
Fix: experience-designer: add Building_Timber_End (gable, verge board, corner post) in the step 2 kit.

#4 [MEDIUM]: The panes depend on Bloom and on lights nobody has placed yet
Location: Building_Timber_A_Pane, Lantern_Post_A_Pane
Expected: a warm glow at dusk   Actual (low-end Roblox): flat yellow plates, no spill
Impact: the dusk mood rests on the windows and lanterns
Fix: luau-scripter / world-builder: put a PointLight on each pane (Range about 14, Brightness about 1.5, Color #FFB352, Shadows false), counted in the effects budget; check on the low-end path.

#5 [LOW]: Atlas size decision
Location: art/world/world_atlas.png
Expected: the largest size Roblox keeps   Actual: 1024 by my choice
Impact: none if Roblox caps uploads at 1024; a little sharpness lost if it keeps 2048
Fix: Game Master: confirm the upload limit at the step 3 upload. If 2048 survives and GraphicsTexture allows it, I repaint at 2048 with the same rects scaled.

#6 [LOW]: PLAY's width is unchecked against the portal
Location: Word_PLAY, 31.1 studs wide
Expected: fits above the arena portal   Actual: the portal's width was not read in this run
Fix: world-builder: read the portal's live size in 51_v2_plaza.luau before placing it, and scale the word uniformly if needed (the manifest gives its size).

#7 [LOW]: Material.use_nodes is deprecated (removed in Blender 6.0)
Location: tools/world/make_world_kit.py export and still materials
Fix: experience-designer: drop the use_nodes lines when the kit moves past Blender 5.x (make_voxels.py has the same lines).

PRINCIPLES CHECK:
- 1 World first: PASS. PLAY stands in the world as the plaza's beacon; nothing in the stills is a panel.
- 2 Show, don't tell: PASS. Lit windows and lanterns say "evening, come in" with no words; the only word is the goal itself.
- 3 Every action answers back: RISK. Static pieces only; the hooks exist (_CanopyLow for falling leaves, separate panes for glow), but no sound or motion was exercised in a still.
- 4 One clear goal: PASS. PLAY reads from 25+ studs at FOV 70, gold against cool sky.
- 5 The fair is alive: RISK. No people, motion or sound in the stills; the plan's embers, fireflies, banner sway and bots have to carry it.
- 6 Players' words: PASS. The only text is "PLAY".
- 7 Phone first: RISK. Shadows, bloom, AA and texture quality all flatter, and no phone was measured (see the flattering list).
- 8 Calm, kind and honest: PASS. Warm, friendly autumn, not Halloween (the sky was moved off purple to make sure).
- 9 Test hooks never shape the UI: PASS. Objects are named by key, the _CanopyLow suffix is kept for HubFx, and nothing visual depends on a test.

HANDOFF:
- none (look). The next step's inputs are batch-1.fbx, manifest.json (key, tris, sizeStuds, centre, front, neonColour) and the atlas.

ISSUES:
- None beyond the punch list.

WAITING ON AIDEN:
- None of the listed gates. The plan's own stop applies: Aiden's yes, or what to change, on style-check-1.png and style-check-2.png.

READY FOR REVIEW
