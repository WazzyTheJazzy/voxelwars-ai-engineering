=== EXPERIENCE REPORT ===
Run: voxelwars Release 2 "Wardrobe" W0 round 2 (class outfits, Storybook finals, hinged capes, Champion kit)
Studio: none (board; offline Blender renders only)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/experience-designer-w0r2-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md and architecture-gear.md (class gear R2); Part B (Slices 10-11) and Part C (Class Kits, Champion Bundle) of typed-imagining-dragon.md
Mode: board

SUMMARY: Each of the eight classes now has its own outfit. Every outfit is a closed garment: front, back, sides and bottom of the torso, sleeves down to a finished cuff, and trousers into boots with soles. Each sits under its class's frozen gear and moves with the body. All three new automated checks pass for every class with no `--draft`: coverage, gearclear and poseclip. All 16 hats are Storybook finals (the five W0B remakes plus eleven W1 hats), and all 14 capes export as five hinged rows. The Champion Hat and Champion Cape exist, and every item has its own image and FBX. W1_Hat_PrismHalo was built first, as asked: its FBX and manifest entry were in art/kit/wear/hats before anything else. The worst risk left is the in-game look: these are offline renders. The hinged-row Motor6D chain and the Prism Halo spin part are proposals that still need a Studio import.

BOARD:
- File: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/w0r2-board/index.html (img/: 84 JPEGs, 1.1 MB in all, largest 21 KB)   Frames: 84 images in 8 sections   Directions: single (round 2 builds Aiden's picks; he approves or redoes)
- Top: "What you said" (his five answers) and "What you are approving now" (each class outfit yes/redo, the Champion Hat and Cape, the B finals, names/rarities/pools). It says plainly that these are offline renders and the in-game look comes at the W stills.
- 1 Class outfits: one block per class. Each has five images (alone front, alone back, under its class gear front and back, a 3/4 view at the run pose with gear), a plain-words description, the coverage/gearclear/poseclip results in words, the team-colour distance, triangles and match rig, and the proposal.
- 2 Dressing room: Forager (Hedgerow Smock, Straw Sun Hat, Patchwork Cape) and Knight (Squire's Gambeson, Crown, Banner Cape), each front and back, in the warm room.
- 3 Hats: all 16 in Storybook, one head close-up each, with a description, the pool and the numbers.
- 4 Capes: all 14 (back view), plus the hinged sway strips for the Champion Cape and the Frost Cape (-6, 20, 60 degrees, and running from behind).
- 5 Champion kit: the hat and cape together, front and back, with "Gems: amount set at pricing".
- 6 Budgets: one row per item (38), plus a per-class match-rig table.
- 7 What stays the same; 8 Open questions.
- Builder: art/kit/wear/w0r2_board_build.py (every number is read from the run's manifests and checks).

DIRECTIONS:
- single: there is no A/B this round. Aiden picked B for hats and capes and asked for class-specific closed outfits. The board shows the finals for yes or redo.

CHOICES FOR AIDEN:
- Each class outfit (Scrapper's Gi, Site Overalls, Lamplight Coveralls, Trail Ranger, Squire's Gambeson, Hedgerow Smock, Field Medic, Bulwark Brigandine): yes | redo (what to change)
- Champion Hat and Champion Cape: yes | change
- Storybook finals (16 hats, 14 capes): yes | redo named items
- Class Kits: Knight, Scout and Medic outfits as their Kit outfits (Epic, kit only), the other five Rare in the Wood + Gem chests until their kits come | every class outfit a kit outfit
- Brawler's sleeves rolled to the elbow (bare forearms on purpose; the class wrap covers the left one in a match): keep | close them
- Names, rarities and pools (P-gate proposals): as proposed | change before the pool table

SPEC: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/w0-spec.md
- Sections 1-10 are rewritten for round 2: moments, glow list, layering (the outfit now shows under the gear), content and pools, budgets and match rigs, the engine notes (hinged rows, spin part, item files, outfit rows, what a new class needs), the three check methods, the garment rules, and the open questions.
- Section 11 is byte-identical to before: sha1 d34ed4ac22f02122260b29d10b300ca21d3a69da, the same before and after.

MAKE_WEAR ROWS (tools/kit/make_wear.py; kitlib untouched, and every new helper lives in make_wear.py):
- Hats (16): W0B_Hat_PumpkinHat, W0B_Hat_Beanie, W0B_Hat_KnightHelm, W0B_Hat_Crown, W0B_Hat_FlameHalo, W1_Hat_PrismHalo, W1_Hat_AcornCap, W1_Hat_StrawSunHat, W1_Hat_Nightcap, W1_Hat_BoleteCap, W1_Hat_TrapperHat, W1_Hat_CaptainsTricorn, W1_Hat_StargazerHat, W1_Hat_AntlerCrown, W1_Hat_EmberLanternCrown, W1_Hat_ChampionHat.
- Capes (14): W0_Cape_Red, W0_Cape_Autumn, W0_Cape_Knight, W0_Cape_Emerald, W0_Cape_Phoenix, W0_Cape_Starfall, W0_Cape_Starter, W0_Cape_PlaidCloak, W0_Cape_Thunder, W0_Cape_Void, W1_Cape_Patchwork, W1_Cape_Banner, W1_Cape_Frost, W1_Cape_Champion.
- Outfits (8 groups, 40 rows): W1_Outfit_<Class>_<Skin>_<Torso|ArmL|ArmR|LegL|LegR>. The groups are Brawler_ScrappersGi, Builder_SiteOveralls, Miner_LamplightCoveralls, Scout_TrailRanger, Knight_SquiresGambeson, Forager_HedgerowSmock, Medic_FieldMedic and Tank_BulwarkBrigandine. Each row carries cls, skin and kitOutfit.
- Retired (is_retired; `--with-retired` rebuilds them): every W0A_ row and every W0B_Outfit_ row. Their output files are kept, and art/kit/wear/round1/ holds round 1's sheets, FBX, manifests and checks.
- Kept keys and files for the effects agent: W0B_Hat_FlameHalo, W0_Cape_Starfall, W0_Cape_Void and W1_Hat_PrismHalo, all in art/kit/wear.
- New export (all families): items/<group>.png (512 a hat or cape, 1024 an outfit) and items/<group>.fbx with UVs on that image. Each item image equals its sheet cell pixel for pixel (max difference 0, checked on all 38), and the item UVs are proved inside 0..1.
- Capes (family FBX and item FBX) now import as `<key>` (the collar) and `<key>_Row1`..`_Row5`, plus `_Row<n>_Glow`. Each row's origin is on its hinge pivot; read back from the FBX: Row1 (0, 0, 0.020) through Row5 (0, -2.400, 0.254) in the cape frame. The manifest "hinged.rows[]" holds mesh, glow, pivot, length and widths.
- W1_Hat_PrismHalo imports as `<key>`, `<key>_Glow` and `<key>_Spin` (the crystals). The manifest "spin" holds axis +Y, pivot at the seat, and 18 s per turn.
- New switches: `--no-outfit-checks`, and `--coarse` (every second frame, for iteration only; the final run used every frame).
- New helpers: crystal, ring_bar, the garment set (t_ring, t_band, l_ring, top_cap, torso_caps, trousers, boot, skirt, tails, cuff_band, strap_cut, pocket), the decals (quilt, cross_hatch, soot, patch_grid, snowflakes, tree_mark, leaf_mark, ring_mark), the checks (coverage_class, gearclear_class, poseclip_class, team_clash, match_rig, fresh_pose), and the exports (export_parts, hinged_parts, export_items, item_uv, item_texels).

CHECK RESULTS (final run: `--family all --stills`, then `--family hats` and `--family capes` again to fix the item UVs; sheet hashes are identical across those runs, no `--draft`, every frame; frozen files 44, changed none)
- Hats: 16_clean PASS, budget PASS (302-1,138 of 1,500), glow PASS, texels PASS (min 76.1 px/stud), weld PASS (max bent 1.6%), itemTexels PASS (76.1-123.4 px/stud on the 512 item images).
  - Glow by hat: Crown 2.4% of 8%; Flame Halo 5.1% of 12% + anim; Prism Halo 1.3% of 12% + anim (spin); Stargazer Hat 0.3% of 4%; Antler Crown 2.3% of 4%; Ember Lantern Crown 4.0% of 8%; Champion Hat 0.3% of 4%; the rest none.
- Capes: 16_clean PASS, budget PASS (464-744 of 1,000), glow PASS (max 2.5%, Thunder), texels PASS (min 85.6), weld PASS (max bent 4.0%), itemTexels PASS (85.6-91.8).
  - New capes: Patchwork 574 tris, no glow; Banner 606, no glow; Frost 744, 0.4% of 4%; Champion 624, 0.2% of 4%.
- Outfits: 16_clean PASS, budget PASS (1,488-2,388 of 3,800), glow PASS (none), texels PASS (min 92.6), weld PASS (max bent 4.8%), itemTexels PASS (92.6-100.4 on the 1024 images), coverage PASS, gearclear PASS, poseclip PASS, matchRig PASS.
- Per class, coverage is 110 renders: 11 views x 5 poses (Idle, Walk, Run, Sprint, Jump_New), with gear and alone, tolerance 6 px per render. Gearclear's same-part margin is how far any outfit sample under gear sits below the gear's outer face. Poseclip runs over 80 frames. Match rig counts the heaviest hat (Crown 1,138), the heaviest cape (Frost 744) and the worst armor tier, which is Chain for every class (each tier at its 3,200 cap).

| Class | Coverage worst | Gearclear (same part) | Gearclear (other parts) | Poseclip worst | Tris / 3,800 | Texels | Weld | Match rig / 10,500 |
|---|---|---|---|---|---|---|---|---|
| Brawler | 1 px | 0 in front, 0 pokes; 3,523 samples under gear, margin ≥0.0049 | 0 sinks, worst 0.018 | 0.0190 | 1,628 | 100.4 | 4.1% | 7,627 |
| Builder | 1 px | 0 in front, 0 pokes; 9,472 samples, margin ≥0.0050 | 0 sinks, worst 0.018 | 0.0180 | 1,938 | 94.5 | 4.8% | 7,559 |
| Miner | 1 px | 0 in front, 0 pokes; 941 samples, margin ≥0.0050 | 0 sinks, worst 0.018 | 0.0194 | 2,188 | 92.6 | 4.0% | 8,484 |
| Scout | 1 px | 0 in front, 0 pokes; 10,892 samples, margin ≥0.0143 | 0 sinks, worst 0.016 | 0.0180 | 2,372 | 94.4 | 4.8% | 7,850 |
| Knight | 1 px | 0 in front, 0 pokes; 6,481 samples, margin ≥0.0086 | 0 sinks, worst 0.020 | 0.0197 | 1,780 | 95.2 | 3.9% | 8,357 |
| Forager | 3 px | 0 in front, 0 pokes; 7,792 samples, margin ≥0.0106 | 0 sinks, worst 0.019 | 0.0190 | 1,488 | 100.4 | 4.2% | 7,377 |
| Medic | 1 px | 0 in front, 0 pokes; 2,866 samples, margin ≥0.0030 | 0 sinks, worst 0.019 | 0.0186 | 1,810 | 100.4 | 4.2% | 7,738 |
| Tank | 1 px | 0 in front, 0 pokes; 16,474 samples, margin ≥0.0040 | 0 sinks, worst 0.017 | 0.0180 | 2,388 | 94.7 | 3.2% | 9,320 |

- Where each class's closest poseclip point is:
  - Brawler and Forager: the left sleeve against the top at idle.
  - Builder, Scout and Tank: the right trouser leg's top against the hand at the end of the run.
  - Miner: the left sleeve against the torso, jumping.
  - Knight: the back of the top against a sprinting, tilting head.
  - Medic: the right trouser leg against the top, jumping.
  - Every class hangs only 0.012 below the hip (cap 0.25).
- Glow is none on all eight outfits (allowed: they are Rare or Epic).
- Team colours (dominant colour, its nearest team colour, delta E 2000; a clash would be under 15):

| Class | Dominant colour | Nearest team colour | Delta E |
|---|---|---|---|
| Brawler | #353B55 | Gray | 47.2 |
| Builder | #9A6436 | Green | 32.3 |
| Miner | #3F4A5E | Gray | 37.5 |
| Scout | #5A7438 | Green | 38.1 |
| Knight | #6A2A36 | Blue | 30.4 |
| Forager | #A88236 | Green | 24.2 |
| Medic | #2F6A60 | Gray | 23.3 |
| Tank | #3C3C44 | Gray | 47.6 |

- The bare body's own clip into a garment is reported, not judged. Per class, the worst is 0.019-0.029, the highest being the Knight and Tank torso against a sprinting thigh or tilting head.

PRINCIPLES CHECK:
- 1 World first: PASS — wearables live on the character (hub, dressing room, match). The spec adds no panel, only the try-on, wear and reveal moments on the existing Locker.
- 2 Show, don't tell: PASS — every item on the board is a picture: 16 hats, 14 capes, and 8 outfits with 5 views each. The round-1 "named cards" are all modelled now.
- 3 Every action answers back: PASS — try-on and wear each have a sound key (WearCloth, WearMetal, WearRare), a motion token and a rarity flash. Cape rows settle one after another, and capes swing with speed. Nothing is built in Studio yet.
- 4 One clear goal: PASS — the board opens with Aiden's five answers and a four-item approve list. Each outfit block ends in "yes / redo?".
- 5 The fair is alive: PASS — hinged capes swing on walk and run, and every Mythic keeps one moving part (Prism Halo's crystals turn on their own `_Spin` MeshPart). Mythic effects come from the effects board.
- 6 Players' words: PASS — names, rarities, chests and plain descriptions on every card; poseclip results are worded "the left sleeve against the top, standing". Engine terms (triangles, px/stud, delta E) appear only in Aiden's number lines and the budget table.
- 7 Phone first: RISK — the board reuses round 1's page CSS, which was checked at 375 px, and the structure checks out: 84 images all present, each at most 21 KB, the wide tables in scroll boxes. The built-in browser cannot open a local file, so no 375 px look was taken this round.
- 8 Calm, kind and honest: PASS — no timers or scarcity, and no prices proposed.
  - The Medic's mark is a herb sprig (never a cross), the Brawler's back patch is a star in a ring, and the Banner Cape carries the game's own round-oak device (no real-world flag or crest).
  - Nothing is scary. The Champion Bundle's gem amount and price are left to the pricing gate.
- 9 Test hooks never shape the UI: PASS — stable keys in the manifests (`W1_Outfit_<Class>_<Skin>_<Piece>`, `_Row<n>`, `_Spin`). No UI was built.

HANDOFF:
- none (board)

ISSUES:
#1 [MEDIUM]: The effects agent may hold round-1 copies of its hosts
Location: art/kit/fx/mythic/hosts/ (the effects agent's copies) against art/kit/wear/capes/wear-capes.fbx and art/kit/wear/hats/wear-hats.fbx
Expected: hosts with the round-2 exports   Actual: the capes now import as `<key>` + `_Row1`..`_Row5` (+ `_Row<n>_Glow`); the Prism Halo has `_Spin`; the cells moved (four capes and hats a sheet, new order); and each item has its own items/<key>.png and .fbx
Impact: an effect attached to the old single cape mesh or to the old sheet layout would sit wrong
Fix: Game Master — have the effects agent re-copy the four hosts (W0B_Hat_FlameHalo, W1_Hat_PrismHalo, W0_Cape_Starfall, W0_Cape_Void) from art/kit/wear/*/items/ and the manifests' "hinged" and "spin" rows

#2 [MEDIUM]: gearclear cannot hold the brief's literal "no outfit vertex inside a gear's volume"
Location: tools/kit/make_wear.py gearclear_class
Expected: the literal rule   Actual: the frozen gear's inner faces sit 0.004 inside the skin, so any garment under gear is inside its volume
- The check instead keeps every outfit sample under a gear at least 0.002 below the gear's outer face, and never in front of it.
- It leaves out downward-facing undersides and the 0.012 chamfered corners of a part's vertical edges, because both gear and garment are cut at 45 degrees there.
- Across parts it fails only where gear sinks more than 0.02 into the garment layer.
- At the thinnest gear (the Brawler wrap at 0.018, the Medic arm band at 0.008-0.015), the corners are left to the coverage renders.
Impact: corner slivers under thin gear are judged by eye at the W stills, not by the ray test
Fix: Game Master / architect — accept the method (it is written into checks.json and spec section 9), or ask for gear with thicker corners in a gear revision

#3 [MEDIUM]: poseclip reports, but does not judge, the bare body's own clip into a garment
Location: wear-outfits-checks.json, outfits.classes.*.poseclip.bareBodyIntoGarment
Expected: none   Actual: 0.019-0.029 per class (a sprinting thigh through a low belt, a head tilting into the top's back)
- The brief's rule is a piece passing through a body part or another piece; the forward test does that.
- A garment point buried more than 0.06 inside another part counts as hidden.
Impact: at the extreme frames of Sprint and Jump_New a garment edge can be seen where the body itself already clips
Fix: architect — accept, or tighten VIS_DEPTH and the bareBody rule in a later round

#4 [LOW]: armor tiers are not modelled, so the match rig counts every tier at its 3,200 cap
Location: make_wear.py match_rig; spec section 7
Expected: real Slice 8c triangle counts   Actual: cap used; Chain (which hides only the outfit's legs) is the worst for every class; the highest is Tank 9,320 of 10,500
Impact: none now; re-run the match rig when 8c lands
Fix: experience-designer — swap ARMOR_TIER_TRIS for the 8c manifest's numbers

#5 [LOW]: art/kit/wear holds 218 MB of outputs
Location: art/kit/wear/*/stills, */wear-*-contact.png, round1/ (17 MB), outfits/coverage/_id.png
Expected: a commit of sheets, items, FBX, manifests, checks and the board (1.1 MB)   Actual: full-resolution stills and contact sheets beside them; round-1 stills kept by the brief (W0A_*, hub-A/B-*, match-*)
Impact: repo weight if committed wholesale
Fix: Game Master — commit items/, sheets, FBX, manifests, checks, the board and make_wear.py; ignore or prune stills and contact sheets

#6 [LOW]: the hinged-row rig, the Prism Halo spin and the item UVs are proven only in Blender
Location: wear-capes-manifest.json "hinged", wear-hats-manifest.json "spin", */items/*.fbx
Expected: a Studio import with Motor6Ds (row n's Part0 = row n-1, row 1's = the collar; C0 = the pivot) and a turning `_Spin`   Actual: the FBX read back in Blender shows row origins on their pivots and item UVs inside 0..1; no Studio import
Impact: the first import at the W stills could need an axis or pivot tweak
Fix: architect — the W stills import the Champion and Starfall capes and the Prism Halo first and confirm pivots and spin

#7 [LOW]: the card camera crops the tops of the tallest hats
Location: w0r2-board img/champion-card.jpg, the hats' -card stills
Expected: the whole hat in the card view   Actual: Theme's portrait camera cuts the Champion Hat's plume and the Stargazer's tip (the board uses the head close-ups for hats)
Impact: the in-game class card may crop tall hats as well
Fix: architect — check the card framing at the W stills; nudge PortraitCamera Height if tall hats matter on the card

#8 [LOW]: kit hats seat at the head top (manifest offset 0, 0.75, 0), not at Theme.Worn.Head's voxel offsets (carried from round 1)
Location: WEAR hat rows against Theme.Worn.Head
Fix: architect — Shared.Wear reads the kit manifest's offset for kit hats

WAITING ON AIDEN:
- W0 round 2 (this board), his design gate. He decides:
  - each class outfit, yes or redo;
  - the Champion Hat and Champion Cape;
  - the 16 hats and 14 capes;
  - the Brawler's rolled sleeves.
- pricing: the Champion Bundle's gem amount and price (bundle = gems + Champion Hat + Champion Cape).
- pricing: the Class Kits split. The proposal is Knight, Scout and Medic as Kit outfits, and the other five as Rare chest drops until their kits come.
- pricing (P gate, Slice 12): the proposed rarities and pools for the 11 new hats, 4 new capes and 8 class outfits; the odds come with the pool table.

What I could not do: no Studio, upload or Import 3D (as ordered). No 375 px visual check of the board page: the built-in browser cannot open local files, so I checked the page's structure instead. There is no real armor model to count. Nothing was committed, stashed or branch-switched. I did not edit make_gear.py, kitlib, the fx tools, art/gear, art/anim or vw_anim.blend: kitlib's file times are unchanged since 16:05, and the run's frozen-file check (44 files) shows no change.

READY FOR REVIEW
