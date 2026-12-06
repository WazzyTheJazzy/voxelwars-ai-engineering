# W0 round 2 brief: class outfits, Storybook finals, hinged capes, Champion kit

Release 2 "Wardrobe", Part B Slice 10. Game folder: `T-Interactive/games/voxelwars/` (paths below are relative to it).
Round 1: board `reports/v1/wardrobe-art/w0-board/index.html` (images in `img/`), spec `reports/v1/wardrobe-art/w0-spec.md`,
report `reports/v1/wardrobe-art/experience-designer-w0-board.md`, recipes in `tools/kit/make_wear.py`, outputs in `art/kit/wear/`.

## What Aiden said about round 1 (2026-11-10)
"Hat and Cape I prefer B. Outfits didn't fully wrap on the backside so it looked more like rip off clothes rather than
actual fits. Texture quality looked fine. We shall see what it looks like in game. You decide on the cells. Outfits are
class specific. We want custom outfits for each class. Later on I want to add different classes that can then have even
more skins etc. Champion kit should include gems, cape, and hat."

The full answer table is `w0-spec.md` section 11. In short:
- **Hats: B Storybook.** Every hat, remade and new, is built in B.
- **Capes: B hinged rows.** Five rigid rows on Motor6D hinges.
- **Outfits failed on the wrap.** Look at `w0-board/img/outfit-*-back.jpg` and `match-*-back.jpg`: the shirt is a panel
  with skin and the default teal shirt showing at the sides, the shoulder tops and the arms; sleeves are short pads.
  They read as pieces stuck on, not clothes.
- **Outfits are class-specific.** One custom outfit per class.
- **Cells (decided by the Game Master):** each hat and cape is its own 512 image; each outfit its own 1024 image; Common
  and Uncommon hats keep 512.
- **Champion Bundle:** gems + a Champion Hat + a Champion Cape. No outfit set. The gem amount and price are Aiden's
  pricing gate; do not propose a price.

A second agent builds the Mythic effects at the same time (`mythic-fx-brief.md`). It reads your Mythic hosts; see
"Running beside the effects agent" below.

## 1. Class outfits: one per class, 8 in all
Classes (`CLASS_ORDER` in `tools/models/make_gear.py`): Brawler, Builder, Miner, Scout, Knight, Forager, Medic, Tank.
Their class gear (frozen; `art/gear/gear-manifest.json`, `art/gear/gear.blend`, stills `art/gear/gear-*.png`; read only):

| Class | Gear (slot, triangles) | Gear total |
|---|---|---|
| Brawler | Sash (Belt 780), WrapL (ForearmL 1,117), Headband (Head 944) | 2,841 |
| Builder | ToolBelt (Belt 1,003), GloveL (ForearmL 522), Cap (Head 798) | 2,323 |
| Miner | OreSack (Belt 960), Lantern (ForearmL 1,138), HardHat (Head 734) | 2,832 |
| Scout | Neckerchief (Chest 464), CompassBracer (ForearmL 1,184), Goggles (Head 823) | 2,471 |
| Knight | Shield (ForearmL 1,388), Pauldron (ShoulderR 983) | 2,371 |
| Forager | ForageBasket (Belt 785), LeafMantle (ShoulderR 864), Bandana (Head 642) | 2,291 |
| Medic | MedBelt (Belt 1,072), ArmBand (UpperArmR 598), HeadMirror (Head 859) | 2,529 |
| Tank | PauldronR (ShoulderR 932), PauldronL (ShoulderL 932), GauntletL (ForearmL 886) | 2,750 |

For each class, design one outfit (torso, left and right arm, left and right leg; R6 parts, `kitlib.rig.HALVES`) that is
that class's clothes. It extends the class's job and its gear's palette and materials. It is not a costume of another
job. The round-1 themes may be reused where they fit (Trail Ranger for the Scout, Field Hand for the Forager or Builder,
Stargazer, and so on); the Champion outfit set is dropped.

**The rules that fix round 1:**
1. **Closed all the way round.** Every garment is a closed shell around its part:
   - Torso: front, back, both sides and the shoulder tops. Only the neck opening under the head is left.
   - Arms: closed sleeves down to a finished cuff. The hand, the bottom 0.35 studs of the arm block, may show. Shoulder
     tops are covered.
   - Legs: closed down to boots that cover the foot.

   No body skin and no default voxel shirt or jeans may show anywhere else. A deliberate bare forearm (a Brawler's
   rolled sleeve, say) is allowed only as a finished hem, and the caption names it.
