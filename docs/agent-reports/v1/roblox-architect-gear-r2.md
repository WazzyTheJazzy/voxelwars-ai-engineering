## REVISION 2 (2026-11-07): kit-quality gear

Cycle: voxelwars polish round, Slice 7 (class gear), REVISION 2 after Aiden's Gate G answer | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-gear-r2.md (the Game Master files this message there and inserts it into architecture-gear.md) | Architecture: T-Interactive/games/voxelwars/architecture-gear.md (this is a delta; every section not named here stays as written) | Task type: C-HYBRID (delta) | Studio: not provided; I made no Studio calls.

**Unchanged:** originality (carried from hub v3; this revision changes no loop, metadata or place structure), the content label, KITS USED none, and the part count (+71 at most).

**Scope:** Aiden's answer (2026-11-07) has two halves. This document covers the armour and kit half. The island half belongs to Slice 6 (architecture-arenas.md): blocky island bases with modelled props on top, and no modelled island. Nothing in this revision touches arena decor, and nothing in it waits on the island work.

**What I read:** architecture-gear.md (all of it), reports/v1/experience-designer-gear.md, art/gear/gear-1-portraits.png, gear-2-lineup.png, gear-4-hats.png and gear-5-contact.png, architecture-vault.md section 1, art/world/vault-chests-2-closeup.png, MetaConfig.luau:525-672, author_clips.py:274-282 and 642-787, Icon3D.luau:603-633, AnimationPlayer.luau:92, 194 and 1300, and Theme.luau:711-717.

**Where the first pass fell short:** in the first-pass stills most pieces are single bevelled boxes with flat paint. The Brawler's left wrap is a cream cube, the pauldrons are plain domes, and the cap and bandana are slabs. Higher texel density alone would not fix that, so this revision raises construction, paint and density together.

### REVISION 2 NOTES
| # | Source | Change |
|---|---|---|
| 1 | Aiden: "higher quality … get the kits right" | A kit-quality bar for every piece (section 3), using the Vault chests as the reference:<ul><li>four component roles per piece;</li><li>brushed, edge-lit steel; stitched leather with buckled straps that wrap the limb; cloth with modelled folds;</li><li>one emblem per class.</li></ul>Caps rise from 600/1,500 to **1,800 triangles a piece and 3,600 a class**. Texels rise from about 60 to **at least 110 px a stud** on two 1024 sheets. |
| 2 | The shield shows edge-on in the card | Measured cause: frame 0 of `Class_Knight` points the left arm forward (`la = D(-0.12, 0.85, 0.28)`, D = out, forward, up; author_clips.py:274, 711). In that pose a forearm-strapped shield can only face left or up, never toward the front-right card camera.<ul><li>The shield moves to the **front of the left forearm**, its face turned 15° outward. It now faces the hall door and the player's camera at rest.</li><li>The Knight's card plays a Polish-only pose clip, `Class_Knight_Card`, with the shield arm low.</li><li>Check 12 measures the shield face in all three views.</li></ul> |
| 3 | The Brawler's wraps read as a pale block | The wraps become six red spiral turns that step and cross, with a linen edge showing under each turn and a taped X over the knuckles. |
| 4 | The Forager reads mostly by its bandana | The leaf mantle moves to the camera-side shoulder (ShoulderR). The basket moves from behind the axe to the front-left hip. New check 7b: the share without the head piece must be at least 0.5 × the share with it (the first pass gave 0.36). |
| 5 | Pauldrons and shield clip the head and the Knight Helm | Shoulder tops are shaped to the helm's swept envelope (section 1). Hat and cape clashes are judged against the bare body, as body clashes already are. Dances and other action clips allow at most 4 frames and at most 0.12 deep. gear-10-motion.png shows what remains. |
| 6 | The belts' right-side sliver meets the held block | The right side of every belt is painted only, at most 0.015 proud (the tolerance is 0.02). |
| 7 | Designer issues #3 and #4 | The held-items table gains the WoodPickaxe's rear spike. Every right-arm piece sits at y ≥ +0.58: the Knight pauldron, the Tank's right pauldron, the Forager's mantle and the Medic band (offset (0, 0.70, 0)). |
| 8 | Designer issue #1 (interpretation) | The sweep runs only clips that can play on a geared rig. Its strict and loose sets are now defined (check 5). |
| 9 | Kits that might cost Robux later | Section 11 is a short note only. Nothing is sold, priced or built for it. |

**Kept:**
- the slots, the hat rule, no back slot and no right forearm;
- at most 3 gear parts per character;
- gear rows are never Index or cosmetic rows;
- the Knight has no helm;
- Polish only;
- the hub walk-around stays bare (section 9 is unchanged).

### 1. The rig is the gear's world (replaces section 1)
The rig faces -Z, its right is +X, and its feet are at y 0 (`Config.luau:139-187`; PxStuds 0.1875). Every number below is in the frame of the part a piece attaches to.

| Part | Size X × Y × Z | Centre in the rig | Faces in its own frame | Joint |
|---|---|---|---|---|
| Head | 1.5 × 1.5 × 1.5 | (0, 5.25, 0) | top +0.75, front -0.75; eyes painted at y -0.19..0 on the front | Neck at (0, -0.75, 0) |
| Torso | 1.5 × 2.25 × 0.75 | (0, 3.375, 0) | top +1.125, bottom -1.125, front -0.375, back +0.375, sides ±0.75 | RootJoint at its bottom |
| Left Arm | 0.75 × 2.25 × 0.75 | (-1.125, 3.375, 0) | outer -0.375, inner +0.375, front -0.375, hand end -1.125 | Left Shoulder at (0, +0.75, 0) |
| Right Arm | 0.75 × 2.25 × 0.75 | (1.125, 3.375, 0) | outer +0.375, inner -0.375, front -0.375, hand end -1.125 | Right Shoulder at (0, +0.75, 0) |
| Legs | 0.75 × 2.25 × 0.75 | (±0.375, 1.125, 0) | hang from the HumanoidRootPart | never a slot |

**Reserved zones.** No piece enters these at rest, and check 5 proves it in motion.

- **Team band** (`TeamBand.png` rows 128-352): torso y -0.42..+0.56 on the front, back and sides.
  - Gear covers at most 15% of the band on any face.
  - Only the Forager's 0.18-wide strap crosses it.
