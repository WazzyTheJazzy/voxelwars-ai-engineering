# W0 experience spec: wearables (Release 2 "Wardrobe", Slice 10), round 2

Input for the architect (architecture-kit.md, Slice 10) and for the W stills. Round 1's board is
`reports/v1/wardrobe-art/w0-board/index.html`; Aiden's answers are section 11 (kept as written). Round 2's board is
`reports/v1/wardrobe-art/w0r2-board/index.html`; his answers to it are section 12 (2026-11-11), and the sections above it
follow them. Written in player terms. Every number comes from the final
`tools/kit/make_wear.py` run in `art/kit/wear/` (manifests and checks there). The Mythic effects are specified separately
(`mythic-fx-spec.md`, the effects agent's).

Aiden's direction, 2026-11-10: custom Blender models, never voxel hats or capes. Round 2 follows his answers: every hat in
the Storybook look (B), capes on five hinged rows (B), one closed outfit per class that wraps all the way round and sits
under that class's gear, one image per item, and a Champion kit of gems, a hat and a cape.

## 1. What the player gets

- **Clothes that fit their class.** Each of the eight classes has its own outfit that wraps the whole body (front, back,
  sides, sleeves down to the cuff, trousers into boots with soles) and sits under that class's gear, so the class still
  reads at a glance from its gear and silhouette: the Brawler's indigo gi, the Builder's overalls, the Miner's coveralls,
  the Scout's field jacket, the Knight's quilted gambeson, the Forager's smock, the Medic's tunic, the Tank's brigandine.
  Nothing of the bare body or the default voxel shirt shows, except the Brawler's forearms: both sleeves are rolled to the
  elbow on purpose (Aiden: keep them), and in a match the Brawler's wrap covers the left one. Each outfit is its class's
  **Class Kit outfit** (Epic, only in that kit); no class outfit drops from a chest.
- **Storybook hats.** All 16 hats are bigger and rounder, with more character: the five remakes keep their round-1 B look;
  ten new hats (Acorn Cap, Straw Sun Hat, Nightcap, Bolete Cap, Trapper Hat, Captain's Tricorn, Stargazer Hat, Antler
  Crown, Ember Lantern Crown, Prism Halo) and the Champion Hat.
- **Capes that flap in rows.** All 14 capes hang as five stiff rows on hinges that swing with speed.
- **A Champion kit:** 250 Gems, the Champion Hat and the Champion Cape (royal blue, cream and gold).
- **Rarity you can see.** Epic and up glow in steps; every Mythic has one moving part and, on the effects board, its own
  Mythic effect.

## 2. What Aiden picked (sections 11 and 12) and what round 2 builds

| Choice | Pick | Built |
|---|---|---|
| Hat look | B Storybook | 16 hats, all B (five W0B remakes kept, eleven W1 hats) |
| Cape motion | B hinged rows | every cape exports as `<key>_Row1`..`_Row5` (+ `_Glow` per row) and its collar `<key>` |
| Outfit build | neither: rebuild as closed garments, one per class | 8 class outfits, `W1_Outfit_<Class>_<Skin>_<Piece>` |
| Cells | Game Master's call | one 512 image a hat or cape, one 1024 image an outfit (`items/`) |
| Champion Bundle | gems + hat + cape; 250 Gems (section 12) | `W1_Hat_ChampionHat`, `W1_Cape_Champion` (Epic, ProductOnly) + 250 Gems; the Robux price at the pricing gate |
| Class outfits' source (section 12) | every class outfit a Class Kit outfit | all 8 rows Epic, `ProductOnly (<Class> Kit)`, `kitOutfit` true; none in a chest pool |
| Storybook finals (section 12) | the list as built; more later | 16 hats and 14 capes approved; new ones are new rows (section 9) |

The round-1 A hats and all round-1 outfit sets are retired (`is_retired` in make_wear.py): they no longer rebuild, their
recipes and output files are kept (`art/kit/wear/round1/` holds round 1's sheets, FBX and manifests).

## 3. The moments

| Moment | What the player sees | Hears | Motion | About how long |
|---|---|---|---|---|
| Try on in the dressing room | The item appears on the clone where it sits (a hat drops 0.15 studs onto the head; a cape unrolls row by row from the collar; an outfit settles from the shoulders down, sleeves then legs) | Soft cloth rustle for cloth, a light clink for metal, a warm chime for Epic and up | `pop` for hats; cape rows `settle` one after another (0.06 s apart); outfit `settle` | 0.2-0.5 s |
| Wear | The Wear button confirms; the item stays; the rarity colour flashes once on the card edge | Short confirm pluck | `pop` on the card | 0.2 s |
| Chest reveal of a wearable | The item turns once on the reveal plinth (hat on a head stand, cape on a hanger, outfit on a mannequin of its class), glow parts lit | Rarity sting (existing chest kit) | `ease-cam` push in, slow turn | 1.5-2.5 s |
| Idle in the hub | Capes sway gently; Mythic elements loop (Flame Halo cores flicker, Prism Halo crystals turn, Starfall trail shimmers, Void rifts breathe) and their Mythic effects play | Nothing extra | `float`-length loops | 1.2-18 s loops |
| Walk and run | Cape rows swing back with speed, settle forward when stopping | Faint cloth flap at sprint start (one-shot) | sway curve below | continuous |
| Class match | The class outfit shows under the class gear, which sits on top unchanged; armor hides the outfit pieces it covers; a worn hat replaces the class's head gear | - | - | - |

**Cape sway (hinged rows).** The hem's direction follows the character's speed: about -6 degrees settling after a stop, 20
walking, 60 running (the board's strips). The direction down the cape grows as (depth / length)^1.6, so the collar stays
put and the hem moves most; each row turns rigidly by the curve at its middle, on a Motor6D whose C0 is the row's pivot
(the manifest's `hinged.rows[].pivot`, cape frame) and whose parent is the row above (row 1's parent is the collar on the
torso). A spring with a little lag (about 0.25 s to catch up, one small overshoot) keeps it alive; no flapping faster than
3 times a second. Rows meet with an overlap (each row runs 0.04 under the next), so no gap opens at 60 degrees.

**Mythic animated elements (one each).** Flame Halo: the Neon cores pulse in size (0.92-1.08) and brightness on a 1.6 s
loop. Prism Halo: the crystals (`W1_Hat_PrismHalo_Spin`, one MeshPart) turn about the head's up axis through the hat's
seat, one turn every 18 s. Starfall Cape: the trail's brightness runs down it on a 1.2 s loop. Void Cape: the rifts breathe
dim to bright on a 2.4 s loop. Client-only, paused beyond 60 studs and on low-end devices.

## 4. Rarity look (the glow steps)

- No Neon below Epic. Epic at most 4% of the visible area, Legendary 8%, Mythic 12% plus one animated element.
- Glow parts are their own MeshParts (`<key>_Glow`; on a cape `<key>_Row<n>_Glow` or the collar's `<key>_Glow`), Material
  Neon. A turning element is its own MeshPart (`<key>_Spin`).
- Measured (share of the visible area): Crown 2.4% (Legendary); Flame Halo 5.1% (Mythic); Prism Halo 1.3% (Mythic); Stargazer Hat 0.3% (Epic); Antler Crown 2.3% (Epic); Ember Lantern Crown 4.0% (Legendary); Champion Hat 0.3% (Epic); Emerald Cape 0.2% (Epic); Phoenix Cape 0.8% (Legendary); Starfall Cape 1.7% (Mythic); Starter Cape 0.2% (Epic); Thunder Cape 2.5% (Legendary); Void Cape 1.1% (Mythic); Frost Cape 0.4% (Epic); Champion Cape 0.2% (Epic). Every one inside its step: the glow is an accent, not a lamp.
- Class outfits carry no glow (none needs it; class gear keeps its no-glow rule).

## 5. Layering

- Class matches: armor over class gear over the class outfit. The outfit now **shows under the gear** (round 1 hid an outfit
  piece on a part with gear): every outfit is made to fit under its class's frozen gear, so the gear sits on top unchanged.
  Armor hides the outfit pieces it covers (Chain: legs; Iron and Diamond: legs and torso).
- Hub: the outfit shows whole. Hats always show (armor has no helmet). A cape hangs over an outfit.
- A worn hat replaces the class's own head piece.
- Phones: outfit pieces beyond 90 studs are not drawn.

## 6. The content (the hat and cape list is approved; rarities, pools and odds are proposals for the P gate)

Class outfits (8), each its class's Class Kit outfit (Aiden, 2026-11-11): Brawler: **Scrapper's Gi**; Builder: **Site
Overalls**; Miner: **Lamplight Coveralls**; Scout: **Trail Ranger**; Knight: **Squire's Gambeson**; Forager: **Hedgerow
Smock**; Medic: **Field Medic**; Tank: **Bulwark Brigandine**. All Epic, source `ProductOnly (<Class> Kit)`, `kitOutfit`
true. None is in the Wood or Gem chest pool.

Hats (16): Pumpkin Hat (Common, Wood), Beanie (Common, Wood), Knight Helm (Rare, Wood + Gem), Crown (Legendary, Gem),
Flame Halo (Mythic, Gem) (the five W0B remakes); Acorn Cap (Common, Wood), Straw Sun Hat (Common, Wood), Nightcap (Uncommon,
Wood), Bolete Cap (Uncommon, Wood), Trapper Hat (Rare, Wood + Gem), Captain's Tricorn (Rare, Wood + Gem), Stargazer Hat (Epic,
Gem), Antler Crown (Epic, Gem), Ember Lantern Crown (Legendary, Gem), Prism Halo (Mythic, Gem); Champion Hat (Epic,
ProductOnly: the Champion Bundle).

Capes (14): Red Cape (Common, Wood), Autumn Cape (Uncommon, Wood + Gem), Knight Cape (Rare, Wood + Gem), Emerald Cape (Epic,
Gem), Phoenix Cape (Legendary, Gem), Starfall Cape (Mythic, Gem), Starter Cape (Epic, ProductOnly: the Starter Pack), Plaid
Cloak (Uncommon, Wood), Thunder Cape (Legendary, Gem), Void Cape (Mythic, Gem) (kept from round 1); Patchwork Cape (Common,
Wood), Banner Cape (Rare, Wood + Gem; the game's own round-oak device, no real-world flag or crest), Frost Cape (Epic, Gem);
Champion Cape (Epic, ProductOnly: the Champion Bundle).

Champion Bundle: **250 Gems** + Champion Hat + Champion Cape (Aiden, 2026-11-11; Part C had proposed 450). Its Robux price is
Aiden's pricing gate.

**Pools (proposal for the P gate).** Wood gains 9 new hats and capes (Acorn Cap, Straw Sun Hat, Nightcap, Bolete Cap, Trapper
Hat, Captain's Tricorn, Patchwork Cape, Plaid Cloak, Banner Cape); Gem gains 10 (Trapper Hat, Captain's Tricorn, Stargazer
Hat, Antler Crown, Ember Lantern Crown, Prism Halo, Banner Cape, Frost Cape, Thunder Cape, Void Cape). No outfit enters a
chest. The Champion Hat and Cape, the Starter Cape and the eight class outfits are product-only. The five remade hats and
the seven capes the game already has (Red to Starter) replace the look of live rows of the same Id, so they add nothing to
the count.

Items per chest and rarity for the pool table: the live cosmetic rows (`MetaConfig.Cosmetics`, all slots, 2026-11-11) plus
these wearables. The F0 trail and kill-effect proposals are not in it (that board is unanswered); they add on top.

| Chest | Common | Uncommon | Rare | Epic | Legendary | Mythic | Items | Of them hats and capes |
|---|---|---|---|---|---|---|---|---|
| Wood, live today | 7 | 6 | 6 | 2 | - | - | 21 | 6 |
| Wood, round-2 proposal with the 5 Rare outfits | 10 | 9 | 14 | 2 | - | - | 35 | 15 (+5 outfits) |
| **Wood, now** | **10** | **9** | **9** | **2** | - | - | **30** | **15** |
| Gem, live today | - | 2 | 6 | 6 | 7 | 4 | 25 | 8 |
| Gem, round-2 proposal with the 5 Rare outfits | - | 2 | 14 | 9 | 9 | 6 | 40 | 18 (+5 outfits) |
| **Gem, now** | - | **2** | **9** | **9** | **9** | **6** | **35** | **18** |

The Wood Chest rolls Common to Epic and the Gem Chest Uncommon to Mythic (today's placeholder odds), so every proposed row
sits in a tier its chest can roll. The tier odds and each item's chance come with the pool table (P gate); nothing here sets
them. Prices are not set here (Aiden's pricing gate; the most expensive single item stays about R$399).

**Class Kits (plan Part C: outfit set + class item skins + class VFX + title).** Every class's outfit is its Kit outfit
(Aiden, 2026-11-11), Epic and only in that kit, so every class needs a Kit; Part C had planned Knight, Scout and Medic first.
The Kits ship with Release 2 (Aiden, 2026-11-11: "Kits in Release 2"), so every outfit has its source at launch. What a
Release 2 Kit holds besides the outfit, its product row, grants and price proposal are the architect's Kits spec; any new
Kit art (class item skins, class VFX) comes back as its own board after Aiden approves that spec.

## 7. Budgets and texture memory

| Kind | Triangle cap | Final run | Texture |
|---|---|---|---|
| Hat | 1,500 | 302-1,138 | its own 512 image |
| Cape | 1,000 | 464-744 | its own 512 image |
| Outfit set | 3,800 | 1,488-2,388 | its own 1024 image |
| Rig in a class match | 10,500 | 7,377-9,320 | - |

- **Match rig per class** = class gear (a worn hat replaces its head piece) + the outfit pieces armor leaves showing + the
  heaviest hat + the heaviest cape + the worst armor tier (each tier counted at its 3,200 cap until Slice 8c models them):
  Brawler 7,627, Builder 7,559, Miner 8,484, Scout 7,850, Knight 8,357, Forager 7,377, Medic 7,738, Tank 9,320 (heaviest hat W0B_Hat_Crown 1138, heaviest cape W1_Cape_Frost 744; worst tier Chain for every class).
- Texel floor 75 px a stud, proved on each item's own image (`itemTexels`): hats 76-123, capes 86-92, outfits
  93-100.
- Texture memory (GraphicsTexture at most 150 MB): each hat and cape uploads as its own 512 image (about 1.4 MB with mips),
  each outfit as its own 1024 image (about 5.6 MB). Worst case, 8 players in different hats, capes and outfits: about
  8 x (1.4 + 1.4 + 5.6) = 67 MB, plus the class gear's two sheets (11 MB). Common and Uncommon hats keep 512 (a 256 image
  falls under the 75 px floor).
- Performance: Neon parts are few and small; Mythic loops run client-side and pause beyond 60 studs. Hinged capes are 5 row
  MeshParts and a collar on Motor6Ds (about 48 extra parts in an 8-player match); the client sways capes within 120 studs and
  on camera, low-end devices at half rate.

## 8. Sound and VFX kit (wearables only)

| Key (Balance.Audio) | When | Character | Length |
|---|---|---|---|
| WearCloth | try on or wear a cloth item (outfits, cloth hats, capes) | soft rustle | 0.3 s |
| WearMetal | try on or wear a metal item (helm, crown, halo, brigandine) | light clink | 0.25 s |
| WearRare | try on an Epic or higher item | warm two-note chime, quiet | 0.5 s |
| CapeFlap | sprint start with a cape | one soft flap, never looped | 0.3 s |

Roblox-authored library audio only; the Game Master verifies each id.

| FX (Assets.Fx) | Where | What |
|---|---|---|
| WearSparkle | dressing room, Epic and up | 8-14 small rarity-coloured sparks round the item on try-on, `:Emit` |
| Mythic effects | on the four Mythic items | specified in `mythic-fx-spec.md` (the effects agent's) |

Motion tokens: `pop` (hat settle, card confirm), `settle` (cape rows, outfit, panels), `ease-cam` (reveal push-in), `float`
(Mythic loops). Nothing flashes faster than 3 times a second.

## 9. Engine and pipeline notes for the architect

- Rig R6 (kitlib HALVES). Hats seat at the head top (offset 0, 0.75, 0 in the head frame; the manifest's offset is the
  truth for kit hats, not Theme.Worn.Head's voxel offsets); capes hang from the cape joint (0, 1.125, 0.47 on the torso);
  outfit pieces ride their part's centre.
- **Files** (`art/kit/wear/<family>/`): `wear-<family>.fbx` and the packed sheets are working files; the upload set is
  `items/<group>.png` (512 a hat or cape, 1024 an outfit) and `items/<group>.fbx` with its UVs on that image. Manifest rows
  carry `meshes` (every MeshPart the item imports as), `cls` (= `classId`, the live `MetaConfig.Classes` Id) and `skin`
  for outfits, `kitOutfit`, `source`, `spin` for a turning element, and `hinged` for capes.
- **Sources** (`source` on every manifest row, resolved by `source_of` in make_wear.py from the row's pool text). In the
  live schema's terms (`MetaConfig.Cosmetics`: `Crates`, `ProductOnly`, and the pack's `Packs.<Key>.Owns`):

  | kind | Rows | only | crates | productOnly | product, packKey, classId | status |
  |---|---|---|---|---|---|---|
  | `ClassKit` | the 8 class outfits | true | [] | true | "<Class> Kit"; packKey null (the Kits spec names it); classId = the class | decided 2026-11-11; the Kits ship with Release 2 |
  | `Bundle` | Champion Hat, Champion Cape | true | [] | true | "Champion Bundle"; packKey null (the spec names it) | decided 2026-11-11 (250 Gems + both) |
  | `Pack` | Starter Cape | true | [] | true | "Starter Pack"; packKey "Starter" (live) | live |
  | `Chest` | every other hat and cape | false | its chests | false | - | proposal (P gate) |

  The `sources` check (all families) fails a pool it cannot read, a chest row whose rarity its chest cannot roll (Wood:
  Common to Epic; Gem: Uncommon to Mythic), a Kit for a class that does not exist, an outfit in another class's Kit, and a
  `kitOutfit` row with any other source. A new row only needs its pool text (`Wood`, `Gem`, `Wood + Gem`,
  `ProductOnly (<Class> Kit)`, `ProductOnly (Champion Bundle)`, `ProductOnly (Starter Pack)`); a new product adds one
  `PRODUCTS` entry.
- **Hinged capes:** `<key>` (collar and clasps, welded to the torso at the cape joint), `<key>_Row1`..`_Row5` with each
  mesh's origin on its hinge pivot, and `<key>_Row<n>_Glow` where a row has glow. `hinged.rows[]` gives each row's mesh,
  glow mesh, pivot (cape frame), length and widths (top, bottom). Motor6D: Part0 = the row above (row 1: the collar part),
  C0 = the pivot relative to that part, C1 = identity; the client sway writes each Motor6D's Transform.
- **Prism Halo's spin:** `W1_Hat_PrismHalo_Spin` turns about the hat seat's +Y (manifest `spin`: axis, pivot, 18 s a turn),
  welded by a Motor6D whose Transform the client advances.
- **Class outfits:** a row is `W1_Outfit_<Class>_<Skin>_<Piece>` (Torso, ArmL, ArmR, LegL, LegR) with `cls` = the class.
  `Shared.Wear` shows a class outfit only on its class (hub and match) and never hides a piece under class gear any more.
- **What a new class needs:** its gear in `art/gear` (frozen pieces with a `class`), a `CLASS_OUTFITS` row (class, skin,
  rarity, recipe, name, pool, kit flag) and a recipe built from the garment helpers; the run checks it against that gear.
  More skins for a class are more rows. New `OUTFIT_HEMS` entries only for a deliberate, named bare zone.
- **What a new hat or cape needs** (Aiden will add more): one `hat(...)` or `cape(...)` row in `WEAR` (key `W<n>_Hat_<Name>`
  or `W<n>_Cape_<Name>`, rarity, recipe, player name, pool; a hat's box and centre) and its recipe from the Storybook helpers;
  the cape is cut into hinged rows by the same export. The run gives it its own 512 image and FBX in `items/`, a manifest row
  and every check (clean geometry, budget, glow step, texels, weld, item texels) with no other change; the board builder
  (`art/kit/wear/w0r2_board_build.py`) lists every group in the manifests, so only its one-line description is new. A new
  Legendary or Mythic adds an effects row (`make_fx_tex.py`) and its share of the particle caps.
- **The outfit checks** (make_wear.py, outfits family; all must PASS without `--draft`):
  - `coverage`: Workbench id renders (body zones flat colours, outfit black, gear grey), 8 directions round the body plus a
    top and two low views (front-low, back-low), at the widest frame of Idle, Walk, Run, Sprint and Jump_New (the jump the
    game plays), with the gear and without it. Body pixels outside the allowed zones (head, hands = the arm's bottom 0.35,
    named hems) must be at most 6 per 300 x 420 render (silhouette-edge pixels; about 58 px a stud).
  - `gearclear`: rays along each outfit sample's outward normal. Toward the skin, meeting a gear's outer face (within 26
    degrees) = the outfit in front of the gear (fault). Outward, leaving a gear's outer face within 0.002 = at the gear's
    surface (fault). Same-part pairs once (they share a frame); other-part pairs at every sampled frame, a fault where the
    gear sinks more than 0.02 into the outfit layer. The literal "no outfit vertex inside a gear's volume" cannot hold: the
    frozen gear's inner faces sit 0.004 inside the skin, so any garment under gear is inside its volume; the check instead
    keeps every garment point under gear at least 0.002 below the gear's outer surface (a 24-bit depth buffer resolves
    about 0.0003 studs at 20 studs).
  - `poseclip`: every frame of Idle (every 4th), Walk, Run, Sprint and Jump_New; each garment's visible samples against every
    other body part (its box) and every garment on it (their solids), as how much deeper the sample reaches than the bare
    skin point under it; a point buried more than 0.06 inside the other part is hidden and not counted. PASS at 0.02 or
    less, and nothing on the torso more than 0.25 below the hip. The bare body's own clipping into a garment (a sprinting
    thigh through a belt, as through the torso itself) is reported, not judged.
  - `16_clean`, budget, glow, texels, weld, `itemTexels` and the match-rig budget as before.
- **Garment rules that came out of the checks** (for any new recipe; proud = how far a slab stands off the skin):
  - Thin where parts slide past each other: torso sides 0.012 (left) and 0.007 (right, under the belts' 0.008-0.011 right
    band), limb inner faces 0.010 (0.009 under the Medic's arm band).
  - Torso bands (yokes, collars, belts, plackets) are front and back panels that stop 0.07-0.17 short of the arms' plane,
    and stop by y 0.95 under the head (a sprinting head tilts back and dips its rim) and above the belt gear.
  - A class with leg tails keeps its belt above the tails' rise (Knight -0.82..-0.66, Tank -0.60..-0.44); tails are front
    and back panels that stop 0.05 short of the leg's outer edge (a forearm's gear passes the hip there).
  - Cuffs at most 0.030 proud (0.026 under the Builder's glove and the Tank's gauntlet).
  - Trousers 0.020-0.022 and skirts 0.023 where belt gear hangs over the thigh; anything proud on a leg's outer top meets the
    hand at the hip line.
  - Caps reach 0.017 into their part (the weld gap moves every face in by up to 0.004) and never share a plane with the ring
    they close; garment corners keep a small chamfer (0.012-0.015) so the part's edge stays inside the cloth.
- Every round-2 item passes check 16 (clean geometry), the triangle budget, the glow step, the texel floor (sheet and item
  image) and the weld check without `--draft`. Frozen class-gear files were unchanged by the run.

## 10. Open questions for Aiden

Questions 1 to 5 of round 2 are answered (section 12). Still open:

1. Rarities, pools and odds: the pool table (the P gate), with the counts in section 6.
2. Prices: the Champion Bundle's Robux price and the Class Kits' (pricing gate).
3. What a Release 2 Kit holds besides its outfit (the architect's Kits spec, then Aiden).

The Kits ship with Release 2 (answered 2026-11-11, section 12).

## 11. Aiden's answers (2026-11-10, after the board)

His words: "Hat and Cape I prefer B. Outfits didn't fully wrap on the backside so it looked more like rip off clothes
rather than actual fits. Texture quality looked fine. We shall see what it looks like in game. You decide on the cells.
Outfits are class specific. We want custom outfits for each class. Later on I want to add different classes that can
then have even more skins etc. Champion kit should include gems, cape, and hat. For the special mythic items I want
unique vfx effects that sit on the hats or cape that are tied to the theme of the clothing (think tf2 unusuals)."

| Question | Answer | What changes |
|---|---|---|
| 1 Hat look | **B Storybook** | Every hat, remade and new, is built in B. The four new hats rendered in A (Acorn Cap, Nightcap, Stargazer Hat, Antler Crown) are redone in B |
| 2 Cape motion | **B hinged rows** | Five rigid rows on Motor6D hinges at the manifest's row pivots. The export splits each cape into 5 row meshes; no skinned export is needed |
| 3 Outfit build | **Neither, as shown**: the round-1 sets left the back and sides open (skin between panels, short sleeve pads), so they read as cut-out pieces, not clothes | Outfits are rebuilt as closed garments that wrap each body part all the way round |
| 6 Outfits in a match | **Outfits are class-specific**: a custom outfit for each class | One outfit per class (8), made to fit around that class's gear and show with it in a match. An outfit row carries its class; more skins per class, and new classes, are new rows |
| 4, 5 Cells | **Game Master decides** (Aiden: "You decide on the cells") | Each hat and cape uploads as its own 512 image; each outfit as its own 1024 image; Common and Uncommon hats keep 512 (a 256 cell falls under the 75 px floor) |
| 7 Champion Bundle | **Gems + a cape + a hat** | A Champion Hat and a Champion Cape (Epic, ProductOnly) replace the Champion outfit set. The gem amount and the price stay at Aiden's pricing gate |
| New: Mythic effects | **Each Mythic gets its own effect on the hat or cape, tied to its theme** (his reference: TF2's unusual hats) | Flame Halo, Prism Halo, Starfall Cape and Void Cape each get one fixed, original particle effect (not random, no copied effect), counted in the particle caps |
| 8 Names and pools | No change asked | Stay as proposed for the P gate |
| Textures | "Texture quality looked fine" | Same paint and texel floor |

Round 2 (`reports/v1/wardrobe-art/w0r2-brief.md` and `mythic-fx-brief.md`) builds this.

## 12. Aiden's answers to round 2 (2026-11-11, relayed by the main session)

His words: "make every class outfit a kit outfit. Keep brawlers forearms. Gems should be 250. I like the list I will want to
add more later"

| Question (round-2 board) | Answer | What changes |
|---|---|---|
| Each class outfit: yes or redo | Accepted (none to redo) | The eight outfits stay as built |
| Class Kits: three Kit outfits and five Rare chest drops, or all Kit outfits | **Every class outfit a Kit outfit** | All eight rows Epic, `ProductOnly (<Class> Kit)`, `kitOutfit` true (`CLASS_OUTFITS` in make_wear.py). None is in the Wood or Gem pool; the pool counts in section 6 drop the five Rare outfits. Every class now needs a Kit |
| The Brawler's rolled sleeves | **Keep** the bare forearms | No change (`OUTFIT_HEMS["Brawler"]` stays) |
| Champion Bundle's gems | **250 Gems** | 250 Gems + Champion Hat + Champion Cape. Its Robux price stays at the pricing gate |
| The Storybook finals and names | "I like the list"; more later | The 16 hats and 14 capes, the Champion Hat and Cape included, are approved as listed. New hats and capes are new rows (section 9) |

Why Epic for all eight: they were built as one set, with the same care, and the three Kit outfits were already Epic. Epic
lets the WearRare chime and WearSparkle play on try-on, as for every Epic item. They carry no glow, which Epic allows.

**Follow-up, same day:** asked whether the Kits go on sale with Release 2 or the outfits wait, Aiden answered "Kits in
Release 2". Every manifest row now carries its `source` (section 9): the class outfits `ClassKit` with their `classId`,
the only source; the Champion Hat and Cape `Bundle` (the Champion Bundle), the only source.

Still open (left as they were): rarities, pools and odds (the P gate pool table); the Legendary effects board; the Mythic
match and two-Mythic rules and the effect names; the trails and kill-effects board (F0); what a Kit holds (Kits spec).
