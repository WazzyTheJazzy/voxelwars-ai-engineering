# Wardrobe art kickoff (Release 2, Part B Slices 8a, 10 and 11): offline, nothing committed

Date: 2026-11-10. This was a side session of the main VoxelWars session. It did not touch Studio, `src-mirror/`, game
scripts, uploads or Creator Hub.

## 1. Slice 8a: kitlib, proved byte-identical

`tools/kit/kitlib/` was extracted from `tools/models/make_gear.py`.

| Module | Holds |
|---|---|
| `rig` | paths, mirror parsers, Poser, part halves |
| `geom` | Piece / comp, weld-safe convex solids, primitives, rings, trims, normals |
| `uv` | unfolding, cell layout, packing |
| `paint` | materials, styles, raster, AO, paint, PNG |
| `export` | digest, objects, FBX, frozen hashes |
| `stage` | render stage, contact sheets |
| `checks` | sweep, static checks, clean geometry, card clip |

**`make_gear.py` is refactored, not frozen.** It now keeps only:
- the gear's roster, recipes and stills;
- the world/42 chunk and `main()`.

It imports every moved name, so its namespace is unchanged, and hands kitlib its roster through `kitlib.configure()`.

**Proof** (`reports/v1/wardrobe-art/kitlib-proof-8a.json`; harness `tools/kit/proof_gear.py`, Blender 5.1.1 headless):
- **Same output.** The git-HEAD original and the refactored file (sha1 `29942d00…`) give:
  - every one of the 23 piece digests;
  - `digestAll` `f6734b81…`;
  - both uploaded sheets:
    - `gear_atlas_1`: pixel `d39b117d…`, file `ef57546e…`;
    - `gear_atlas_2`: pixel `617ff303…`, file `5269a4f5…`.

  Each also matches the committed `gear-manifest.json` and `uploaded-gear.json`.
- **Same intermediate results.** Layouts, check 16, check 15, check 2 texels and check 3 weld are identical between
  the two runs.
- **Same sweep.** The Scout check-5 sweep through the refactored file equals the committed result in every field
  except elapsed seconds.
- **Static check.**
  - All 259 top-level functions and classes are AST-identical to the original.
  - All 132 constants keep their values.
  - Every global name resolves in its new module.
- **Nothing written.** Nothing under `art/gear`, `art/icons` or `art/kit` was written by any proof run.
- **Pre-existing.** The committed `gear-checks.json` already records checks 5 and 14 as FAIL from the last full gear
  run. This refactor neither causes nor changes that.

**Recipe skeletons**
- **`tools/kit/make_wear.py`**
  - Covers hats, capes with drape and sway preview, and outfit sets of 5 pieces, writing to `art/kit/wear/<family>/`.
  - Each run writes:
    - the sheets and the FBX (glow split to `<key>_Glow`);
    - the manifest;
    - checks: clean geometry, budget, glow share, texels, weld.
  - With `--stills`, it also renders stills next to each item's voxel original.
- **`tools/kit/make_fx_tex.py`**
  - Covers trail textures (seamless wrap) and flipbooks, writing to `art/kit/fx/`.
  - Each run writes the emitter plans with the hub/match particle-cap check, the manifest, the checks and a contact
    sheet.

Both ran end to end before the boards started (wear about 40 s with stills; fx a few seconds).

## 2. W0 board (wearables and outfit direction)

**Board:** https://claude.ai/artifact/JRzofCtCoYShTi4Fphg8pa (private; the source is
`reports/v1/wardrobe-art/w0-board/`, with 86 JPEGs, 1.7 MB). Spec: `reports/v1/wardrobe-art/w0-spec.md`. Agent report:
`reports/v1/wardrobe-art/experience-designer-w0-board.md`. Board builder: `art/kit/wear/w0_board_build.py`.

- **Aiden's direction applied.** "Don't use voxel hats, caps, accessories, etc. Make custom models in blender."
  - Every item is a custom Blender kit model, with named parts, stitched cloth, brushed metal and baked shading.
  - The voxel originals appear only as small "before" pictures.
  - The brief's voxel-silhouette and painted-shell candidates were dropped.