- **Held items: the Right Arm below y +0.58 and in front of z -0.60.** Everything held is welded to the Right Arm (check 10).

  | Held thing | Where it sits on the Right Arm |
  |---|---|
  | Held block (`InventoryService.luau:181`) | centre (0, -1.125, -0.125): y -1.5..-0.75, z -0.5..+0.25 |
  | Sword, Knife, Pickaxe, Axe, Shovel (`Config.luau:111-115`) | C0 = (0, -1.125, -0.25) · grip, C1 = pivot. The WoodSword handle crosses y -0.95 at z ≈ -0.41. Pick and axe heads reach y ≈ +0.56 at z ≤ -0.7 |
  | **WoodPickaxe rear spike** (measured from batch-1 at its grip, designer issue #4) | reaches z -0.06 at y +0.30..+0.555, inside the bare upper arm |
  | Food (`:120`) | centre (0, -1.125, -0.60): y -1.76..-0.50 |
  | Bow stave (`:122-123`) | box centre (0, -0.245, -0.45): y -0.97..+0.47, z -1.65..+0.75 |
  | Card prop (`RigPreview.luau:121-137`) | FlatGrip as the sword; BlockGrip (0, -1.475, -0.45), scale 0.4 |
  | Mannequin stick (`ClassService.luau:204`) | centre (0, -1.125, -0.9): z -2.1..+0.3 |

  Right-arm pieces stay at y ≥ +0.58 and z ≥ -0.60. Hip hangers on the right of the torso stay at z ≥ -0.06.
- **Hat envelope, static** (unchanged). This is the union of the five Head rows:
  - KnightHelm: head-frame y -0.75..+1.125, x ±0.9375, z -1.125..+0.94.
  - Beanie and PumpkinHat: from head y +0.2.
  - Crown: from +0.55.
  - FlameHalo: from +0.8.

  Above rig y 4.5, no piece except the head piece enters |x| < 0.965, z -1.15..+0.96.
- **Hat envelope, swept (new).** In each shoulder part's frame, this is the union of every Head row over every frame of check 5's strict set. Shoulder pieces stay outside it by rule (b).

  The shape that follows for every shoulder piece:
  - the crest is at most arm y +1.25 (0.125 above the arm top);
  - nothing rises above the arm top in the inner 0.30 of that top (right arm x < -0.075, left arm x > +0.075);
  - the top rolls down toward the inner side;
  - broadness comes from flaring outward and downward, not upward.

  The run writes each shoulder piece's top profile.
- **Cape envelope** (unchanged): torso x ±0.94, y -1.875..+1.125, z +0.376..+0.751.
  - The torso's back face carries nothing.
  - Arm pieces within 0.19 of the arm's inner face keep z ≤ +0.37, which gives every shoulder piece an inner-back cut.
- **Under the arms:**
  - Hidden slivers (belt sides, strap and sleeve inner faces) are at most 0.045 thick. This is the designer's measured value, accepted.
  - **Every belt's right side, torso z -0.30..+0.30, is a painted band at most 0.015 proud, with no hardware.**
- **Under the head:** nothing on the torso goes above y +1.12.
- **Legs:** nothing hangs in front of or behind a thigh. Hip hangers sit at torso |x| 0.78..1.26, y -1.15..-1.9.
- **Head pieces:**
  - a shell at most 0.12 off the head;
  - nothing on the front face below y +0.20;
  - a brim may stand up to 0.45 out at y ≥ +0.20, but only on a row with `HidesHair = true`.

**Slots** (`Meta.ClassGear.Slots`, unchanged map):

| Slot | Part | Zone (in that part's frame) |
|---|---|---|
| Head | Head | the head piece |
| ShoulderL | Left Arm | y +0.30..+1.25, inner-top and inner-back cuts, swept-helm profile |
| ShoulderR | Right Arm | y +0.58..+1.25, z ≥ -0.60, the same cuts and profile |
| UpperArmR | Right Arm | y +0.58..+0.82, z ≥ -0.60 |
| ForearmL | Left Arm | y -1.95..+0.35, including the hand end; the front face may carry the shield |
| Chest | Torso | front, y +0.60..+1.12, or one strap |
| Belt | Torso | ring y -1.10..-0.84; front pouches down to -1.22; hangers per the leg rule; right side painted only |

**Mannequins.** Positions are unchanged (architecture-town.md section 2): x -96, z -9 … 33, facing +X, so the rig's front faces the door and its right faces world +Z.

| Set | Rest width | Its widest point | Gap to the neighbour |
|---|---|---|---|
| Knight (widest) | 3.66 (rig x -1.93..+1.725) | shield edge at world z 13.07 | 2.57 to the Scout's arm at z 10.5 |
| Tank | 3.57 (±1.785) | – | 2.66 to the Medic band |
| Forager | – | moved pieces | at least 2.78 to either side |

### 2. The pieces (replaces section 2)
**How the columns work:**
- **Offset** is the seat (the pivot) in its part's frame. It is the `MetaConfig` row.
- **Box** is W × H × D (X × Y × Z).
- **Centre** is the box centre from the seat, in Roblox axes.
- Rotation is baked into the mesh.
- Rows are in **priority order**: `MaxPerRig` and `InMatchMaxPerRig` keep the first N.
- **Tris** are targets. Caps: 1,800 a piece, 3,600 a class.
- **Build** names the four roles of section 3: SHELL, TRIM, FASTENING, DETAIL.

**Sheets:** gear_atlas_1 holds the Brawler, Builder, Miner and Scout; gear_atlas_2 holds the Knight, Forager, Medic and Tank.

**Shared metals:**
- Steel: #8A8F98, edge #C9CED6, cavity #5A5E66.
- Blued steel: #4A5568, edge #9AA6B8, cavity #2E3440.
- Dark iron: #4A4A52, #6E6E78, #2E2E34, edge #9A9AA3.
- No brass or gold anywhere.

| Key | Slot (part) | Offset | Box | Centre from seat | Tris | Hair | Build and hex |
|---|---|---|---|---|---|---|---|
| Gear_Brawler_Sash | Belt (Torso) | (0, -0.97, 0) | 1.62 × 0.54 × 1.00 | (0, -0.10, -0.12) | 1,100 | – | SHELL: folded cloth sash, three fold ridges bunching toward the knot. TRIM: dark stitched hems. FASTENING: square knot at the front-left (x -0.58..-0.26), two tails to torso y -1.34, each with two folds and 4 frayed tabs, 0.05 in front of the thigh. DETAIL: a stitched linen fist patch on the upper tail. Right side painted only. Red #C9462C / fold #8E2E1C / ridge #E06A4E, hem #7A2618, thread #EFE6D2 |
| Gear_Brawler_WrapL | ForearmL (Left Arm) | (0, -0.82, 0) | 0.89 × 0.74 × 0.89 | (0, 0, 0) | 1,000 | – | SHELL: thin linen under-wrap. FASTENING: six spiral turns of red wrap, each a separate band 0.11 tall standing 0.035 proud of the one below, tilted ±10° alternately so they cross in an X on the outer and front faces; a figure-eight over the fist end; a 0.16 tucked tail on the outer face. TRIM: a 0.02 linen edge under every turn (one light line per turn). DETAIL: white knuckle tape in an X, grimy knuckles. Red #B83A26 / #8E2E1C / #D9583E, linen #E6DCC4 / #BFAE88, tape #F2EEE4, grime #A89878 |
| Gear_Brawler_Headband | Head (Head) | (0, 0.37, 0) | 1.62 × 0.56 × 1.74 | (0, -0.09, 0.06) | 900 | no | SHELL: two-strand twisted band (8 twists, y +0.22..+0.52, 0.06 off). TRIM: stitched hem. FASTENING: flat square knot at the back, two folded tails to head y 0.0, above the cape. DETAIL: a linen patch with a red fist on the front (y +0.26..+0.48). Red as the sash, patch #EFE6D2 |
| Gear_Builder_ToolBelt | Belt (Torso) | (0, -0.97, 0) | 1.79 × 1.02 × 1.00 | (0.085, -0.38, -0.12) | 1,500 | – | SHELL: stitched tan leather belt with burnished edges. FASTENING: steel roller buckle (frame, roller, prong) at the front centre with a keeper loop. TRIM: two flapped front pouches with press studs, double stitching and corner rivets. DETAIL: a folding ruler and pencil (left pouch), nail heads (right pouch), a block-and-hammer stamp on the left flap; a claw hammer head-down in a leather frog at the right hip (x 0.80..0.98, y -1.18..-1.86, z -0.06..+0.36) with an edge-lit steel head and a grained handle. Leather #B08852 / #7A5A30 / #CDA470, thread #EAD9B0, handle #A0703C, pencil #F2C94C, ruler #E8D9A8 |
| Gear_Builder_GloveL | ForearmL (Left Arm) | (0, -0.80, 0) | 0.93 × 0.78 × 1.00 | (-0.035, 0, 0) | 900 | – | SHELL: split-leather work glove over the fist end with seam lines. TRIM: padded palm patch (front) and knuckle panel, double-stitched. FASTENING: a wrist strap that wraps the forearm, steel buckle on the outer face. DETAIL: flared cuff (outer, front and back only) with a turned-back edge, creases, scuffed palm. #C8A060 / #E2C38A / #8C6A3A, strap #7A5A30, thread #F0E2BE |
| Gear_Builder_Cap | Head (Head) | (0, 0.75, 0) | 1.68 × 0.66 × 1.98 | (0.04, -0.22, -0.19) | 1,000 | yes | SHELL: six-panel canvas crown, modelled seams meeting at a top button. TRIM: stiffened curved brim (0.43 out at y +0.30) with two stitch rows. FASTENING: back strap with a steel slide, above the cape. DETAIL: a stitched block emblem on the front panel, a pencil over the right ear, canvas weave, a sweat-darkened band. #B8902A / #8A6A1C / #D4AE4E, thread #EAD9B0, emblem #7A5A30 |
| Gear_Miner_OreSack | Belt (Torso) | (0, -0.97, 0) | 2.03 × 0.94 × 0.81 | (0.205, -0.34, -0.03) | 1,300 | – | SHELL: dark stitched belt. FASTENING: steel buckle, a steel ring at the right hip, a twisted-rope drawstring. TRIM: canvas sack at the right hip (x 0.80..1.22, y -1.18..-1.78, z -0.02..+0.36) with folds and a stitched patch. DETAIL: faceted iron and coal lumps at its mouth, crossed picks stamped on a front-left belt tab, coal dust. Belt #3A3029 / #5A4A3E, canvas #A89A78 / #7E7258, rope #B89A62, ore #C9C2B8, coal #2A2A2E |
| Gear_Miner_Lantern | ForearmL (Left Arm) | (0, -1.125, 0) | 0.46 × 0.77 × 0.46 | (0, -0.38, 0) | 1,000 | – | SHELL: four-post iron frame with a bevelled base. TRIM: domed vented cap with a riveted rim. FASTENING: wire bail looped over the fist. DETAIL: four bevelled panes painted lit, with a candle and flame inside (no Neon), soot on the cap. Dark iron, glass #FFD27A / #E8A94A, candle #F4EBD0. Hangs 0.15 outside the leg |
| Gear_Miner_HardHat | Head (Head) | (0, 0.75, 0) | 1.84 × 0.72 × 2.00 | (0, -0.11, -0.08) | 1,200 | yes | SHELL: boiled-leather helmet with a centre ridge and two dents. TRIM: stitched rolled rim. FASTENING: two rivets a side, a leather strap holding the lamp. DETAIL: steel lamp housing, bevelled lens painted lit, scuffed crown. #7A5A3A / #9C7A52 / #5A3F26, housing dark iron, lens #FFE7A8 |
| Gear_Scout_Neckerchief | Chest (Torso) | (0, 1.125, 0) | 1.60 × 0.52 × 1.00 | (0, -0.265, -0.12) | 900 | – | SHELL: twisted neck roll (front and sides, y +0.94..+1.12). TRIM: triangular front flap with two fold creases, ending at y +0.60. FASTENING: a steel slide ring with a small arrow emblem. DETAIL: a front-left knot with two ends, white dots. #2F7F7A / #1F5C58 / #4FA39C, dots #F4F4F0 |
| Gear_Scout_CompassBracer | ForearmL (Left Arm) | (0, -0.70, 0) | 0.95 × 0.60 × 0.85 | (-0.05, 0, 0) | 1,100 | – | SHELL: stitched leather bracer that wraps the forearm. FASTENING: front lacing crossed through six steel eyelets; two buckled straps. TRIM: burnished double-stitched edges. DETAIL: a steel compass case on the outer face with a hinge and a painted rose and needle, plus scuffs. #8E6340 / #5A3A22, laces #EAD9B0, face #F2E6C8, needle #C9462C / #FFFFFF |
| Gear_Scout_Goggles | Head (Head) | (0, 0.40, 0) | 1.60 × 0.38 × 1.72 | (0, 0, -0.06) | 1,100 | no | SHELL: stitched leather strap round the head (y +0.21..+0.59, 0.05 off). FASTENING: steel adjuster at the right side. TRIM: two 12-sided steel cups with screw rims, pushed up on the forehead, with a bridge strap. DETAIL: sea-glass lenses with a painted sky reflection and glint. Strap #6E4527 / #8E6340, lenses #8EC6D0 / #CFE8EE |
| Gear_Knight_Shield | ForearmL (Left Arm) | **(0, -0.60, -0.375)** | 1.20 × 1.40 × 1.14 | (-0.20, 0, 0.20) | 1,600 | – | SHELL: heater shield 1.10 × 1.40 × 0.14 with an 8° convex face, on the **front** of the forearm. Its face is turned 15° outward (normal (-0.26, 0, -0.97)); its centre sits at arm x -0.24, from arm y +0.10 to -1.30; its inner edge is at rig x -0.805 at rest (outside the torso and legs). TRIM: raised blued-steel rim 0.06 wide, edge-lit, with 12 dome rivets. FASTENING: an oak brace and two leather enarmes straps that wrap the forearm, with steel buckles on the back face's outer half. DETAIL: a linen chevron raised 0.015 with a stitched edge; chips showing wood near the rim; one dented corner; an oak-plank back. Field #2E4A86 / #4A68A8 / #1E3260, chevron #E9E2CF, back #8A5530 / #6E3F22, straps #5A3A22 |
| Gear_Knight_Pauldron | ShoulderR (Right Arm) | (0, 1.125, 0) | 1.00 × 0.67 × 0.94 | (0.10, -0.21, 0) | 1,500 | – | SHELL: boiled-leather cop with the swept-helm top profile and inner-top and inner-back cuts. TRIM: two blued-steel lames below it (lowest edge y +0.58), riveted on leather straps. FASTENING: a buckled strap that wraps the upper arm at y +0.62..+0.72. DETAIL: a navy edge band with a stitched linen chevron, plus scuffs. Leather #8A5A34 / #A87444 / #6A4226, band #2E4A86, chevron #E9E2CF |
| Gear_Forager_ForageBasket | Belt (Torso) | (0, 0, 0) | 2.01 × 2.82 × 0.44 | (-0.255, -0.29, -0.22) | 1,400 | – | FASTENING: a 0.18 leather strap from the torso's top-right edge (y ≤ +1.12, where the mantle is bound) down the front to the left hip, front only, with a steel buckle above the band (y +0.6..+0.8). SHELL: a woven wicker basket at the **front-left hip** (x -0.80..-1.26, y -1.28..-1.70, z -0.40..0.0) with modelled over-under strips and a lid ajar. TRIM: a wrapped rim. DETAIL: greens, a fern frond and a brown bolete spilling out; a leaf burned into the lid. Strap #7A5A30 / #5A3F20, wicker #C9A060 / #9C7638 / #E0BC80, greens #6E9A3C / #8FAE4A, fern #4E7A2A, cap #8A5A30, stem #EFE6D2 |
| Gear_Forager_LeafMantle | **ShoulderR (Right Arm)** | (0, 1.125, 0) | 1.00 × 0.67 × 0.98 | (0.10, -0.21, 0) | 1,000 | – | SHELL: a leather shoulder pad with the pauldron profile and cuts (lowest edge y +0.58). TRIM: five broad layered leaves (an oak-lobed one over the top, four down the outer side) with modelled midribs and curled tips. FASTENING: twine bindings and a strap that wraps the upper arm, tied to the basket strap's top end. DETAIL: one autumn leaf, a fern frond, painted veins. #5E7A2E / #8FAE4A / #3E5420, autumn #C9822E, twine #B89A62, leather #7A5A30 |
| Gear_Forager_Bandana | Head (Head) | (0, 0.75, 0) | 1.66 × 0.82 × 1.72 | (0.03, -0.34, 0.06) | 900 | yes | SHELL: cloth bandana with modelled folds. TRIM: stitched hem. FASTENING: a knot at the back with two tails above the cape. DETAIL: a leaf print and a real leaf tucked at the right. #5E7A2E, print #8FAE4A, hem #3E5420 |
| Gear_Medic_MedBelt | Belt (Torso) | (0, -0.97, 0) | 1.62 × 0.42 × 1.03 | (0, 0.02, -0.14) | 1,200 | – | SHELL: white canvas belt with stitched edges. FASTENING: a steel buckle front-centre-left. TRIM: a boxy pouch at the front-right (x 0.12..0.60, y -1.16..-0.74) with a flap, press stud and green piping. DETAIL: a stitched mint-green plus on the flap; two bandage rolls in loops at the front-left, one end loose. #E9E6DC / #BDB8A8, plus #3FAE6A / #2E8A52, rolls #F4F4F0 / #D8D4C8 |
| Gear_Medic_ArmBand | UpperArmR (Right Arm) | **(0, 0.70, 0)** | 0.86 × 0.24 × 0.86 | (0, 0, 0) | 700 | – | SHELL: a folded cloth band that wraps the arm (y +0.58..+0.82). TRIM: stitched hems. FASTENING: a small steel buckle at the back. DETAIL: a raised green-plus patch on the outer and front faces, stitched. #F4F4F0 / #D8D4C8, plus #3FAE6A |
| Gear_Medic_HeadMirror | Head (Head) | (0, 0.35, 0) | 1.60 × 0.49 × 1.75 | (0, 0.135, -0.075) | 1,000 | no | SHELL: white headband (y +0.24..+0.73). TRIM: stitched hems. FASTENING: a steel ball-joint mount. DETAIL: a 0.48 reflector over the left brow, tilted up 20°, with a bevelled rim, a dark sight hole and a painted reflection. #F4F4F0, disc #DADDE3 / #F8F9FB, centre #2A2A2E, mount #9A9AA3 |
| Gear_Tank_PauldronR | ShoulderR (Right Arm) | (0, 1.125, 0) | 1.06 × 0.67 × 1.06 | (0.13, -0.21, 0) | 1,050 | – | SHELL: a brushed dark-iron cop with the swept-helm profile, flaring 0.285 past the arm's outer face, rolled outer edge, with cuts. TRIM: two lames below (lowest edge y +0.58) on riveted leather straps. FASTENING: a buckled strap that wraps the upper arm. DETAIL: a stamped tower emblem, edge-lit bevels, scratches. Dark iron, strap #7A4A2A |
| Gear_Tank_PauldronL | ShoulderL (Left Arm) | (0, 1.125, 0) | 1.06 × 0.67 × 1.06 | (-0.13, -0.21, 0) | 1,050 | – | Its mirror, with unique UVs so the emblem reads the right way round |
| Gear_Tank_GauntletL | ForearmL (Left Arm) | (0, -0.75, 0) | 0.95 × 0.90 × 1.04 | (-0.045, 0, 0) | 1,000 | – | SHELL: a leather glove. TRIM: five articulated cuff lames and a knuckle plate over the fist end. FASTENING: a buckled wrist strap. DETAIL: rivets, a tower emblem on the flared cuff (outer, front and back only), edge-lit scratches. Dark iron, leather #5A3A22 |

**Class totals:**

| Class | Unlock | Triangles | Sheet | Reads as on the card, without its head piece |
|---|---|---|---|---|
| Brawler | free | 3,000 | 1 | the red knot and the stepped red wraps on the guard fist |
| Builder | Gold | 3,400 | 1 | pouches, buckle and hammer; the glove on the raised hand |
| Miner | Gold | 3,500 | 1 | the ore sack; the lit lantern |
| Scout | Gold | 3,100 | 1 | the teal neckerchief with its steel slide; the laced bracer |
| Knight | Gold | 3,100 | 2 | the navy shield face and chevron in a low guard; the steel-and-leather pauldron on the camera side |
| Forager | level | 3,300 | 2 | the leaf mantle on the camera-side shoulder and the basket at the front-left hip, joined by the strap |
| Medic | Gold | 2,900 | 2 | the white belt with the green-plus pouch; the green-plus band |
| Tank | Gems | 3,100 | 2 | two broad iron pauldrons (arms out on frame 0) and the gauntlet |

- The total is 25,400 triangles, and the median is 3,100.
- The Gem class (Tank) sits at the median; the Miner is the most detailed.
- The Knight is the widest (3.66 against the Tank's 3.57).

### 3. The art (replaces section 3)
**Style** (unchanged exception, Aiden 2026-11-07):
- hand-modelled and not voxel-stepped, matching the town;
- SmoothPlastic plus TextureID only;
- no SurfaceAppearance, Neon, lights or particles: glows are painted.

**The kit-quality bar.** The reference is the Vault chests Aiden approved (architecture-vault.md section 1; vault-chests-2-closeup.png). Every piece meets all six points below. Checks 2, 3, 13 and 14 measure them, and gear-7-closeups.png shows them.

1. **Construction:**
   - At least 4 named components, with every role present:
     - SHELL: the base form;
     - TRIM: hems, rims, lames;
     - FASTENING: straps, buckles, lacing, rivets, knots;
     - DETAIL: emblem, contents, wear.
   - Every non-shell component stands 0.015-0.08 proud of what it sits on.
   - Every hard edge is bevelled 0.025-0.06, with support loops.
   - A strap marked WRAP closes round its limb: gap at most 0.02, and its hidden inner side at most 0.045.
2. **Materials:**

   | Material | How it is painted |
   |---|---|
   | Brushed steel | Streaks along the plate (±6% value); a crisp edge-light on every convex bevel (+40-60%, 1-2 texels); 3-6 fine scratches per plate near the edges; dark cavity rings round rivets and lames |
   | Leather | Grain (±4%); edges burnished 25% darker for 0.03; stitch rows of light thread (0.05 stitches at 0.08 pitch, 0.04 in from the edge, a one-texel shadow under each); creases at bends; lighter scuffed corners |
   | Cloth | At least 3 modelled fold ridges on any cloth longer than 0.8, with painted fold shadows and ridge lights; weave (±3%); stitched hems; frayed ends as 3-5 modelled tabs (no alpha) |
   | Wood and wicker | Grain along the length, darker end grain; wicker as modelled over-under strips |
   | Glass | A painted sky reflection and one glint; lit glass is painted |

3. **Light and wear:**
   - AO baked into every cavity, 30-45% darker.
   - Convex edges at least 12% lighter than the face interior (steel at least 35%).
   - A top-lit gradient of no more than 12% value in the rest pose. Gear turns with the limbs, so strong painted light would look lit from below on a raised arm; the Vault chests are static and could carry more.
   - Wear where hands and ground touch.
4. **Emblems:** one per class on its signature piece, 0.20-0.30 across, modelled or stitched, with no letters, no cross and no gold.

   | Class | Emblem |
   |---|---|
   | Brawler | red fist on linen |
   | Builder | block and hammer |
   | Miner | crossed picks |
   | Scout | arrow and compass rose |
   | Knight | linen chevron on navy |
   | Forager | burned leaf |
   | Medic | green plus |
   | Tank | tower stamp |

5. **Silhouette:** each class changes its outline on the card (checks 7, 7b) and in play at 30 studs (check 14).
6. **Texels:**
   - Target at least 110 px a stud on the faces the card sees, and at least 90 on every other visible face.
   - The run stops under 75.
   - Hidden faces are exempt: faces inside a rig part at rest, or within 0.06 of one and facing it.
   - Why 110: the card lens (FOV 28 at 14 studs) magnifies 2.8× against the play camera (tan 35° / tan 14°). A portrait a few hundred px tall therefore shows about 40-60 px a stud. At 110, a stitch of 0.05 studs is 5-6 texels and survives mip filtering. That is more than twice the Vault's 50, which is seen through the play camera.

**Sheets.** Two 1024 sheets (two 1024 sheets are proven to upload; 2048 is unproven and not used). Each class gets one 512 × 512 cell, so every class has the same paint budget.

| Sheet | Cell 0,0-512,512 | Cell 512,0-1024,512 | Cell 0,512-512,1024 | Cell 512,512-1024,1024 |
|---|---|---|---|---|
| `art/gear/gear_atlas_1.png` | Brawler | Builder | Miner | Scout |
| `art/gear/gear_atlas_2.png` | Knight | Forager | Medic | Tank |

- Cells keep an 8 px inset and 8 px gutters between islands; islands are dilated 16 px into the gutters.
- Repeated hardware (rivets, eyelets, buckle frames) may share stacked UV islands inside its class's cell.
- A class's visible surface is about 13-16 square studs. At 75% packing a 512 cell gives about 110-120 px a stud.
- CELLS are frozen at upload.
- `world_atlas.png` and `_2` to `_5` are never touched.

**Card clip** (the shield fix):
- `author_clips.py` gains `VW_ANIM_CARD=1`. It builds `Class_Knight_Card` as a copy of `Class_Knight` (`author_clips.py:710-724`). Only the left-arm keys change, to a low shield guard:
  - frames 0 and 38: `la = D(0.22, 0.42, -0.88)`;
  - frame 7: `D(0.20, 0.50, -0.84)`;
  - frame 13: `D(0.18, 0.55, -0.82)`;
  - frame 31: `D(0.20, 0.48, -0.85)`.

  Frames 16 and 23 (the lunge), every other track and the lag stay as they are.
- If check 12 fails on frame 0, the designer may change only these five la keys (out 0.1-0.35, forward 0.3-0.6, the rest down) and reports the values.
- The export writes `art/anim/card-clips.json`. Then `clips_to_luau.mjs --module AnimationDataCard art/anim/card-clips.json` writes `art/anim/AnimationDataCard.luau`.
- `art/blender/vw_anim.blend`, `art/anim/clips.json` and AnimationData stay byte-identical. The clip lives only in the small module, so the large AnimationData never needs reinstalling.

**Generator `tools/models/make_gear.py`, R2.**
- The authoring frame, axes and export pose are as in R1.
- Inputs are as in R1, plus `card-clips.json` and the archived R1 portraits (for gear-9).
- The run stops if a parse misses 8 classes, 6 rarities, 5 Head rows or a CardClips clip.

**Outputs:**
- `art/gear/gear_atlas_1.png`, `gear_atlas_2.png`.
- `art/gear/gear-2.fbx`: 23 meshes, each named its key.
- `art/gear/gear.blend`, rewritten.
- `art/gear/gear-manifest.json`: R1 fields plus `sheet`, `components` (name and role), `cardFacing` faces and the shoulder top `profile`.
- `art/anim/card-clips.json` and `AnimationDataCard.luau`.
- `world/42_file_gear.luau`: preview with ids 0 until both sheets are uploaded.
- `art/gear/gear-checks.json`.

**Gate G stills** (`VW_GEAR_ONLY=…`). Every render applies the hair rule.

| File | What it shows |
|---|---|
| `gear-1-portraits.png` | 2 × 4, each class as its card frames it (PortraitCamera), frame 0 of its card clip (the Knight's is `Class_Knight_Card`), head piece on |
| `gear-2-lineup.png` | All 8 at rest, front-left at eye level |
| `gear-3-back.png` | From behind, with the real `CapeMesh_Starter` |
| `gear-4-hats.png` | 8 classes × 5 hats at the card camera, head piece off; plus the Knight, Tank and Forager in the KnightHelm at head yaw -30°, 0° and +30° |
| `gear-5-contact.png` | Every piece at true scale, labelled with its triangles |
| `gear-6-compare.png` | Four pairs: (a) the free Brawler beside the Gem Tank; (b) the bare Knight beside the Knight in `Head_KnightHelm` and `Cape_Knight`; (c) the Miner and Builder with `Hair_LongBrown` and `Hair_CurlyBlack`; (d) the Knight card on frame 0 of `Class_Knight` beside `Class_Knight_Card` |
| `gear-7-closeups.png` (new) | Each class's signature piece as a storefront close-up, 4 × 2 tiles of 512 px, under Theme light, like vault-chests-2-closeup. The "would we sell this" still |
| `gear-8-thirty.png` (new) | All 8 at 30 studs, FOV 70, 1920 × 1080, front-right, plus a 2× crop. The in-play read |
| `gear-9-before-after.png` (new) | R1 (archived portraits) beside R2, per class, at the card camera |
| `gear-10-motion.png` (new) | The worst remaining loose-set frame per class, labelled with depth and frame count; "clear" where none remains |
| `gear-11-sheets.png` (new) | Both sheets at 50% with the cell grid |
| `art/anim/knight-card-strip.png` (new) | 8 frames of `Class_Knight_Card` at the card camera |
| `art/icons/atlas-v5-proof.png` | v4 beside v5 class cells |

**Budget kind `gear`:** 1,800 triangles a piece, 3,600 a class. The run stops over either.

**Checks** (each stops the run unless marked "written"):
1. **Frozen.** These stay byte-identical (sha1 before and after):
   - R1's list;
   - `world_atlas_5.png`;
   - `art/blender/vw_anim.blend`, `art/anim/clips.json` and the mirror's `AnimationData.luau`.
2. **Budgets and texels:** as the bar above.
3. **Weld simulation:** flat faces at most 10% bent.
4. **Re-import of gear-2.fbx:**
   - 23 meshes, names equal to keys, sizes equal to the manifest ±0.01;
   - filed-frame centres equal to the manifest ±0.02 (catches a mirrored export: the Knight Pauldron's and the Forager mantle's centre x must be +0.10);
   - a manifest centre more than 0.06 from section 2 must be listed under OFFSET CHANGES.
5. **Sweep:**
   - **Geared set:** every clip in AnimationData and AnimationDataCard, minus `Cut_*`, `Keeper_*`, `Pose_*` and `Portal_*`, and minus every other class's card clip. For the Knight, `Class_Knight` is out and `Class_Knight_Card` is in. The run writes the list and stops if a clip falls in no set.
   - **Strict set:** rest; Hold* over Idle*, Walk, Run, Sprint, Sneak, Crouch*, Jump*, Fall* and Land* with Config's masks; those clips alone; the class's card clip.
   - **Loose set:** every other geared clip.
   - **Bodies:** Full (cape on, no held item), Held (each held kind), Hat (each Head row over the strict set plus Kill_Flex, Win_Dance1-3 and Respawn_Pop).
   - **Rules:**
     - (a) A piece penetrates any other body part by at most max(0.05, d + 0.05).
     - (b) A piece meets a held item, hat or cape by at most max(0.02, h + 0.02). d and h are how far the piece's own part already goes into that object in that frame. That is "as far as the bare body allows".
     - In the strict set, (a) and (b) hold in every frame.
     - In the loose set, an excess may last at most 4 consecutive frames (0.13 s) and never exceed 0.12. Each such run is written, and the worst per class goes into gear-10.
   - **Visible volume only** (the designer's R1 reading, accepted): only gear volume outside its own part counts, and (b) ignores points inside body parts.
6. **Band:** at most 15% per torso face at rest.
7. **Card read:** gear share of the card silhouette at least 0.05 without the head piece and at least 0.08 with it.
   - **7b:** the share without the head piece is at least 0.5 × the share with it.
8. **Parity:**
   - every class's triangles within ±20% of the median;
   - card share within ±40% of the median;
   - the Gem class is never the strict maximum of triangles, card share, rest width or check 14's outline gain;
   - the free class's share is at least 0.8 × the median.
9. **Colour** (as R1):
   - every main colour at ΔE2000 ≥ 12 from every rarity colour of Rank ≥ 2;
   - the Knight's main colours at ΔE ≥ 10 from #D8D8D8 and #5E5E66.
10. **Held, static.** In the Right Arm frame:
    - no right-arm piece meets the real mesh of any held kind (including the WoodPickaxe spike), any card prop at its grip or the mannequin stick by more than 0.02;
    - every belt's right side is at most 0.015 proud for torso z -0.30..+0.30.
11. **Hat envelope, static:** as R1.
12. **Shield face.** Projected face area ÷ true area:
    - at least 0.55 on the card (frame 0 of `Class_Knight_Card`);
    - at least 0.70 in the lineup (rest, front-left at eye level);
    - at least 0.80 from the front (rest, eye level; the hall door view).
13. **Kit build:**
    - roles, relief, bevels and wraps as bar point 1;
    - paint: luminance spread within the main-colour mask at least 0.05 (stop under 0.03); edge-light as bar point 3 (stop under 8%); gradient at most 12% (stop over 18%).
14. **Read at 30 studs:** gear pixels outside the bare silhouette at least 2.5% of the bare rig's pixels, in at least 2 of 3 views (front, front-right, side). FOV 70, 1920 × 1080.
15. **Card clip:**
    - AnimationDataCard holds exactly the CardClips clips;
    - `Class_Knight_Card` differs from `Class_Knight` only in the five la keys (diff written).

**Tool `make_atlas.py VW_ATLAS_GEAR=1`:** as R1, but the pieces come from R2's gear.blend and both sheets, and the Knight is posed on frame 0 of `Class_Knight_Card`. Only the 8 Class_ cells may differ from v4.

### 4. Filing and the boot copy (replaces section 4)
- **Stand-ins (luau-scripter):** `world/42a_gear_standins.luau`, rewritten from section 2 R2, run in Edit, idempotent.
  - It destroys every part with `GearStandIn = true` under `ServerStorage.ClassGearKit` and makes the 23 again.
  - Each stand-in: Size = the box, colour = the class's `Look.Torso`, SmoothPlastic, the R1 flags, `CFrame = CFrame.new(centre)`, `PivotOffset = CFrame:Inverse()`, attributes `GearStandIn` and `GearOffset`.
  - It never touches a MeshPart, and returns made and kept counts.
- **Real meshes (Game Master, after Gate G and Import 3D):** `world/42_file_gear.luau`, generated.
  - `assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)`.
  - It finds each MeshPart by key and destroys that key's stand-in.
  - It files the mesh under `ServerStorage.ClassGearKit.<Class>` with 41's frame and the R1 flags (RenderFidelity Automatic in a pcall, CollisionFidelity Box, SurfaceAppearance removed).
  - `TextureID` = the id of the piece's sheet: manifest `sheet` → `uploaded-gear.json` `GearAtlas1` or `GearAtlas2`.
  - It sets the attributes `GearOffset`, `GearClass` and `GearSlot`, and removes the import containers.
  - Expected: 23 filed, 0 missing, 0 stand-ins left.
  - It is written only when `uploaded-gear.json` holds both sheets with this run's pixel sha1s. The preview mode writes ids 0 and refuses to run.
- **Boot copy:** unchanged.

### 5. ClassGear (amends section 5: `Validate` only; the rest stands)
`Validate(cfg, kit, final)`:
- **Always:** every `CardClips` key is a Classes row, and every value is a clip in `ReplicatedStorage.Shared.AnimationDataCard`. The module is required in a pcall; on failure the problem is "card clip <name> missing".
- **With `final`:** `SheetIds` is non-empty, every template's TextureID is in `SheetIds`, and all pieces of one class share one TextureID.
- The signature and the R1 checks are unchanged.

### 6. Call sites (amends section 6: the Cards row)
**Cards:** `MetaUI.renderClass3D` calls `Icon3D.MountRig(portrait, "Class_" .. row.Id, row.Look, cardClip, prop, row.Id)`, with `cardClip = if Meta.ClassGear then Meta.ClassGear.CardClips[row.Id] else nil`.
- nil plays the key, as today.
- The cache key stays `Class_<Id>`.
- `AnimationPlayer` holds the clip only with Polish on.
- Every other row is unchanged.

### 7. Atlas v5 (amends section 7)
- v5 is re-rendered from R2's gear. R1's v5 was never uploaded, and it is archived.
- The Knight's cell poses frame 0 of `Class_Knight_Card`.
- Every non-class cell stays byte-identical to v4. IconRects is unchanged.

### 8. Honesty and content (replaces section 8)
- **Gear is the class's look, not an item.** Nothing is sold, granted, rolled, saved, listed or advertised. "Kit-quality" is a quality bar, not a product. No card, plate or panel text changes.
- **Robux reach, said plainly.** The Tank unlocks for 500 Gems, and Gems are sold for Robux (`MetaConfig.luau:747-784`). The Tank's gear comes with a class reachable by purchase. Nothing about gear changes a price, offer or descriptor.
- **The Gem class is not the showiest:**
  - 3,100 triangles, the median (the Miner has 3,500);
  - 3.57 wide (the Knight is 3.66);
  - the same 512 cell as every class;
  - parity on card share and the 30-stud outline;
  - gear-6 and gear-7 put the free Brawler beside it.
- **No piece reads as a prize:**
  - steel and iron only, with no gold or brass, gems, glow, Neon, particles or sparkle;
  - main colours at ΔE ≥ 12 from rarity colours;
  - the Knight stays off the paid Knight Helm and Knight Cape colours.
- **Content:**
  - no new weapon (the hammer hangs as a tool and the shield is defensive);
  - no syringes, pills or bottles;
  - the Medic's mark is a green plus and the shield's a chevron, with no crosses;
  - the mushroom is a brown bolete;
  - emblems carry no letters or real-world insignia;
  - no descriptor changes.

### 10. Checks (amends section 10; GearMarks stays 9)
- **Rows** adds `Validate`'s `SheetIds` rules (final only) and its `CardClips` rule (always). The control is unchanged.
- **Cards** adds two readings, each with its control:
  - the Knight rig's `AnimationPlayer.BaseClip(rig)` is "Class_Knight_Card", and every other card's is "Class_<Id>". Control: mount the Knight card with clip nil → "Class_Knight" → fails.
- **c114Gear** adds: with Polish off, the Knight card's BaseClip is "Class_Knight".
- **roblox-playtester Test 7:**
  - gear triangles from `gear-manifest.json`;
  - client `GraphicsTexture` with the Classes panel open, at most 160 MB.
- **Regression set:** R1's set, plus every check that reads `AnimationData.Clips` (the scripter greps; the merge never touches that table).

### 11. Future gear kits (new; a note only, nothing built)
**What a kit is.** A gear kit is a set id with rows shaped exactly like `Pieces.<ClassId>`:
- the same slots, at most MaxPerRig;
- the hat, held and cape zones;
- this section's bar and checks.

**How it maps onto ClassGear:**
- **Rows:** `Meta.ClassGear.Pieces.<KitId>` (for example `Knight_Crimson`). Keys are unique and never Index or cosmetic rows. Validate's "8 classes, 23 pieces" becomes "every class plus every kit row".
- **Art:**
  - one 512 cell on gear sheet 3 or later (four kits a sheet, +5.3 MB each);
  - templates in `ServerStorage.ClassGearKit.<KitId>`, filed by key by 42;
  - an optional `CardClips.<KitId>` row.
- **Wearing:** `ClassGear.Dress(rig, setId)` already takes any set id. Only the server caller changes: a resolver beside `LoadoutService.ClassOf` returns the owned, equipped kit for that class, or the class id. Cards pass the kit id.
- **Selling** is Aiden's later pricing gate:
  - a grant only inside the existing ProcessReceipt with its idempotent ledger;
  - ownership in a new profile field, which is a schema change needing its migration and the schema flag at that time;
  - no paid random kits unless declared;
  - whether a paid kit may exceed class parity is Aiden's call.

### Script Modifications (REVISION 2 rows; the R1 rows stand)
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SH/MetaConfig | R1 Pieces, `SheetId` | <ul><li>Pieces per section 2 R2: Knight Shield Offset (0, -0.60, -0.375); Forager LeafMantle Slot `ShoulderR`; Medic ArmBand Offset (0, 0.70, 0); other offsets unchanged.</li><li>`SheetId` is replaced by `SheetIds = {}`.</li><li>`CardClips = { Knight = "Class_Knight_Card" }`.</li><li>Types updated.</li></ul> | – | Polish off: nil. Serialized with Slice 6's MetaConfig edits; re-read the Studio source first |
| SH/ClassGear | R1 Validate | Section 5 amendment | AnimationDataCard (pcall) | Never throws |
| SH/AnimationDataCard (NEW, generated) | – | `art/anim/AnimationDataCard.luau`, installed by MCP Source write (one clip, small) | – | Never edited by hand. Never required with Polish off. Replicates a few KB of data |
| CTL/AnimationPlayer | Loads `AnimationData.Clips` (`:194`) | After that loop: if `Theme.Polish.Enabled` and `Shared:FindFirstChild("AnimationDataCard")`, require it and run the same per-clip preparation for each clip whose name is not already present. A duplicate gets one warn and is skipped | Theme, AnimationDataCard | Polish off: byte-for-byte today's behaviour. Cues (`ANIM.Clips`) are untouched; card clips are never cued |
| CTL/MetaUI | renderClass3D passes gearClass | Also passes `cardClip` (section 6) | Meta.ClassGear.CardClips | nil keeps today's clip |
| world/42a | R1 table | R2 table; replaces every stand-in, never a MeshPart | section 2 | Rerun in Edit: 23 |
| world/42 (generated) | – | Per-piece sheet id; two-sheet guard | manifest, uploaded-gear.json | Refuses with id 0 |
| C125 harness (MetaHarness/GearHarness), CutsceneProbe | R1 marks | Section 10 amendment | AnimationPlayer.BaseClip | Controls fail first |
| tools: make_gear.py, make_atlas.py, author_clips.py (`VW_ANIM_CARD`), clips_to_luau.mjs (`--module`) | R1 | Section 3 | read-only mirror and art | Frozen list, check 1 |

### Data Flow
Unchanged. No remote is added or changed, and card clips are local display only.

### Config (replaces the changed rows; every other row stands)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| SheetIds | {string} | {} | Validate (final), 42, C125 | The two uploaded gear sheets (GearAtlas1, GearAtlas2). Set with `ATLAS_V5` after the upload. Replaces `SheetId` |
| CardClips | {[string]: string} | { Knight = "Class_Knight_Card" } | MetaUI, Validate, make_gear.py, make_atlas.py, C125 | A class (or a future kit) whose card needs its own pose names it here: a row, not code |
| Pieces.<ClassId> | {GearPiece} | section 2 R2's 23 rows | as R1 | New gear is a row |

**Tool constants** (`make_gear.py`):

| Group | Constants |
|---|---|
| Budgets and parity | MAX_TRIS_PIECE 1800, MAX_TRIS_CLASS 3600, PARITY_TRIS 0.20, PARITY_SHARE 0.40, FREE_SHARE_MIN 0.8 |
| Texels and sheets | PX_STUD_CARD 110, PX_STUD_MIN 90, PX_STUD_STOP 75, GUTTER_PX 8, DILATE_PX 16 |
| Colour | RARITY_DE_MIN 12, KNIGHT_PAID_DE_MIN 10 |
| Clearances | HELD_TOL 0.02, HAT_TOL 0.02, LOOSE_FRAMES_MAX 4, LOOSE_DEPTH_MAX 0.12, RIGHT_ARM_MIN_Y 0.58, SLIVER_MAX 0.045, RIGHT_BELT_MAX 0.015, SHOULDER_CREST_MAX 0.125, INNER_CUT 0.30 |
| Shield face | SHIELD_FACE_CARD 0.55, SHIELD_FACE_REST 0.70, SHIELD_FACE_FRONT 0.80 |
| Reads | BARE_SHARE_MIN 0.05, HEAD_SHARE_MIN 0.08, BARE_OF_HEAD_MIN 0.5, OUTLINE_30_MIN 0.025 |
| Build and paint | RELIEF_MIN 0.015, RELIEF_MAX 0.08, BEVEL_MIN 0.025, BEVEL_MAX 0.06, PAINT_SPREAD_MIN 0.05 (stop 0.03), EDGE_LIGHT_MIN 0.12 (steel 0.35, stop 0.08), GRADIENT_MAX 0.12 (stop 0.18) |

**Content tables:**
- `gear-manifest.json`: 23 rows.
- `uploaded-gear.json`: GearAtlas1 and GearAtlas2 {id, sha1}, then the 23 MeshIds.
- `art/uploaded-voxel.json` gains AtlasV5.
- `content/assets.json` gains both sheets and AtlasV5 (gate C3).
- `card-clips.json`: 1 clip.

### Existing System Interactions (added rows; the R1 rows stand)
| System | Interaction | Edge cases |
|---|---|---|
| AnimationPlayer | Merges AnimationDataCard, Polish only | Duplicate names are refused. Only the Knight card plays `Class_Knight_Card`. Polish off: never required |
| AnimationData readers (checks, cues) | Read `AnimationData.Clips` directly | The merge lives in AnimationPlayer's own table, so counts and cue indices are unchanged |
| Icon3D / C53 | Takes the clip argument it already has | Same rig budget, same cache key |
| Two gear sheets | Both load with the Classes panel; in a match, one per class nearby | The first panel open may show untextured gear (Risk) |

### Build Order (replaces Build Order, from here)
State at the last commit: the stand-in build is in Studio, C125 is 8/9 on stand-ins, mirror-gate fails on one Selene error and review is running. R1 art is not uploaded.

1. **Game Master, now.** Move R1's superseded art to `T-Interactive/_archive/2026-11-07/voxelwars-gear-r1/` with a manifest (never delete):
   - `art/gear/gear_atlas.png` and `gear-1.fbx`;
   - the six R1 stills;
   - `art/icons/atlas-v5.png`, `atlas-v5-proof.png` and `icons-v5.json`.

   The R1 portraits there feed gear-9.
2. **experience-designer, first** (Blender headless, short):
   - `Class_Knight_Card`, then `card-clips.json`, then `AnimationDataCard.luau`;
   - the frozen check on `vw_anim.blend`, `clips.json` and AnimationData;
   - `knight-card-strip.png`.
3. **luau-scripter, inside the open review loop**, under the DevPlayLock (one scripter at a time with Slice 6's):
   1. Close the open Selene error and the open C125 mark.
   2. MetaConfig R2 rows, `SheetIds`, `CardClips` and types.
   3. `ClassGear.Validate`.
   4. Install `AnimationDataCard`.
   5. The AnimationPlayer merge.
   6. The MetaUI line.
   7. Rerun 42a in Edit (23 stand-ins at R2 sizes).
   8. The C125 and c114Gear readings.

   Prove C125 9/9 on stand-ins (without `final`), every control failing first, then the regression set.
4. **experience-designer, in parallel with 3:**
   - `make_gear.py` R2 (sheets, gear-2.fbx, .blend, manifest, the 42 preview, checks 1-15);
   - `make_atlas.py VW_ATLAS_GEAR=1`;
   - every Gate G still.

   OFFSET CHANGES go to the scripter inside step 3's loop.
5. **Game Master:**
   1. Mirror, then mirror-gate PASS.
   2. luau-reviewer until PASS.
   3. roblox-playtester, eight tests on the stand-in build (Test 7 with R2's figures), until PASS.
   4. Save in Studio: by Aiden, or by computer use only with his OK; never Publish.
6. **Gate G (Aiden).** Changes go back to step 4.
7. **Game Master, the art:**
   1. Upload `gear_atlas_1.png`, `gear_atlas_2.png` and `atlas-v5.png` (MCP `upload_image`, served on 127.0.0.1 for the upload only). Read each back with `CreateEditableImageAsync`.
   2. Record the ids in `uploaded-gear.json`.
   3. Rerun `make_gear.py`: only `world/42` changes.
   4. Import 3D `gear-2.fbx` (by Aiden, or by computer use under his Gate G yes): Stud, factor 1, Merge Meshes off, No Rig.
   5. Run 42 (expect 23/0/0).
   6. Set `IconRects.ATLAS_V5` and `Meta.ClassGear.SheetIds`.
   7. In Edit, check flags, PivotOffset, TextureID and GearOffset.
8. **Delta review:**
   - mirror and mirror-gate PASS;
   - luau-reviewer on the changed lines and 42's output;
   - playtester Tests 6 and 7.
9. **Game Master in play:**
   - `t125Begin {final = true}`, C125 9/9 on the real meshes, the regression set;
   - stills: `gear-look-01-cards`, `-02-hall` (the Knight's shield facing the door, plus the Tank), `-03-training-knight`, `-04-bedwars`, `-05-knight-card` (mid-loop);
   - save.
10. **computer-player:** the walkthrough.
11. **Aiden:** the look in play (the open in-play ask).

### Part Budget impact (replaces Part Budget impact)
| Area | R1 | R2 | Against |
|---|---|---|---|
| Parts | +71 | +71 (unchanged) | 2,443 of 5,000 |
| Per character | ≤ 1,500 tris | ≤ 3,600 tris (targets 2,900-3,500), 3 MeshParts, one 1024 sheet, Dress under 1 ms | kind `gear` |
| Per card | ≤ 1,500 | ≤ 3,600 gear tris plus the rig and prop. The 8-card panel holds about 25,400 in client viewports, only while open, and loads both sheets (10.6 MB). No extra viewport | C53 |
| Per mannequin | ≤ 1,500 | ≤ 3,600; the hall's 8 total about 25,400 | Town measured 231,695 (vault-chests report) + 25,400 = **about 257,100 of 350,000** (about 92,900 left). On paper this exceeds the town plan's 14,000 reserve by 11,400; the plan's zone caps sit about 104k above the measured town |
| Per match | ≤ 16 × 1,500 | ≤ 3,600 per real class player (bots wear none). Worst case 16 real players = 57,600; typical 1-4 = 2,900-14,000. Proposed match budget: gear ≤ 60,000 | Plus up to about 57k arena decor (architecture-arenas.md). Levers: `InMatchMaxPerRig` 2 (cuts about a third) and RenderFidelity Automatic |
| Texture | +2.8 MB | +10.6 MB (two 1024 sheets with mips); v5 replaces v4 (+0) | About 105 (with arena sheet 5) → **about 116 of 160 MB** |
| Scripts | +1 | +2 (ClassGear, AnimationDataCard) | – |

### PLAY-TEST WALKTHROUGH (amends steps 2 and 3; everything else stands, proof GearMarks 9)
- **Step 2, new expectations:**
  - `Mannequin_Knight` has `ClassGear_ForearmL` (the shield on the forearm's front, its face toward the door, +X) and `ClassGear_ShoulderR`.
  - `Mannequin_Forager` has `ClassGear_Belt` (the basket at its front-left hip, the world -Z side) and `ClassGear_ShoulderR` (the leaf mantle).
  - `Mannequin_Tank` has both pauldrons and the gauntlet.
  - Take a still.
- **Step 3 adds:** `C125Cards` also reads the Knight card's BaseClip = "Class_Knight_Card", and every other card's "Class_<Id>".

### Risk Areas (replaces Risk Areas)
- **[MEDIUM] Triangle cost about 2.6× R1.**
  - Mitigation:
    - caps stop the run;
    - the match budget is 60,000;
    - `InMatchMaxPerRig` 2 and RenderFidelity Automatic;
    - Test 7 and the arenas' Studio reading of `SceneTriangleCount`.
  - Real phones remain unmeasured (V9, ask 13).
- **[MEDIUM] Texture +10.6 MB (about 116 of 160).**
  - Mitigation: two sheets only. A third arrives only with a future kit, and costs +5.3 MB.
- **[MEDIUM] A merge in AnimationPlayer, a core client module.**
  - Mitigation:
    - Polish only;
    - duplicates refused;
    - cues untouched;
    - C125 Cards and c114 read BaseClip;
    - the reviewer reads the merge against `:194`.
- **[MEDIUM] Clipping in motion.**
  - Strict clips must clear the bare-body allowance.
  - Loose clips allow at most 4 frames, at most 0.12 deep.
  - gear-10 shows Aiden what remains.
- **[MEDIUM] Painted light on moving limbs.**
  - The gradient is capped at 12%; the read comes from AO, edge-light and material.
- **[MEDIUM] Whole-place worst case with Training arenas** (pre-existing, as R1). Routed to the Game Master with Slice 6's cap.
- **[MEDIUM] Team readability.**
  - The band rule is unchanged, and the Forager strap stays at most 15%.
  - The red Brawler wraps sit on the arm, outside the band.
- **[LOW] The front-mounted shield beside the leg** (0.055 clear at rest). The sweep proves strides and Bow_Draw.
- **[LOW] Class_Equip has no mid-match guard** (live in v53). It is routed as in R1; not part of this slice.
- **[LOW] Stills flatter Roblox** (Eevee and the weld simulation). The step 9 stills in Studio are the truth.
- **[LOW] The first panel open may show gear untextured** for a few frames.
  - If seen, add one `ContentProvider:PreloadAsync` on `Assets.Gear` at the first panel open.
- **[LOW] RenderFidelity Automatic on cards.** If a card reads coarse, set Precise in 42 (one line).
- **[LOW] Weekly limit with two slices at once.**
  - Stand-ins let the code finish before the art.
  - The designer's clip step is short and runs first.
- **Rollback:**
  - Polish off restores today's cards, mannequins, characters and atlas, and AnimationDataCard is never required.
  - `git revert` the code.
  - Delete `ServerStorage.ClassGearKit` and `ReplicatedStorage.Shared.AnimationDataCard`.
  - Set `IconRects.ATLAS_V5 = ""`.
  - R1 art is in the archive.

### WAITING ON AIDEN (replaces WAITING ON AIDEN)
This revision answers Aiden's R1 Gate G answer of 2026-11-07, so the Game Master resolves that entry with his answer. The R1 in-play ask (Gate H and the C114 flip) stays open, unchanged, and is not re-added. No pricing or spending gate is raised: nothing is sold, and Blender is free.

- { "gate": "studio_ui", "ask": "Gate G, revision 2 (kit-quality gear), before anything is uploaded or imported: look at art/gear/gear-7-closeups.png (each class's signature piece at storefront size, the bar for kits that could one day be sold), gear-9-before-after.png (first pass beside this one), gear-1-portraits.png, gear-2-lineup.png, gear-3-back.png, gear-4-hats.png (now with head turns under the Knight Helm), gear-5-contact.png, gear-6-compare.png, gear-8-thirty.png (all eight at 30 studs, as in play), gear-10-motion.png (the clipping that remains in dances and actions), gear-11-sheets.png, art/anim/knight-card-strip.png and art/icons/atlas-v5-proof.png. Say yes, or what to change per class. Points to decide: (1) the quality bar, with steel and stitched-leather construction and one emblem per class, and no gold, gems or glow; (2) the Knight's shield now sits on the front of the forearm, and only with Polish on its card plays a new pose with the shield arm low, so the face shows; (3) the Forager now reads by a leaf mantle on the near shoulder and a basket at the front-left hip, not mainly by its bandana; (4) the cost: about 25,400 triangles in the Classes hall, at most 3,600 per class player in a match, and +10.6 MB of texture (about 116 of 160 MB), not yet measured on a phone; (5) the Tank, the one class reachable with Robux, stays at the median and is not the showiest. A yes also lets the Game Master upload gear_atlas_1.png, gear_atlas_2.png and atlas-v5.png to your account, import gear-2.fbx through Import 3D and save the place (computer use only with this OK, foreground checked first, never Publish). Live (v53) is unchanged and nothing is published.", "since": "2026-11-07" }

ARCHITECTURE COMPLETE
