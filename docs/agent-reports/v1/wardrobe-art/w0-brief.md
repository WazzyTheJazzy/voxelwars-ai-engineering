# W0 brief: wearables and outfit direction (Release 2 "Wardrobe", Part B Slice 10)

W0 is Aiden's direction gate for the wearables. It comes before the W stills, and before anything is uploaded,
imported or saved. Game folder: `T-Interactive/games/voxelwars/` (all paths below are relative to it).

## What Aiden said
- 2026-11-09: swap the voxel loot and gear for Blender-modelled assets. **He liked the class gear.**
  - `art/gear/gear-look-*.jpg` are in-game captures of the class gear.
  - `art/gear/gear-4-hats.png`, `gear-5-contact.png` and `gear-7-closeups.png` are its Gate G stills.
- Outfits: "3D sets like the class gear".
- 2026-11-10: the full revamp at once: remade and new hats and capes, outfits, textured trails, effect slots and
  bigger pools. A dressing room shows them (it has its own board, not this one).
- Monetization is 16+. The most expensive single item is about R$399. Power is never sold.

## What the board covers
1. **Remakes.** 5 hats and 7 capes, with names, rarity and colour from `src-mirror/ReplicatedStorage/Shared/MetaConfig.luau`
   Cosmetics rows (1177-1468). The voxel originals are in `art/models/manifest.json` (`Head_*`, `CapeMesh_*`).
   - Hats: PumpkinHat (Common), Beanie (Common), KnightHelm (Rare), Crown (Legendary), FlameHalo (Mythic).
   - Capes: Red (Common), Autumn (Uncommon), Knight (Rare), Emerald (Epic), Phoenix (Legendary),
     Starfall (Mythic), Starter (Epic, ProductOnly: the Starter Pack's cape).
   - Capes are draped and sway.
2. **New items.** 10 hats, 6 capes and 4 outfit sets (torso, sleeves, legs). For each, propose:
   - a name and a rarity;
   - the pool: Wood chest, Gem chest, both, or ProductOnly (one Epic set is meant for a Champion Bundle).
   These are proposals only: the pool table is Slice 12's P gate.
3. **Budgets.**

   | What | Limit |
   |---|---|
   | Hat | 1,500 triangles |
   | Cape | 1,000 triangles |
   | Outfit set | 3,800 triangles |
   | Hat or cape texture | one 512 cell (a 256 cell for Common and Uncommon hats is the first saving lever) |
   | Outfit set texture | one 1024 sheet |
   | Texture memory | GraphicsTexture at most 150 MB with the dressing room open, and in an 8-player match |

4. **Rarity glow.** Glow is Neon, made as a `glow=True` component. There is none below Epic. Visible-area caps:
   Epic 4%, Legendary 8%, Mythic 12% plus one animated element. Class gear keeps its no-glow rule.
5. **Layering.**
   - In class matches: armor > class gear > outfit. An outfit piece under a class gear piece is hidden.
   - In the hub the outfit shows whole.
   - Hats always show (armor has no helmet).
   - A cape hangs over an outfit.
   - Phones cull outfit pieces beyond 90 studs.
6. **Engine facts.**
   - Rig and seats:
     - The rig is R6 (`kitlib.rig.HALVES`).
     - A cape hangs from `CapeJointC0` (0, 1.125, 0.47) on the Torso.
     - Hats seat on the head top (Theme `Worn.Head`).
   - Import and materials:
     - Pieces import as FBX MeshParts, one sheet each (TextureID).
     - Neon pieces are separate MeshParts.
   - Cape motion: bones on one skinned mesh, or hinged rows, is a real choice for Aiden. The manifest keeps the row
     pivots either way.
7. **Originality and safety.**
   - No item copies a recognisable existing game, film or brand item, and no real-world insignia.
   - Follow the kid-safety block in `.claude/agents/luau-notes.md`: Minimal content label, nothing gory.
   - It is a 16+ audience, but the label is still Minimal.

## Aiden's direction (2026-11-10, after this brief was written; it overrides the candidates below)
"Don't use voxel hats, caps, accessories, etc. Make custom models in blender."
- Every hat, cap, cape and accessory is a custom Blender model at class-gear quality, with smooth or bevelled shapes,
  real silhouettes and real drape.
- No voxel or blocky-cube styling. The "keep the voxel silhouettes" hat candidate and a painted-shell-only outfit are
  out.
- Both directions, where a choice is real, are custom-model directions.
- He picked dressing-room direction A (the warm room) on the separate dressing-room board.

## Real choices (find the real ones; these are candidates)
- **Outfit construction.**
  - Proud kit layers like the class gear: tunic panels, sleeves, boots, belts and hardware 0.05-0.1 studs off the body.
  - Or a thin painted shell (about 0.02) with a few 3D accents (collar, belt, cuffs). That keeps the blocky silhouette
    and costs fewer triangles.
- **Cape motion.** One skinned mesh with bones (a smooth bend), or hinged rows (a stepped, chunky flap).
- **Hat style.** Class-gear material realism (stitched cloth, steel, leather), or chunkier and more stylised shapes
  that keep the voxel silhouettes.

Show two directions only where the choice is real. Elsewhere show one answer and say "same in both".

## How the images are made
- Every image of a wearable is a `tools/kit/make_wear.py` render (Blender 5.1 headless, kitlib). No hand-painted or
  generated images of the items.
- Add recipes to `WEAR`, and helpers in `make_wear.py`. Direction variants are their own rows (for example a `W0A_` /
  `W0B_` group prefix), so the finals replace them later.
- `--stills` makes card, back, head and sway views plus the voxel original. Extend `stills()` freely: line-ups,
  turnarounds, an in-match view with class gear over an outfit, layering shots.
- Board items must pass check 16, budget and glow without `--draft`.
- Minimum renders:
  - all 5 remade hats;
  - all 7 remade capes, including sway frames;
  - all 4 outfit sets, front and back, and one worn with a hat and cape;
  - one outfit in a match view with its class gear over it;
  - at least 6 of the 16 new hats and capes.
  The rest are named cards with one line each, marked "render after pick".
- Output stays in `art/kit/wear/` (the default `--out`). Copy the board's images, resized, into the board folder.

## The board
- One self-contained HTML page. Inline CSS, no external scripts.
- Images go in `img/` next to it as JPEG or PNG: at most 300 KB each and 8 MB in all.
- It must read on a phone held upright.
- Top of the page: what Aiden is choosing, as a short list, then A and B.
- Every image has a caption in plain words: name, rarity, triangles, and what changed from the voxel original.
- Include a budget table per item.
- Bottom of the page: what stays the same, and the open questions.

## Do not
- Do not touch Roblox Studio, `src-mirror/`, game scripts, uploads, Creator Hub or Import 3D.
- Do not commit anything or switch branches.
- Do not edit:
  - `tools/models/make_gear.py`;
  - `tools/kit/kitlib/` (if kitlib lacks something, write the helper in `make_wear.py` and say so);
  - `tools/kit/make_fx_tex.py` (another agent owns it).
- Other sessions edit `art/anim/` and `art/blender/vw_anim.blend`: read them only.