- **Rendered, all by `tools/kit/make_wear.py` recipes:**
  - the 5 remade hats, in A and B;
  - the 7 remade capes, one shape, with their sway in both motions;
  - 7 of the 16 new hats and capes: Acorn Cap, Nightcap, Stargazer Hat, Antler Crown, Plaid Cloak, Thunder Cape, Void Cape;
  - 4 outfit sets (Field Hand, Trail Ranger, Champion, Stargazer), each front and back in A and B;
  - hub views (outfit, hat and cape together) and match views (Builder and Knight class gear over an outfit).

  The other 9 new items are named cards, marked "render after pick".
- **Checks, confirmed by the Game Master from the run's own JSON.** Clean geometry, budget, glow, texels and weld PASS
  for all three families.

  | Family | Pieces | Range | Cap |
  |---|---|---|---|
  | Hats | 14 | 294-1,346 triangles | 1,500 |
  | Capes | 10 | 464-606 triangles | 1,000 |
  | Outfit sets | 40 (8 sets) | 1,492-2,729 triangles a set | 3,800 |

  - Glow at most 5.1% (Flame Halo B, against the Mythic cap of 12%).
  - Lowest card density 76.8 px/stud (floor 75).
  - Frozen gear files unchanged. kitlib and `make_gear.py` are untouched (same sha1 as the proof).
- **Open items from the agent** (for Slice 10):
  - B's skirts and robes ride the torso and pass through the legs at a run. If B is picked, they need a hip bone or a
    split onto the legs.
  - Upload one image per hat, cape or outfit, not packed sheets. That keeps an 8-player match near 70 MB of the 150 MB
    budget.
  - A skinned cape export is still to build if motion A is picked.
  - Kit hats seat at the head top. `Shared.Wear` must read the kit manifest's offset, not the voxel `Worn.Head` table.
  - The Flame Halo rests on the head; a support band would let it float.
  - `art/kit/wear/` holds 139 MB, mostly full-size stills and contact sheets. Commit only the sheets, FBX, manifests,
    checks and board.

## 3. F0 storyboard (trails, KillFx, Aura, WinFx)

**Board:** https://claude.ai/artifact/XtnhBNVwyDAETsFdW19q6M (private; the source is
`reports/v1/wardrobe-art/f0-board/`, with 56 JPEGs, 3.8 MB). Spec: `reports/v1/wardrobe-art/f0-spec.md`. Agent report:
`reports/v1/wardrobe-art/experience-designer-f0-board.md`.

- **Content.**
  - 10 textured trails: 5 upgraded, plus 5 new (Soap Bubbles, Snow Flurry, Blossom, Starlight, Storm).
  - 6 KillFx: Poof, Confetti Pop, Leaf Pile, Pumpkin Pop, Thunderclap, Starburst.
  - 5 Auras: Fireflies, Leaf Swirl, Frost Ring, Hearth Glow, Void Ring.
  - 5 WinFx: Confetti Shower, Fireworks, Gold Rush, Victory Beam, Starfall Crown.

  Every item is shown in timed frames on the game's own rig and clips, rendered in Blender headless by the new
  `tools/kit/render_fx_board.py`. These are pre-Studio approximations, and the board says so.