2. **The back is designed as much as the front:** back panels, yokes, seams, and belts and straps that go all the way
   round. Show the back on the board for every outfit.
3. **It fits under its class gear and shows with it in a match.** The gear stays exactly as it is and sits on top.
   - No outfit surface may come through a gear piece in any pose.
   - The outfit and the gear read as one designed look.
   - The class must still read at a glance from its gear and silhouette: the outfit supports, never hides or competes.
4. **It moves with the body.** Pieces ride their R6 part. Nothing riding the torso hangs more than 0.25 studs below the
   hip line: that was round 1's run clip. Coat tails and skirts are split onto the legs.
   - At the idle, walk, run and jump poses of the rig's clips (`art/blender/vw_anim.blend`, read only), no piece passes
     through another body part or another piece beyond 0.02 studs.
5. **Storybook character to match the B hats:** rounded and bevelled, a little chunky, with real materials (stitched
   cloth, leather, brushed metal). It is not round 1's loose drape.
6. **Team colours.** Find the game's team colours (grep `src-mirror/` read only, e.g. Theme / MetaConfig). Keep each
   outfit's dominant colour clearly away from them, or name the clash in the open items.

**New automated checks in `make_wear.py`** (run with the outfits family, all must PASS without `--draft`):
- **`coverage`:** ID-mask renders, with each body part a flat colour, the outfit black and the gear grey.
  - Render from 8 directions around the body plus top and low views, at the idle, walk, run and jump poses.
  - Count body pixels outside the allowed zones (head, hands, and any named hem).
  - PASS is 0, with a tolerance of a few silhouette-edge pixels that you state.
  - Write the per-class numbers to the checks JSON.
- **`gearclear`:** at the same poses, no outfit vertex lies inside a gear piece's volume, or in front of the gear's
  outer surface where the gear covers it. You choose the method and say it.
- **`poseclip`:** rule 4 above, as a measured check.
- The existing checks (16 clean, budget, glow, texels, weld) stay.

**Budgets:**
- Outfit set: at most 3,800 triangles, one 1024 image.
- Per class, also report the match rig and keep it within 10,500 triangles: class gear + the outfit + the heaviest hat
  + the heaviest cape + the worst armor tier. Armor tiers (Slice 8c, cap 3,200): Chain is leggings and boots; Iron adds
  a breastplate; Diamond adds pauldrons. Armor hides the outfit pieces it covers, and a worn hat replaces the class's
  Head gear.
- If a class goes over, trim its outfit and say so.

**Names and pools:** propose a name and rarity for each class outfit, and where it comes from. The plan's Class Kits
product (`~/.claude/plans/typed-imagining-dragon.md` Part C) bundles "outfit set + class item skins + class VFX + title",
so propose which outfit is that class's Kit outfit. These are proposals for the P gate and pricing; no prices.

**Built for more later:**
- An outfit row carries its class (`cls`) and a skin name: `W1_Outfit_<Class>_<Skin>_<Piece>`.
- More skins per class, and new classes, are new rows with no new code.
- Say in the spec what a new class needs: its gear, its row and its checks.

## 2. Storybook (B) finals for every hat, B hinged capes, and the Champion kit
- **Hats in B:**
  - Keep the five remakes' W0B rows (Pumpkin Hat, Beanie, Knight Helm, Crown, Flame Halo).
  - Redo in B the four new hats round 1 drew in A: Acorn Cap, Nightcap, Stargazer Hat, Antler Crown.
  - Model in B the six named cards: Straw Sun Hat, Bolete Cap, Trapper Hat, Captain's Tricorn, Ember Lantern Crown,
    Prism Halo.
  - Add a new **Champion Hat** (Epic, ProductOnly, the Champion Bundle). Use the round-1 Champion palette (royal blue,
    cream, gold) at Epic glow (at most 4%).
- **Prism Halo first.** The effects agent is waiting for it. Build `W1_Hat_PrismHalo` (Mythic, Gem) before anything
  else: crystals round a silver support band so it is not a floating island (check 16), plus one animated element
  (the crystals slowly turn). Run the hats family and confirm its FBX, sheet and manifest entry exist. Then go on.
