=== EXPERIENCE REPORT ===
Run: voxelwars Release 2 "Wardrobe" W0 board (wearables and outfit direction)
Studio: none (board)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/experience-designer-w0-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md and architecture-gear.md (class gear R2), plus Part B of typed-imagining-dragon.md (Slices 8a and 10, "Rules and budgets") and section 2b-2d of published-i-am-testing-rippling-moon.md
Mode: board

SUMMARY: Every wearable on the board is now a custom Blender kit model. That covers the 5 hats and 7 capes remade, 7 new hats and capes, and 4 outfit sets in two builds, all rendered by tools/kit/make_wear.py. Every item passes clean geometry, triangles, glow and the texel floor without --draft, and no frozen class-gear file changed. Aiden's note arrived mid-run ("no voxel hats, caps, accessories: custom models"), so the voxel-silhouette and painted-shell candidates were dropped. Both directions are now custom-model treatments, and the voxel originals appear only as small "before" pictures. The worst player risk is in B outfits: their skirts and robes ride the torso and pass through the legs at a run.

BOARD:
- File: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/w0-board/index.html   Frames: 86 images in 9 sections (1.7 MB in all, largest 35 KB; no horizontal scroll at 375 px)   Directions: A and B
- Top: what Aiden is choosing (hat look, cape motion, outfit build, new items), then the A and B cards with trade-offs.
- 1 Five hats remade: per hat A Fitted kit, B Storybook and the voxel "before", each with name, rarity, chest, triangles, glow and px/stud. Crown A and B are also shown on the class card camera.
- 2 Seven capes remade (same in both): back view, voxel "before", what changed, numbers.
- 3 Cape motion: Starfall and Red capes, bones (smooth bend) against hinged rows. Each strip shows settling (-6°), walking (20°) and running (60°) from the side, plus running from behind.
- 4 New hats and capes: 7 rendered (Acorn Cap, Nightcap, Stargazer Hat, Antler Crown, Plaid Cloak, Thunder Cape, Void Cape). The other 9 are named cards marked "render after pick" (Straw Sun Hat, Bolete Cap, Trapper Hat, Captain's Tricorn, Ember Lantern Crown, Prism Halo, Patchwork Cape, Banner Cape, Frost Cape).
- 5 Outfit sets: Field Hand, Trail Ranger, Champion and Stargazer, each front and back in A and B.
- 6 Worn together and in a match: 4 hub views (outfit, hat and cape) and 4 match views (Builder and Knight class gear over the outfit, in A and B).
- 7 Budget table: one row per item: triangles against cap, glow against step (+anim), px/stud, texture, clean geometry.
- 8 Same in both; 9 Open questions.

DIRECTIONS:
- A "Fitted kit": hats hug the head like the class gear; capes bend smoothly on bones; outfits are close layers with belts, straps and hardware. Trade-off: calmer silhouettes that read less from far away; bones need a skinned export and a client sway script.
- B "Storybook and loose": bigger, curvier hats (slouch beanie, plumed helm, flared crown, swirling flames, curled pumpkin stem); capes as five hinged rows; outfits with pleated skirts, round puffs and bell sleeves. Trade-off: more personality and reads at a distance. But skirts pass through the legs at a run, more of the outfit hides under class gear, and bigger hats get fewer px a stud (still at or above 77).

CHOICES FOR AIDEN:
- Hat look: A Fitted kit | B Storybook
- Cape motion: A one skinned mesh on bones (smooth bend) | B five rows on hinges (stepped flap)
- Outfit build: A Fitted kit (close layers) | B Loose drape (skirts, puffs, flares)
- New items' names, rarities and pools: as proposed | change before the P gate
(Mixing per choice is allowed and said on the board.)

SPEC: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/w0-spec.md

MAKE_WEAR ROWS (tools/kit/make_wear.py WEAR; the three skeleton samples Hat_Beanie, Cape_Red and Outfit_Ranger were replaced):
- Hats (14 rows, 14 groups): W0A_Hat_PumpkinHat, W0B_Hat_PumpkinHat, W0A_Hat_Beanie, W0B_Hat_Beanie, W0A_Hat_KnightHelm, W0B_Hat_KnightHelm, W0A_Hat_Crown, W0B_Hat_Crown, W0A_Hat_FlameHalo, W0B_Hat_FlameHalo, W0A_Hat_AcornCap, W0A_Hat_Nightcap, W0A_Hat_StargazerHat, W0A_Hat_AntlerCrown
- Capes (10 rows, 10 groups, same mesh for both motions): W0_Cape_Red, W0_Cape_Autumn, W0_Cape_Knight, W0_Cape_Emerald, W0_Cape_Phoenix, W0_Cape_Starfall, W0_Cape_Starter, W0_Cape_PlaidCloak, W0_Cape_Thunder, W0_Cape_Void
- Outfits (40 rows, 8 groups): W0A_Outfit_FieldHand, W0A_Outfit_Ranger, W0A_Outfit_Champion, W0A_Outfit_Stargazer, W0B_Outfit_FieldHand, W0B_Outfit_Ranger, W0B_Outfit_Champion and W0B_Outfit_Stargazer, each with _Torso, _ArmL, _ArmR, _LegL and _LegR
- Final run's check summary (art/kit/wear, full quality, no --draft): hats 16_clean PASS, budget PASS, glow PASS, texels PASS, weld PASS (14 pieces, 4 sheets, 48 stills, 77 s). Capes all PASS (10 pieces, 3 sheets, 108 stills, 75 s; stills re-rendered after the bend fix with identical sheet hashes). Outfits all PASS (40 pieces, 8 sheets, 33 stills incl. 8 hub and 8 match views, 130 s). Frozen files: 44, changed: none.
- Ranges: hats 294-1,346 triangles (cap 1,500), capes 464-606 (cap 1,000), outfit sets 1,492-2,729 (cap 3,800). Glow at most 5.1% (Flame Halo B, Mythic cap 12%). Lowest card density 76.8 px/stud (Knight Helm A; floor 75).
- New helpers live only in make_wear.py; kitlib is untouched. They are:
  - Decals: over, ribs, speckle, grad_y, band_y, dashes_y, a 3D starfield, plaid, scales, scattered leaves.
  - Planar pleats: pleat_rows, with strip_frame and patch for appliqués on folds.
  - New solids: cone (a round tapering solid kitlib lacks), round_sleeve, round_puff, rounded_band, pleat_panel, hip_skirt, limb_flare, toe_cap, arm_top, sparkle, flame and feather outlines.
  - Motion: bend (now a chained curve, so it matches hinge's law) and hinge.
  - Stills: a Dresser (glow faces draw emissive), read-only class gear from art/gear/gear.blend for match views, hub and match views, a warm-room ground.
  - Manifest: pxPerStud, name, pool, direction, and per-component glow/anim/matchYield.

PRINCIPLES CHECK:
- 1 World first: PASS — wearables live on the character (hub, dressing room, match); the spec adds no panel, only try-on and wear moments on the existing Locker.
- 2 Show, don't tell: RISK — every remake, 7 new items and all 8 outfit builds have their picture; 9 new items are words-only cards until after the pick (marked "render after pick").
- 3 Every action answers back: PASS — spec gives try-on and wear a sound key (WearCloth, WearMetal, WearRare), a motion token and a rarity flash; capes sway with speed; nothing is built yet.
- 4 One clear goal: PASS — the board opens with the four decisions and says mixing is allowed; open questions are listed last.
- 5 The fair is alive: PASS — capes sway on walk and run; each Mythic has one looping element (Flame Halo cores flicker, Starfall trail shimmers, Void rifts pulse).
- 6 Players' words: PASS — names, rarities and chests on every card; engine terms (triangles, px/stud) only in Aiden's number lines and budget table, not in any player copy.
- 7 Phone first: PASS — page checked at 375 px: no horizontal scroll, 86 images all load, wide table in its own scroll box.
- 8 Calm, kind and honest: PASS — no scarcity or timers; the pumpkin smiles; no teeth or gore; the Knight Cape's cross became the shield's chevron (no real-world insignia); odds deferred to the P gate.
- 9 Test hooks never shape the UI: PASS — stable keys and groups in the manifests (W0A_/W0B_/W0_ prefixes for the finals to replace); no UI was built.

HANDOFF:
- none (board)

ISSUES:
#1 [MEDIUM]: B "Loose drape" skirts and robes clip through the legs at a run
Location: W0B_Outfit_Ranger_Torso, W0B_Outfit_Champion_Torso, W0B_Outfit_Stargazer_Torso (hip_skirt / pleat_panel)
Expected: cloth that moves with the legs   Actual: skirt panels ride the torso; the long Stargazer robe reaches mid-thigh
Impact: a visible pass-through when sprinting, if Aiden picks B
Fix: architect — if B is picked, give the skirt panels a hip bone (or split them onto the legs) in architecture-kit Slice 10

#2 [MEDIUM]: Sheets pack 4 hats or capes per 1024 image, which wastes match texture memory
Location: art/kit/wear/*/wear_<family>_<n>.png (cells_for)
Expected: a worn item loads only its own pixels   Actual: one worn hat pulls in a 1024 sheet of 4
Impact: risks the 150 MB GraphicsTexture budget in an 8-player match
Fix: architect — upload one 512 image per hat or cape and one 1024 per outfit (about 67 MB worst case for 8 players); make_wear's export remaps UVs per cell at the W stills stage

#3 [LOW]: art/kit/wear holds 139 MB of outputs
Location: art/kit/wear/*/stills (78 MB) and */wear-*-contact.png (46 MB)
Expected: a commit of sheets, FBX, manifests and checks   Actual: full-resolution stills and contact sheets beside them
Impact: repo weight if committed wholesale
Fix: Game Master — commit sheets, FBX, manifests, checks and the board (1.7 MB); ignore or prune stills and contact sheets

#4 [LOW]: Bones for capes (A) need a skinned export that kitlib and make_wear do not have yet
Location: tools/kit/make_wear.py export (to_object / export_fbx are static meshes)
Expected: a skinned cape FBX with 4 bones   Actual: static FBX; the manifest holds the drape pivots
Impact: A needs one tooling step before W stills
Fix: experience-designer — add a skinned export in make_wear.py if A is picked. Hinged rows (B) only need the cape split into 5 row meshes on export

#5 [LOW]: Remakes seat at the head top, not at Theme.Worn.Head's per-hat offsets
Location: WEAR hat rows (offset HAT_SEAT 0, 0.75, 0), against Theme.Worn.Head (KnightHelm -0.75, Beanie 0.2, Crown 0.55, FlameHalo 0.8)
Expected: one seat rule   Actual: the manifest offset is the truth for the kit models; the old table fits the voxel models
Impact: a hat would sit wrong if Shared.Wear reused the voxel table
Fix: architect — Shared.Wear reads the kit manifest's offset for kit hats

#6 [LOW]: Flame Halo rests on the head instead of hovering
Location: W0A/W0B_Hat_FlameHalo
Expected: the voxel halo floated at 0.8   Actual: the ring touches the head (check 16 forbids a floating island)
Impact: a slightly different read; it now looks like a burning wreath
Fix: experience-designer — none needed unless Aiden wants a float; then add a thin support (a silver band, as the Prism Halo card proposes)

WAITING ON AIDEN:
- W0 design pick (this board): hat look A or B, cape motion A or B, outfit build A or B; nothing visual is built before it.
- pricing: the Champion set is proposed as the Epic ProductOnly set for a Champion Bundle; its contents and price are Aiden's (and should the bundle also carry a hat or cape?).
- pricing (P gate, Slice 12): the proposed pools and rarities for the 16 new hats and capes and 3 chest outfits; odds come with the pool table.

READY FOR REVIEW