- **Two directions, both non-voxel** (Aiden's "no voxel" direction arrived mid-run, and the blocky option was dropped):
  - A "Crisp Cut": clean stylised shapes, with inked edges and no halos.
  - B "Glow Forge": soft painterly glow.
- **Checks, rerun by the Game Master** (`make_fx_tex.py`, 50 textures): seam PASS, caps A PASS, caps B PASS, rules PASS.

  | Direction | Hub, live of 120 (low-end of 60) | Match, live of 80 (low-end of 40) |
  |---|---|---|
  | A | 109 (42.1) | 67 (24) |
  | B | 117 (43.1) | 74 (25) |

- **Texture memory:** all 25 effect textures together are 13.0 MB uncompressed, against the 150 MB scene budget.
- **Open items from the agent** (for Slice 11, not blocking the pick):
  - Particle Size scale is unproven until an F capture.
  - Is the hub's 120 cap cosmetic-only, beside `HubWorldFx` `ParticleCap` 250?
  - Textured trails need new attachment and sequence rules in the Slice 11 code.
  - The KillFx rate limit (one per killer every 0.5 s; each client plays at most 2) needs a home in the blueprint.
  - `art/kit/fx/board/` holds 45 MB of PNG frames that can be regenerated. Leave it uncommitted or git-ignore it.
    Commit only the textures, the JSON and the board's JPEGs.

## 4. What Aiden must choose

On both boards he can mix A and B per row.

**W0 (wearables): https://claude.ai/artifact/JRzofCtCoYShTi4Fphg8pa**
1. **Hat look:** A "Fitted kit" (hugs the head like the class gear) or B "Storybook" (bigger, curvier, more character).
2. **Cape motion:** A one skinned mesh on bones (a smooth bend) or B five rows on hinges (a stepped flap).
3. **Outfit build:** A "Fitted kit" (close layers, belts, hardware) or B "Loose drape" (skirts, puffs, flares; clips at
   a run unless fixed).
4. **New items:** the proposed names, rarities and chests, as they are or changed before the P gate. The 9 named-only
   items are modelled after the pick.
5. **Texture memory:** upload one image per item (recommended), and keep 512 cells for Common hats, since 256 cells fall
   under the 75 px floor.
6. **Outfits in matches:** they hide under class gear (the rule today). Fine, or should the hub be their stage?
7. **Champion Bundle (pricing gate):** the Champion set is the proposed Epic ProductOnly set. Should its hat or cape go
   in the bundle too?

**F0 (effects): https://claude.ai/artifact/XtnhBNVwyDAETsFdW19q6M**
1. **Look:** A "Crisp Cut" or B "Glow Forge".
2. **KillFx tone:** A a playful pop or B a heroic burst.
3. **Aura loudness:** A a quiet ring and motes on everyone, or B full body (full on you and the 2 nearest players).
4. **Trail shape:** A ribbon only, or B ribbon plus 2-4 particles from Rare up.
5. **Trail width:** rising with rarity (1.6 to 2.2 studs), or one width for all.
6. **KillFx on bot kills:** yes or no.
7. **Pools and pricing:** the size of the 21 new rows (5 trails, 6 KillFx, 5 Aura, 5 WinFx), whether Snow Flurry waits
   for a winter season, and whether any set (Void, Star, Storm) becomes a season or Robux set.

**Aiden's W0 answers (2026-11-10; full table in `w0-spec.md` section 11):**
- Hats B Storybook; capes B hinged rows.
- Outfits: the round-1 sets did not wrap the back, so they looked like cut-out pieces. Outfits become class-specific,
  one custom outfit per class, closed all the way round. More classes and skins come later as rows.
- Cells: the Game Master decides. One 512 image per hat and cape, one 1024 image per outfit, and 512 kept for Common
  hats.
- Champion Bundle: gems, a Champion Hat and a Champion Cape, with no outfit set. The gem amount and the price are still
  his pricing gate.
- Mythic items (Flame Halo, Prism Halo, Starfall Cape, Void Cape) each get a unique themed effect on the hat or cape,
  as he referenced TF2's unusual hats.
- Texture quality: fine.
- F0: no answer yet.

**Round 2, wearables: https://claude.ai/artifact/KDT9wSrzGsACwvtYJYhHcU** (private; the source is
`reports/v1/wardrobe-art/w0r2-board/`. Brief `w0r2-brief.md`; spec `w0-spec.md` sections 1-10 rewritten, section 11
byte-identical; report `experience-designer-w0r2-board.md`.)
- **Class outfits, one per class, each a closed garment under that class's unchanged gear:**

  | Class | Outfit | Round-2 proposal | Decided 2026-11-11 |
  |---|---|---|---|
  | Brawler | Scrapper's Gi | Rare, Wood + Gem | Epic, Brawler Kit only |
  | Builder | Site Overalls | Rare, Wood + Gem | Epic, Builder Kit only |
  | Miner | Lamplight Coveralls | Rare, Wood + Gem | Epic, Miner Kit only |
  | Scout | Trail Ranger | Epic, Scout Kit | Epic, Scout Kit only |
  | Knight | Squire's Gambeson | Epic, Knight Kit | Epic, Knight Kit only |
  | Forager | Hedgerow Smock | Rare, Wood + Gem | Epic, Forager Kit only |
  | Medic | Field Medic | Epic, Medic Kit | Epic, Medic Kit only |
  | Tank | Bulwark Brigandine | Rare, Wood + Gem | Epic, Tank Kit only |

  Outfit rows are `W1_Outfit_<Class>_<Skin>_<Piece>`, so new skins and classes are rows.