- **Capes:**
  - Keep the seven remakes and Plaid Cloak, Thunder and Void as they are.
  - Model Patchwork Cape (Common, Wood), Banner Cape (Rare, Wood + Gem) and Frost Cape (Epic, Gem).
  - Add a new **Champion Cape** (Epic, ProductOnly) to match the Champion Hat.
  - Banner Cape: no real-world flag, crest or insignia.
- **Hinged-row export (cape motion B):**
  - The FBX of each cape splits into 5 row meshes, `<key>_Row1` to `_Row5`, plus `<key>_Glow` pieces per row where a
    row has glow.
  - Each row's origin is at its hinge pivot. The manifest records each row's pivot, length and widths in the cape frame
    (cape joint (0, 1.125, 0.47) on the torso).
  - Show the hinged sway (-6, 20, 60 degrees and running from behind) for the Champion Cape and one new cape.
- **One image per item:**
  - Export each hat and cape to its own 512 PNG, with UVs remapped from its packed cell.
  - Export each outfit to its own 1024 PNG.
  - Prove the texel floor (75 px a stud) on the per-item images.
  - The packed sheets may stay as working files.

## 3. Board, spec, report
- **Board:** `reports/v1/wardrobe-art/w0r2-board/index.html` plus `img/`. It follows round 1's page rules:
  - one self-contained page, inline CSS, readable on a phone held upright;
  - JPEG or PNG images, at most 300 KB each and 8 MB in all;
  - a plain-words caption under every image.

  Order:
  1. Top: "What you said" (the five answers in one short list), then "What you are approving now":
     - each class outfit, yes or redo;
     - the Champion Hat and Cape;
     - the B finals;
     - new names, rarities and pools (P-gate proposals).
  2. Class outfits, one block per class. Each block shows:
     - the outfit alone, front and back;
     - the outfit under its class gear, front and back (the match view);
     - one 3/4 view at the run pose;
     - its coverage, gearclear and poseclip numbers in words ("no skin from 10 views at 4 poses").
  3. Two hub views (outfit + hat + cape in the warm dressing room, direction A, which Aiden picked).
  4. All hats in B (16: five remakes, ten new, the Champion Hat), one image each.
  5. All capes (14), one image each, with the hinged sway strip.
  6. Champion kit: hat + cape together on a character, with "Gems: amount set at pricing".
  7. Budget table: one row per item, plus a per-class match-rig row.
  8. What stays the same; open questions.

  Say plainly that these are offline renders and that the in-game look comes at the W stills.
- **Spec:** update `w0-spec.md` sections 1-10 in place to match round 2. Keep section 11 exactly as written.
- **Report:** `reports/v1/wardrobe-art/experience-designer-w0r2-board.md`, in your EXPERIENCE REPORT format.

## Tools and how the images are made
- **Recipes and helpers:** every image of a wearable is a `tools/kit/make_wear.py` render (Blender 5.1 headless,
  kitlib). Add recipes and helpers in `make_wear.py`.
- **Retiring round-1 rows:** you may stop round-1 rows from rebuilding (a `retired` flag). Do not delete their output
  files, and do not rename `W0B_Hat_FlameHalo`, `W0_Cape_Starfall` or `W0_Cape_Void` or their outputs.
- **Output:** stays in `art/kit/wear/`. Copy the board's images, resized, into the board folder.
- **Blender:**
  `"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python <script> -- <args>`.
  Run long renders in the background.

## Running beside the effects agent
- The effects agent owns `tools/kit/make_fx_tex.py`, `tools/kit/render_fx_board.py` and `art/kit/fx/`. Do not edit
  them.
- It copies its hosts from `art/kit/wear/`: `W0B_Hat_FlameHalo`, `W0_Cape_Starfall`, `W0_Cape_Void` and your
  `W1_Hat_PrismHalo`. Keep those keys and their files where they are.

## Do not
- Do not touch Roblox Studio, `src-mirror/` (reading is fine), game scripts, uploads, Creator Hub or Import 3D.
- Do not commit, stash or switch branches.
- Do not edit:
  - `tools/models/make_gear.py`, `tools/kit/kitlib/` (if kitlib lacks something, write the helper in `make_wear.py`
    and say so);
  - `art/gear/` (read only);
  - `art/anim/` and `art/blender/vw_anim.blend` (other sessions edit them; read only).
- No item copies a recognisable existing game, film or brand item, and no real-world insignia.
- Kid-safety block in `.claude/agents/luau-notes.md`: Minimal label, nothing gory.