- **New checks, all PASS for every class:**
  - coverage: no bare body from 11 views at 5 poses, with gear and alone; at most 3 edge pixels against a tolerance
    of 6;
  - gearclear: no outfit surface comes through the gear;
  - poseclip: nothing clips more than 0.02 studs over 80 frames, and nothing hangs more than 0.012 below the hip.
- **Budgets:** 1,488-2,388 triangles of 3,800. Match rig 7,377-9,320 of 10,500 (every armor tier at its cap until 8c
  lands). Team colours are at least delta E 23 away.
- **Storybook finals:** all 16 hats (Champion Hat added) and all 14 capes (Champion Cape added).
  - Every cape exports as a collar plus five hinged rows (`_Row1` to `_Row5`), with each origin on its pivot.
  - Prism Halo has a turning `_Spin` part.
  - Each item has its own image (512 a hat or cape, 1024 an outfit) and FBX. Each image equals its sheet cell pixel
    for pixel.
- **Checks rerun by the Game Master** (`make_wear.py --family all` into scratch, 15.7 min): every family PASS. The
  checks JSON equals the agent's except the stills list (no `--stills` in the rerun). All 54 sheet and item images
  are byte-identical. Frozen files: 44, none changed. kitlib is untouched, and `make_gear.py` is still `29942d00…`.
- **Aiden's answers (2026-11-11, relayed by the main session; `w0-spec.md` section 12):** "make every class outfit a
  kit outfit. Keep brawlers forearms. Gems should be 250. I like the list I will want to add more later"
  - All eight outfits are accepted. Each is its class's Class Kit outfit: Epic, kit only, in no chest
    (`CLASS_OUTFITS` in `make_wear.py`). Every class now needs a Kit, and when the Kits ship is still open.
  - The Brawler keeps the rolled sleeves.
  - Champion Bundle: 250 Gems + Champion Hat + Champion Cape. Its Robux price is still the pricing gate.
  - The 16 hats and 14 capes are approved as listed. New ones are new rows (`w0-spec.md` section 9 says what a row
    needs).
  - Chest pools for the pool table (live cosmetics plus the new hats and capes, without the F0 proposals): Wood 30
    items (Common 10, Uncommon 9, Rare 9, Epic 2), Gem 35 (Uncommon 2, Rare 9, Epic 9, Legendary 9, Mythic 6). With
    the five Rare outfits these had been 35 and 40. The odds come with the pool table.
  - The board shows these as decided (version 2, same link), with the pool counts.
  - **Game Master rerun with the decided rows** (`make_wear.py --stills`, all families, into `art/kit/wear/`):
    - every check PASS for all three families;
    - the outfits manifest changed only in rarity, pool and kitOutfit on the five former chest outfits' 25 pieces;
    - the outfits checks changed only in those pieces' glow cap (0 to 4%; none has glow);
    - every sheet and item image is byte-identical, all 281 stills are pixel-identical, and the 84 board images are
      byte-identical;
    - the FBX files differ only in their export time and per-run object ids;
    - the 44 frozen files are unchanged, and `make_gear.py` is still `29942d00…`.
- **Kits in Release 2** (Aiden, 2026-11-11, asked whether the Kits go on sale with Release 2 or the outfits wait).
  - Every manifest row now carries `source`, in the live schema's terms (`Crates`, `ProductOnly`, the pack's `Owns`).
  - The class outfits carry `ClassKit` with their `classId` (the live `MetaConfig.Classes` Id), `only` true and no chests.
  - The Champion Hat and Cape carry `Bundle` (the Champion Bundle), `only` true and no chests.
  - The Starter Cape carries `Pack`, with the live key `Starter`. Every other hat and cape carries `Chest`, with its proposed chests.
  - A new `sources` check fails:
    - a pool it cannot read;
    - a chest row its chest cannot roll;
    - a Kit for an unknown class;
    - an outfit in another class's Kit;
    - a Kit outfit with any other source.

    Six bad test rows each tripped it.
  - The Kits' and the bundle's Packs keys are left for the architect's Kits spec.
  - **Rerun** (all families, `--stills`):
    - every check PASS, `sources` included;
    - the manifests changed only by the new `classId` and `source` on every piece, the checks only by the `sources`
      block;
    - every sheet and item image is byte-identical, and the FBX files are the same size;
    - 280 of 281 stills are pixel-identical; the Nightcap's back view has one pixel one level off (render noise, not on
      the board);
    - the 84 board images are unchanged, and the board is republished as version 3 (the Kits decision and `sources PASS`);
    - the 44 frozen files are unchanged.
- **Still open:** rarities, pools and odds (P gate); what a Kit holds (the Kits spec); the Champion Bundle's and the
  Kits' prices.
- **For the architect:**
  - Studio import of the hinged-row Motor6D chain and the `_Spin` part;
  - kit hats seat at the manifest offset, not `Theme.Worn.Head`;
  - the card camera crops tall hats;
  - the gearclear method under thin gear;
  - the bare-body clip at extreme sprint and jump frames;
  - rerun the match rig when 8c lands.

**Round 2, Mythic effects: https://claude.ai/artifact/AWmSX2VAXRRM2W3mm9D8K4** (private; the source is
`reports/v1/wardrobe-art/mythic-board/`. Spec `mythic-fx-spec.md`; report `experience-designer-mythic-board.md`.)
- **The effects:**
  - Flame Halo: Ember Spiral.
  - Prism Halo: Prism Rays.
  - Starfall Cape: Meteor Shower.
  - Void Cape: Starwell.

  Each has one large soft body (a heat haze, a light corona, a band of night sky, a star well) with small particles in
  and around it.
- **The first build was sent back** as too small for Aiden's reference. The redo reaches 1.5-2.0 studs above the hat
  and 1.6-2.1 head widths across, with the same particle budget.
- **Checks rerun by the Game Master** (scratch output): Mythic rules PASS; caps PASS in both F0 looks. Hub floor
  108.2 (A) and 117.2 (B) of 120; match fighting 70.2 and 76.2 of 80. All 16 Mythic textures are byte-identical to the
  rerun, and F0's 50 textures and its board are untouched.
- **Aiden chooses:**
  - each effect, yes or change;
  - matches: the quiet tier on you and the nearest wearer (proposed), or full, which needs the match cap at about 106;
  - two Mythic items at once: the hat's plays (proposed), or a hat / cape switch;
  - the names.
- **For the architect:**
  - the dressing-room pause (without it the hub cap must reach about 160);
  - one nearest-player ranking for both aura and Mythic.
- **For the F captures:** Meteor Shower reads only partly at 30 studs, and the heat is faint on the warm hall.
- **Approved by Aiden (2026-11-10, relayed by the main session):** "Bigger works, I like the Mythic effects. Let's add
  weaker effects for legendary items as well."
  - The four effects are frozen at the published size.
  - The match rule, the two-Mythic rule and the names are not answered yet.
  - Next: a Legendary tier (`legendary-fx-brief.md`), on Crown, Ember Lantern Crown, Phoenix Cape and Thunder Cape.

**Round 2, Legendary effects: https://claude.ai/artifact/TgD12ppDs8JsZdkicdKaff** (private; the source is
`reports/v1/wardrobe-art/legendary-board/`. Spec `mythic-fx-spec.md` section 11; report
`experience-designer-legendary-board.md`.)
- **The effects:**
  - Crown: Gilded Gleam.
  - Ember Lantern Crown: Lantern Drift. It is designed and checked, but its picture is pending: the hat is not exported
    yet.
  - Phoenix Cape: Firefeathers.
  - Thunder Cape: Static Crackle.
- **The step down from Mythic:** each effect is one small accent (at most 45% of the Mythic body's size), at most 2
  emitters and at most 6 live particles. That is about half a Mythic effect, with 3-6 particles visible in every frame.
- **The first build was sent back** as too faint.
- **Legendary rows with no effect** (said on the board): the UI slots (Gold name, Legend title, Ember frame, Thunder
  kill message) and the F0 effect rows.
- **Checks rerun by the Game Master** (scratch output):
  - Legendary rules PASS.
  - Caps A and B PASS with Mythic and Legendary worn together. The worst case is still all-Mythic: hub 108.2 / 117.2
    of 120, match 70.2 / 76.2 of 80.
  - A full 8-player match with everyone wearing Legendary costs 65.8 (A) and 71.8 (B) of 80 under the shared rule, and
    109.6 and 115.6 with no LOD.
  - All 12 Legendary textures are equal to the rerun. Mythic's 16 textures and its checks equal the approved round. F0's
    50 files and the F0 and Mythic boards are unchanged.
- **Aiden chooses:** each effect, yes or change; the Legendary LOD (the Mythic rule and ranking, proposed); the names.
- **Lantern Drift is rendered** on the exported Ember Lantern Crown (board version 2, same link):
  - 0.86 studs above the hat, 1.25 head widths, 5.3 / 1.9 live;
  - 4-6 visible particles in every frame.

  The Game Master reran the checks:
  - all 12 Legendary textures equal the rerun;
  - Gilded Gleam, Firefeathers and Static Crackle's rows are unchanged;
  - Mythic and F0 are unchanged.
- **Approved by Aiden (2026-11-11, relayed by the main session):** "Yes to both" (this board and an unrelated product ask).
  - The four effects are frozen at the published size: Crown Gilded Gleam, Ember Lantern Crown Lantern Drift, Phoenix Cape
    Firefeathers, Thunder Cape Static Crackle.
  - LOD: the Mythic rule with one shared nearest-player ranking. The names are unchanged.
  - Still open for the architect: the one-effect-a-player order.
  - **The lock:**
    - `art/kit/fx/frozen.json` pins both approved tiers by sha1: Legendary's 27 files plus its board's 43, and Mythic's 43 plus 30.
    - `make_fx_tex.py` refuses to write a frozen tier's folder, and `render_fx_board.py` refuses its board (exit 3).
    - A rerun goes to `--out` / `--board <folder>` and must equal the frozen files. `-- --frozen all` checks them all.
  - The board is marked approved and locked on the same link (version 3).
  - Mythic's own board page is unchanged; it is pinned as published.

**After the picks (Aiden's gates, unchanged):**
- the W stills and F Studio captures;
- the P pool table and odds (ask 18);
- uploads, Import 3D and Studio saves;
- the Release 2 publish.

## Files this session wrote (nothing committed)

- **Tools:**
  - `tools/kit/kitlib/` (8 files);
  - `tools/kit/proof_gear.py`;
  - `tools/kit/make_wear.py`;
  - `tools/kit/make_fx_tex.py`;
  - `tools/kit/render_fx_board.py`;
  - `tools/models/make_gear.py` (refactored, proved identical).
- **Art:** `art/kit/wear/` (218 MB after round 2, mostly stills, contact sheets and `round1/`) and `art/kit/fx/`
  (150 MB, mostly the regenerable frames in `fx/board/`, `fx/mythic/board/` and `fx/legendary/board/`, plus the
  host copies). Before a commit, prune or git-ignore the stills, contact sheets, frame folders and host copies.

  Commit:
  - the tools;
  - the sheets, `items/`, FBX, manifests and checks;
  - the textures and their JSON;
  - `art/kit/fx/frozen.json` (the approved tiers' pins; it pins the host copies too, so commit those or re-pin);
  - each `hosts-manifest.json`;
  - the four board folders (about 9 MB together).
- **Reports:** `reports/v1/wardrobe-art/` (briefs, specs, agent reports, both boards, `kitlib-proof-8a.json`) and this
  file.
