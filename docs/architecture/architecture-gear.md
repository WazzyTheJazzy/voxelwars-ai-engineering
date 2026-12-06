# VOXELWARS CLASS GEAR — Architecture Document

> REVISION 2 (2026-11-07, after Aiden's Gate G answer) follows here and supersedes every section it names; revision 1 stands elsewhere.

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

**Game Master erratum (2026-11-09, from the delta review: luau-reviewer-s67-delta-gear #3 and -polishoff #1; scripter r2-wiring ISSUES #1).** Wherever this revision says to read a card's clip with `AnimationPlayer.BaseClip(rig)` (section 10, the C125 Script Modifications row, walkthrough step 3, the risk table), read **the clip the card rig plays on its Action layer (`AnimationPlayer.DebugState` action)** instead. `Icon3D.MountRig` plays the card clip with no Layer, so it lands on the Action layer, while the Base layer holds the preview's Idle. The harness and CutsceneProbe already read it this way; the expected values ("Class_Knight_Card" for the Knight, "Class_<Id>" for the others, "Class_Knight" with Polish off) are unchanged.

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


---
Cycle: voxelwars polish round, Slice 7 (class gear, modelled in Blender), ultracode wave 1 | Studio: not provided (place "VoxelWars", placeId 102398406188704). I made no Studio calls. | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-gear.md (I have no Write tool, so the Game Master files this message there and as T-Interactive/games/voxelwars/architecture-gear.md)
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (house style), architecture-town.md, architecture.md, plus architecture-fidelity.md (the rig and the part plan) and architecture-hub.md (the worn-part plan) | Task: TYPE C. Specify class gear: each of the 8 classes gets 2-3 hand-modelled gear pieces, so classes read as distinct on cards, on mannequins and in play. Kits: T-Interactive/kits/README.md. Content label: the game's declared label. No monetization, paid random items, free text, trading or price change.
Task type: C-HYBRID | Genre: VoxelWars, a Hypixel-style voxel minigame network with a walk-in town hub (Aiden's choice; unchanged)
Feature: class gear. 23 hand-modelled MeshParts (2-3 per class), welded to the blocky rig and shown on the Classes cards, on the Classes hall mannequins, and in Bed Wars, Sky Wars and Training for the class in play.
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06). Class gear changes no loop, metadata or place structure, so I ran no new check. Distinct class silhouettes are common to class-based games, and these pieces copy no Easy.gg BedWars kit outfit and sell nothing. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands, and keeping it is Aiden's call.
CONTENT LABEL TARGET: 16+ declared (label Mild: Violence Repeated/Mild; paid random items declared with the policy API respected; this feature changes none of it)
KITS USED: none
PART BUDGET: 2443 (hard limit 5000; actual before this cycle 1836 Workspace.Map parts in play, measured, and 2372 with every runtime actor at its planned maximum; this feature adds at most 71; arena parts are counted per match by house convention: one Training arena at its 500-block cap adds 1,067, so two capped arenas fit at 4,577 and a third does not, with or without gear)

## REVISION NOTES
| # | Verdict | What changed, or why not |
|---|---|---|
| 1 | ACCEPTED | **Verified.** `Theme.luau:732` puts `Head_KnightHelm`'s base at head y -0.75. Its manifest row (`art/models/manifest.json:1990-2008`: 1.875 × 1.875 × 2.0625, centre (0, 0.9375, -0.0938)) spans rig y 4.5..6.375, x ±0.9375.<br>**Change.** Added a **hat envelope**: the union of all five Head rows at their Worn offsets (section 1). Every shoulder piece now has an inner-top cut: above the arm top, nothing within 0.21 of the arm's inner face.<br>**Checks.** The C125 Hat mark (`t125Hats`) and `gear-4-hats.png` now cover all 5 Head rows. The Hat mark checks each hat against its own `Worn.Head` row, not C40's fixed band (`MetaHarness.luau:1681`, where the KnightHelm's centre at +0.19 would fail).<br>**Rejected alternative:** a per-hat `HatSkips` for shoulders. It would remove the Knight's camera-side pauldron exactly when a Knight wears the Knight Helm. |
| 2 | ACCEPTED | **Verified.**<ul><li>Held block: `InventoryService.luau:181`, right-arm y -1.5..-0.75.</li><li>Sword: `Config.luau:111` with `:174`, pivot (0, -0.495, -0.88).</li><li>Bow stave (`Config.luau:122-123`, scale 0.8, `Bow_Stave` 1.8 × 3 × 0.4): its box spans arm y -0.97..+0.47 and z -1.65..+0.75, through the forearm.</li></ul>**Change.** The `ForearmR` slot is removed. Right-arm gear now sits only at y ≥ +0.50 and z ≥ -0.60. The Brawler's right wrap becomes a headband. make_gear.py runs a static Right Arm test against the real meshes of every held kind, every card prop (`RigPreview.AddProp` grips) and the mannequin stick (check 10). |
| 3 | ACCEPTED | **Verified:** `Config.luau:2198-2220` (Kill_Flex, Place_Left, Respawn_Pop, Lose_Slump and others), `TrainingPanel.luau:247-254`.<br>**Change.** The sweep now takes every clip in `AnimationData.Clips`, plus Hold* composed over locomotion, in held, hat and cape runs (check 5). |
| 4 | ACCEPTED | **Verified:** `IconRects.luau:53-57` exports only `Atlas`, `AtlasV3`, `Cell`, `V4Only` and `Rects`.<br>**Change.** IconRects now also exports `AtlasV4` and `AtlasV5`. C125 Cards and `c114Gear` read those fields. |
| 5 | ACCEPTED | **Verified:** `RigPreview.Clone` returns `Model?` (`RigPreview.luau:94`) and `MountRig` returns a boolean (`Icon3D.luau:608`).<br>**Change.** RigPreview stamps `GearAdded` and `GearMs` on the rig. C125Cards reads them from the mounted rig. |
| 6 | ACCEPTED | **Verified:** `MetaConfig.luau:363-364`, `CharacterSkin.luau:135, 263-269`.<br>**Change.**<ul><li>Each gear row gains `HidesHair`: true for the cap, the hard hat and the bandana, which have brims or rims; false for the snug bands.</li><li>CharacterSkin applies `HairHiddenUnderHat` when the worn `ClassGear_Head` has `GearHidesHair` = true. That is one predicate plus the child watch, inert with Polish off.</li><li>The head-piece rule now allows brims only on HidesHair pieces.</li><li>`gear-6-compare.png` shows two non-default hairs.</li></ul> |
| 7 | ACCEPTED | **Verified:** with Voxel3D on, `CosmeticService.luau:178-192, 200` hangs the filed CapeMesh (0.375 deep, centre z +0.0938). The worn cape spans torso z +0.376..+0.751.<br>**Change.** The envelope, the sweep body and `gear-3-back.png` now use the real `CapeMesh_Starter`. The clearance rules were already right, because the front face is the same. |
| 8 | ACCEPTED | **Change.** `weld.Parent = clone` is now stated in `Dress`. The Redress mark asserts that no `GearWeld` exists outside a `ClassGear_*` part. |
| 9 | ACCEPTED | **Verified:** the Tank unlock is 500 Gems (`MetaConfig.luau:635`); Gems are sold for Robux (`:747-754`); the Gem Vault holds 500 Gems (`:781-784`).<br>**Change.**<ul><li>The Tank is trimmed to 1,260 triangles and 3.55 studs across. It is no longer the widest set (the Knight is, at 3.68) and no longer the most detailed (the Miner is, at 1,460).</li><li>The Brawler rises to 1,140 triangles.</li><li>Parity rules stop the run (check 8).</li><li>Section 8 now says plainly that the Tank's look can be reached with a Robux purchase.</li><li>A free-versus-Gem still is added, and Gate G names this point.</li></ul> |
| 10 | ACCEPTED in part | **Fixed:**<ul><li>The arithmetic: bots, keepers and statues are 256 (the 456 row double-counted 200).</li><li>The map figure is the measured 1,836 (`reports/v1/luau-scripter-vault-real-checks.md:62`).</li><li>The PART BUDGET line now states the arenas.</li><li>My invented 2 × 250 decor figure and the reference to a nonexistent `architecture-arenas.md` are removed.</li></ul>**Added:**<ul><li>A two-arena Workspace reading in playtester Test 7 and in C125 Match.</li><li>An `InMatchMaxPerRig` lever (rows are in priority order).</li></ul>**Rejected:** "trim gear so the worst case stays under 5,000". `Config.Training.MaxArenas` is 4 (`Config.luau:537`), and four capped arenas already give 2,372 + 4 × 1,067 = 6,640 before gear. Gear's 71 parts do not move the threshold: two capped arenas fit before and after, a third fits in neither. This is routed as a MEDIUM risk to the Game Master. |
| 11 | ACCEPTED | **Change.** The build order now runs mirror, gate, reviewer (until PASS) and playtester on the stand-in build before Gate G, then saves that reviewed build. After import, a delta review and C125 on the real meshes come before the second save. |
| 12 | ACCEPTED | **Verified:** `Head_KnightHelm` is `#D8D8D8`, Rare, from crates (`MetaConfig.luau:1166-1172`). `Cape_Knight` is `#5E5E66`, Rare, from crates and sold for 200 Gems (`:1399-1404`, `:741`).<br>**Change.**<ul><li>The Knight's kit is now a navy field with a linen chevron, dark-iron rims and a boiled-leather pauldron. No bright steel.</li><li>Check 9 holds the Knight's main colours at ΔE2000 ≥ 10 from both paid items.</li><li>Gate G shows the bare Knight beside the Knight wearing the helm and cape.</li></ul> |
| 13 | ACCEPTED | **Change.**<ul><li>The Scout neckerchief is now pine teal `#2F7F7A`.</li><li>The Builder cap is now mustard ochre `#B8902A`.</li><li>The Scout lenses are now sea-glass `#8EC6D0`.</li><li>Check 9 stops the run when a piece's main colour is within ΔE2000 12 of any rarity colour of Rank ≥ 2 (`MetaConfig.luau:652-659`).</li></ul> |
| 14 | ACCEPTED in part | **Verified:** `ClassService.luau:110-134` has no Mode guard, and `LoadoutService.luau:35-45` re-reads the profile every life. The only client caller is `MetaUI.luau:1237`, and the hub panels are disabled whenever `Mode` is set (`MetaUI.luau:1406`). So a guard refuses nothing a real player sends.<br>**Change.**<ul><li>The draft's "intended" wording is withdrawn.</li><li>The gap predates this slice and is live in v53. It is routed as a LOW fix (Risk Areas), and is not built in this slice.</li><li>Gear keeps reading `LoadoutService.ClassOf`, so gear and stats can never disagree.</li></ul>**Rejected:** pinning the class at match start. That changes LoadoutService's stats path outside Polish. |
| 15 | ACCEPTED | **Change.**<ul><li>Mannequin gear (about 9,880 triangles) is now counted against the town reserve (`architecture-town.md:591`): 14,000 → 4,120 left.</li><li>42 files gear with `RenderFidelity Automatic`, not 41's Precise.</li><li>Gear triangles are added to playtester Test 7.</li></ul> |
| 16 | ACCEPTED | **Change.** `Validate(cfg, kit, final)` returns its problems and the stand-in count separately. Stand-ins count as a problem only when `final` is true, which the Game Master passes after running 42. |

## Overview
**Today, a class changes nothing visible:**
- **Cards:** `MetaUI.renderClass3D` → `Icon3D.MountRig` → `RigPreview.Clone` shows a fresh rig with skin, a chest band in the class colour and Kit[1] in the right hand.
- **Mannequins:** each holds a plain 0.4 × 2.4 × 0.4 coloured stick.
- **In play:** `LoadoutService` changes stats and items only.

**After this feature, with Theme.Polish on (Studio only until Gate C):**
- Every class wears 2-3 chunky, bevelled, hand-painted pieces in the town kit's style.
  - Each class has at least one signature piece on the side the card camera sees (front-right).
  - No piece sits on the back (cape), on the right forearm or hand (held items), or inside the space any hat can fill.
- The pieces show in four places:
  - the 8 class cards (3D);
  - the low-end flat card, Index cells, the match HUD class chip and the unlock toast, through a re-rendered icon atlas v5;
  - the 8 mannequins in the Classes hall;
  - the player's own character in Bed Wars, Sky Wars and Training, for the class in play there (the equipped class, or the Training trial class).
- A worn hat cosmetic wins: the gear's head piece is left off, and every class still reads without it.
- Nothing is sold, granted, listed or saved. Gear is not a cosmetic row, so the Locker, Index, crates, store and C40's Index total of 44 never see it.

**Where I depart from the plan, and why:**
1. **23 pieces, not about 20.** The Tank's two pauldrons are a mirrored pair, and each half follows its own arm.
2. **The Knight gets no helm.** `Head_KnightHelm` is a Rare crate hat and `Cape_Knight` a 200-Gem store offer. The Knight reads by its shield and pauldron, painted away from both paid items' colours.
3. **No right-forearm slot.**
   - The held block, every tool and the bow stave sit on the right forearm (REVISION 2).
   - The right arm carries gear only at y ≥ +0.50.
   - The Brawler therefore wears a headband, not a second wrap.
4. **Templates are filed in `ServerStorage.ClassGearKit`, not saved into ReplicatedStorage.**
   - The server copies them to `ReplicatedStorage.Assets.Gear` at boot, and only with Polish on.
   - Reason: a folder saved in ReplicatedStorage would replicate to every client on a Polish-off publish (C114's spirit).
5. **In-play gear goes on through a `MatchEvents` "Spawned" listener in ClassService, not an edit of MatchService.**
   - Spawned fires in `Match.SpawnPlayer` (`MatchService.luau:379`) right after `CosmeticService.Dress` (`:374`), so the hat is already known.
   - The bus pcalls each listener (`MatchEvents.luau:49-53`).
   - Slice 6 edits MatchService at the same time, and this keeps the two slices out of each other's file.
6. **The flat class cells go into a new `atlas-v5.png`.** It is selected only with Polish on and an uploaded id. `atlas-v4.png` stays frozen.
7. **The hub walk-around stays bare** (recommended; section 9).
8. **CharacterSkin gets one predicate:** HidesHair head pieces hide side hair as hats do (REVISION 6). It is inert with Polish off.

## Feature Scope
- **Flavour:** C-HYBRID. Art (23 meshes, one sheet, one icon atlas) plus code: one new Shared module, six changed scripts and test code. Nothing in Workspace.Map or MapTown changes, so world-builder is not needed.
- **Agents:**
  - experience-designer: Blender only. `make_gear.py`, the sheet, the FBX, stills, the `make_atlas.py` gear mode.
  - luau-scripter: rows, module, call sites, stand-ins, checks.
  - Game Master: mirror, gate, saves, uploads, Import 3D, filing.
  - Then luau-reviewer, roblox-playtester and computer-player.
- **World changes:** none to any map. New saved instances only in `ServerStorage.ClassGearKit`. Run-time instances: `ReplicatedStorage.Assets.Gear` (Polish only) and `ClassGear_*` parts on rigs.
- **Current actuals I designed against:**
  - Workspace.Map in play: 1,836 parts (1,828 at boot plus 8 run-time items; `reports/v1/luau-scripter-vault-real-checks.md:62`).
  - Mannequins: 8 × 9 = 72 parts in Workspace.HubActors.
  - A player: 13 parts planned (rig 8, held 1, hat ≤ 2, cape 2; `architecture-fidelity.md:694`).
  - Bots 208, keepers 24, statues 24 (`:695-698`).
  - A Training arena at its 500-block cap: 1,067 (`reports/v1/luau-scripter-polish-fixes1.md:73`).
  - GraphicsTexture: about 100 of 160 MB.
  - Mirror: 122 scripts.
  - Classes are BedWars and SkyWars only (`MetaConfig.luau:500`); Training plays as BedWars (`Config.luau:549`).
- **Gates:**
  - Gate G (Aiden): the stills, before any upload or import. It gates only the art.
  - Then the look in play, folded into Gate H if that is still open.

## Feature Design

### 1. The rig is the gear's world (studs, `Config.Character.Rig`, PxStuds 0.1875)
The rig faces -Z, its right is +X, feet at y 0 (`Config.luau:139-187`). At rest every part's own frame has the rig's axes. Every number below is in the frame of the part a piece attaches to.

| Part | Size X × Y × Z | Centre in the rig | Faces in its own frame | Joint |
|---|---|---|---|---|
| Head | 1.5 × 1.5 × 1.5 | (0, 5.25, 0) | top +0.75, front -0.75; eyes painted at y -0.19..0 on the front | Neck at (0, -0.75, 0) |
| Torso | 1.5 × 2.25 × 0.75 | (0, 3.375, 0) | top +1.125, bottom -1.125, front -0.375, back +0.375, sides ±0.75 | RootJoint at its bottom |
| Left Arm | 0.75 × 2.25 × 0.75 | (-1.125, 3.375, 0) | outer -0.375, inner +0.375 (touches the torso), hand end -1.125 | Left Shoulder at (0, +0.75, 0) |
| Right Arm | 0.75 × 2.25 × 0.75 | (1.125, 3.375, 0) | outer +0.375, inner -0.375, hand end -1.125 | Right Shoulder at (0, +0.75, 0) |
| Legs | 0.75 × 2.25 × 0.75 | (±0.375, 1.125, 0) | hang from the HumanoidRootPart | never a slot |

**Reserved zones.** No piece enters these at rest, and make_gear.py's checks (section 3) prove it in motion.

- **Team band** (`art/skins/upload/TeamBand.png` rows 128-352 of 512, stretched over every torso side): torso y -0.42..+0.56 on the front, back and sides.
  - Gear covers at most 15% of the band on any face.
  - Only the Forager's 0.18-wide strap crosses it, at 14% of the front.
  - In Bed Wars this band is the team colour.
- **Held items: the Right Arm below y +0.50, and in front of z -0.60.** Everything held is welded to the Right Arm, so the test is static in that arm's frame (check 10). With Polish on:

  | Held thing | Where it sits on the Right Arm |
  |---|---|
  | Held block (`InventoryService.luau:181`, `HeldBlockSize` 0.75) | centre (0, -1.125, -0.125): y -1.5..-0.75, z -0.5..+0.25 |
  | Sword, Knife, Pickaxe, Axe, Shovel (`Config.luau:111-115`, `HeldScale` 0.75) | C0 = (0, -1.125, -0.25) · grip, C1 = pivot. WoodSword pivot at (0, -0.495, -0.88); the handle runs up and forward from the fist and crosses y -0.95 at z ≈ -0.41. Pick and axe heads rise to y ≈ +0.56 at z ≤ -0.7 |
  | Food (`:120`, scale 0.42) | centre (0, -1.125, -0.60): y -1.76..-0.50 |
  | Bow stave (`:122-123`, `Bow_Stave` at 0.8, StaveCentre 0.1) | box centre (0, -0.245, -0.45): y -0.97..+0.47, z -1.65..+0.75, x ±0.16. Its limbs cross the forearm's front and back |
  | Card prop (`RigPreview.luau:121-137`) | FlatGrip as the sword; BlockGrip at (0, -1.475, -0.45), scale 0.4: Wool and Golden Apple cubes about 1.12 across |
  | Mannequin stick (`ClassService.luau:204`) | centre (0, -1.125, -0.9), long along Z: z -2.1..+0.3 |

  Right-arm pieces therefore stay at y ≥ +0.50 and z ≥ -0.60. Hip hangers on the right of the torso stay at z ≥ -0.06, behind any held item.
- **Hat envelope.** This is the union of the five Head rows (`Theme.luau:731-737` with `art/models/manifest.json`):
  - KnightHelm: head-frame y -0.75..+1.125 (rig 4.5..6.375), x ±0.9375, z -1.125..+0.94.
  - Beanie and PumpkinHat: from head y +0.2.
  - Crown: from +0.55.
  - FlameHalo (2.25 wide): from +0.8.

  **Rule:** above rig y 4.5 (the arm tops and the torso top), no piece other than the head piece goes inside rig |x| < 0.965 and z -1.15..+0.96. Every shoulder piece has an **inner-top cut**: above the arm top (arm y +1.125) nothing at arm x < -0.16 on the right arm or > +0.16 on the left. That is the inner 0.215 of the arm top.
- **Cape envelope** (the worn `CapeMesh_*`: 1.875 × 3 × 0.375, centre z +0.0938, hung from `Worn.Cape` (0, 1.5, 0) at `CapeJointC0` (0, 1.125, 0.47)): torso x ±0.94, y -1.875..+1.125, z +0.376..+0.751.
  - The torso's back face carries nothing. Belts and straps run round the front and sides only and stop at the back corners.
  - Arm pieces within 0.19 of the arm's inner face keep z ≤ +0.37: pauldrons also have their inner-back corner cut.
- **Under the arms:** the arms touch the torso. Belt sides and sleeve inner faces sit inside the neighbouring part at rest (hidden) and are at most 0.06 thick there.
- **Under the head:** nothing on the torso goes above y +1.12.
- **Legs:** nothing hangs in front of or behind a thigh. Hip hangers sit at torso |x| 0.78..1.26, y -1.15..-1.9, outside the legs (|x| ≤ 0.75) and below the hands.
- **Head pieces:**
  - A shell at most 0.12 off the head.
  - Nothing on the front face below y +0.20 (the eyes).
  - A brim or rim may stand up to 0.45 out at head y ≥ +0.20, but only on a row with `HidesHair = true`.

**Slots** (`Meta.ClassGear.Slots`, slot → part):

| Slot | Part | Zone (in that part's frame) |
|---|---|---|
| Head | Head | the head piece |
| ShoulderL | Left Arm | y +0.30..+1.36, with the inner-top cut |
| ShoulderR | Right Arm | y +0.50..+1.36, z ≥ -0.60, with the inner-top cut |
| UpperArmR | Right Arm | y +0.50..+0.82, z ≥ -0.60 |
| ForearmL | Left Arm | y -1.95..+0.35; the left hand is free, so its end is included |
| Chest | Torso | front, y +0.60..+1.12, or one strap |
| Belt | Torso | ring at y -1.10..-0.84; front pouches down to -1.22; side hangers per the leg rule |

**Mannequins** (positions unchanged; architecture-town.md section 2):
- `Workspace.HubActors.Mannequin_<Id>` stands on `Workspace.Map.ClassesHall.Bays.Bay_<Id>.Pedestal` at (-96, 202.5, z).
- z = -9, -3, 3, 9, 15, 21, 27, 33 for Brawler … Tank. Each faces +X toward the door at x -60, so the rig's right is world +Z.
- Plates at (-93.9, 202.5, z); prompts at (-92, 203, z).
- Widest sets:
  - The Knight, rig x -2.005..+1.675 (3.68 across): its shield edge reaches world z 13.0, and the Scout's arm z 10.5, so the gap is 2.5.
  - The Tank, ±1.775 (3.55 across): it leaves 2.66 to the Medic.

### 2. The pieces (23)
How the columns work:
- **Offset** is the seat point (the piece's pivot) in its part's frame. It is the `MetaConfig` row.
- **Box** is W × H × D (X × Y × Z).
- **Centre** is the box centre from the seat, in Roblox axes.
- Rotation is baked into the mesh, so every row is a translation.
- Rows are listed in **priority order**: `MaxPerRig` and `InMatchMaxPerRig` keep the first N.
- **Hair** marks `HidesHair`.
- Tris are targets (caps: 600 a piece, 1,500 a class).

| Key | Slot (part) | Offset | Box | Centre from seat | Tris | Hair | What it is (hex) |
|---|---|---|---|---|---|---|---|
| Gear_Brawler_Sash | Belt (Torso) | (0, -0.97, 0) | 1.62 × 0.54 × 1.00 | (0, -0.10, -0.12) | 420 | – | Red cloth sash round the front and sides. Knot at the front-left (x -0.58..-0.26), two short tails to y -1.34 kept 0.05 in front of the thigh. #C9462C / #8E2E1C / #E06A4E |
| Gear_Brawler_WrapL | ForearmL (Left Arm) | (0, -0.82, 0) | 0.87 × 0.72 × 0.87 | (0, 0, 0) | 360 | – | Criss-cross cloth wraps from mid-forearm over the fist (y -1.18..-0.46). #EFE6D2 / #CDBF9F, red tape #C9462C |
| Gear_Brawler_Headband | Head (Head) | (0, 0.37, 0) | 1.62 × 0.56 × 1.74 | (0, -0.09, 0.06) | 360 | no | Red cloth headband round the forehead (y +0.22..+0.52, 0.06 off), flat knot at the back of the head with two short tails down to y 0.0, above the cape. #C9462C / #8E2E1C, stitches #EFE6D2 |
| Gear_Builder_ToolBelt | Belt (Torso) | (0, -0.97, 0) | 1.79 × 1.02 × 1.00 | (0.085, -0.38, -0.12) | 600 | – | Tan leather belt, iron buckle, two front pouches (pencil, nail heads), claw hammer head-down at the right hip (x 0.80..0.98, y -1.18..-1.86, z -0.06..+0.36). #B08852 / #7A5A30 / #CDA470, iron #8A8F98, handle #A0703C, pencil #F2C94C |
| Gear_Builder_GloveL | ForearmL (Left Arm) | (0, -0.80, 0) | 0.93 × 0.78 × 1.00 | (-0.035, 0, 0) | 380 | – | Thick work glove over the hand, cuff flared on the outer, front and back faces only. #C8A060 / #E2C38A / #8C6A3A |
| Gear_Builder_Cap | Head (Head) | (0, 0.75, 0) | 1.68 × 0.66 × 1.98 | (0.04, -0.22, -0.19) | 420 | yes | Soft canvas cap, short front brim at y +0.30 (0.43 out), pencil over the right ear. Mustard ochre #B8902A / #8A6A1C / #D4AE4E |
| Gear_Miner_OreSack | Belt (Torso) | (0, -0.97, 0) | 2.03 × 0.94 × 0.81 | (0.205, -0.34, -0.03) | 520 | – | Dark belt plus a rope-tied canvas sack at the right hip (x 0.80..1.22, y -1.18..-1.78, z -0.02..+0.36), iron and coal lumps at its mouth. #3A3029 / #5A4A3E, canvas #A89A78, rope #B89A62, ore #C9C2B8, coal #2A2A2E |
| Gear_Miner_Lantern | ForearmL (Left Arm) | (0, -1.125, 0) | 0.46 × 0.77 × 0.46 | (0, -0.38, 0) | 420 | – | Lantern held from the left fist on a wire bail, glass painted lit. Iron #3A3A44, glass #FFD27A. Hangs 0.15 outside the leg |
| Gear_Miner_HardHat | Head (Head) | (0, 0.75, 0) | 1.84 × 0.72 × 2.00 | (0, -0.11, -0.08) | 520 | yes | Dented boiled-leather miner's helmet with a rim, round headlamp at the front. Leather #7A5A3A / #9C7A52 / #5A3F26, housing #3A3A44, lens painted #FFE7A8 (no Neon) |
| Gear_Scout_Neckerchief | Chest (Torso) | (0, 1.125, 0) | 1.60 × 0.52 × 1.00 | (0, -0.265, -0.12) | 360 | – | Rolled neckerchief (front and sides, y +0.94..+1.12), a front flap ending at y +0.60 above the band, small knot front-left. Pine teal #2F7F7A / #1F5C58 / #4FA39C, white dots #F4F4F0 |
| Gear_Scout_CompassBracer | ForearmL (Left Arm) | (0, -0.70, 0) | 0.95 × 0.60 × 0.85 | (-0.05, 0, 0) | 340 | – | Laced leather bracer, round compass on the outer face. #8E6340 / #5A3A22, case #3A3A44, face #F2E6C8, needle #C9462C / #FFFFFF |
| Gear_Scout_Goggles | Head (Head) | (0, 0.40, 0) | 1.60 × 0.38 × 1.72 | (0, 0, -0.06) | 420 | no | Leather strap round the head (y +0.21..+0.59, 0.05 off), two round goggles pushed up on the forehead. Strap #6E4527 / #8E6340, rims #3A3A44, lenses sea-glass #8EC6D0 with a painted glint |
| Gear_Knight_Shield | ForearmL (Left Arm) | (-0.375, -0.45, 0) | 0.58 × 1.55 × 1.24 | (-0.215, 0, -0.03) | 560 | – | Heater shield 1.25 wide × 1.55 tall × 0.16, face turned 20° to the front (normal (-0.94, 0, -0.34)), on a wooden wedge brace with two straps that fills the gap to the arm (0.14 at z 0). Field navy #2E4A86 / #4A68A8 / #1E3260 with a plain linen chevron #E9E2CF (no cross); rim dark iron #3E4148 / #5A5E68; back oak #8A5530 / #6E3F22, straps #5A3A22 |
| Gear_Knight_Pauldron | ShoulderR (Right Arm) | (0, 1.125, 0) | 0.91 × 0.84 × 0.94 | (0.095, -0.205, 0) | 480 | – | Three-lame boiled-leather pauldron (y +0.50..+1.34), navy edge band, dark-iron rivets, inner-top and inner-back cuts. Leather #8A5A34 / #A87444 / #6A4226, band #2E4A86, rivets #3E4148 |
| Gear_Forager_ForageBasket | Belt (Torso) | (0, 0, 0) | 2.01 × 2.82 × 0.78 | (0.255, -0.29, -0.03) | 600 | – | 0.18-wide strap down the front from the top-left edge (y ≤ +1.12) to the right hip, front only. Small wicker basket at the right hip (x 0.80..1.26, y -1.28..-1.70, z -0.05..+0.36) with greens and a brown bolete. Strap #7A5A30, wicker #C9A060 / #9C7638, greens #6E9A3C / #8FAE4A, cap #8A5A30, stem #EFE6D2 |
| Gear_Forager_LeafMantle | ShoulderL (Left Arm) | (0, 1.125, 0) | 0.91 × 0.88 × 0.96 | (-0.095, -0.285, 0) | 420 | – | Three overlapping broad leaves over the left shoulder bound with twine, inner-top and inner-back cuts. #5E7A2E / #8FAE4A / #3E5420, one autumn leaf #C9822E, twine #B89A62 |
| Gear_Forager_Bandana | Head (Head) | (0, 0.75, 0) | 1.66 × 0.82 × 1.72 | (0.03, -0.34, 0.06) | 420 | yes | Leaf-print bandana over the head, knot and two tails at the back of the head (above the cape), a leaf tucked at the right. #5E7A2E, print #8FAE4A |
| Gear_Medic_MedBelt | Belt (Torso) | (0, -0.97, 0) | 1.62 × 0.42 × 1.03 | (0, 0.02, -0.14) | 480 | – | White canvas belt. Boxy pouch at the front-right (x 0.12..0.60, y -1.16..-0.74) with a mint-green plus; two bandage rolls at the front-left. #E9E6DC / #BDB8A8, plus #3FAE6A, rolls #F4F4F0 |
| Gear_Medic_ArmBand | UpperArmR (Right Arm) | (0, 0.66, 0) | 0.85 × 0.32 × 0.85 | (0, 0, 0) | 160 | – | White band (y +0.50..+0.82) with a green plus on the outer and front faces. #F4F4F0, #3FAE6A |
| Gear_Medic_HeadMirror | Head (Head) | (0, 0.35, 0) | 1.60 × 0.49 × 1.75 | (0, 0.135, -0.075) | 380 | no | White headband (y +0.24..+0.73) with a round doctor's reflector (0.48 across) over the left brow, tilted up 20°. #F4F4F0, disc #DADDE3, centre #2A2A2E, mount #9A9AA3 |
| Gear_Tank_PauldronR | ShoulderR (Right Arm) | (0, 1.125, 0) | 1.01 × 0.86 × 1.06 | (0.145, -0.195, 0) | 420 | – | Broad riveted dark-iron pauldron (y +0.50..+1.36), leather strap over the top, edge lip, inner-top and inner-back cuts. Iron #4A4A52 / #6E6E78 / #2E2E34, rivets #9A9AA3, strap #7A4A2A |
| Gear_Tank_PauldronL | ShoulderL (Left Arm) | (0, 1.125, 0) | 1.01 × 0.86 × 1.06 | (-0.145, -0.195, 0) | 420 | – | Its mirror |
| Gear_Tank_GauntletL | ForearmL (Left Arm) | (0, -0.75, 0) | 0.95 × 0.90 × 1.04 | (-0.045, 0, 0) | 420 | – | Iron gauntlet with knuckle plates and a flared cuff (outer, front and back only). Iron as the pauldrons |

Class totals:

| Class | Unlock | Triangles |
|---|---|---|
| Brawler | free | 1,140 |
| Builder | Gold | 1,400 |
| Miner | Gold | 1,460 |
| Scout | Gold | 1,120 |
| Knight | Gold | 1,040 |
| Forager | level | 1,440 |
| Medic | Gold | 1,020 |
| Tank | Gems | 1,260 |

That is about 9,880 in all; the median is 1,200. The Gem class is neither the most detailed nor the widest.

**How each class reads, without its head piece, from the card's front-right camera** (frame 0 of its Class_ clip, `tools/anim/author_clips.py:642-775`):

| Class | Reads as |
|---|---|
| Brawler | The red sash, and the wrapped left fist up in guard |
| Builder | Tool-belt pouches and the hammer at the right hip; the glove on the raised left hand |
| Miner | Ore sack at the right hip; the lantern in the left hand, aimed forward by the clip |
| Scout | The teal neckerchief on the chest; the bracer on the arm swinging forward |
| Knight | The navy shield across the chest (left arm forward on guard) and the leather pauldron on the camera-side shoulder |
| Forager | Strap across the chest and the basket at the right hip; the leaf mantle on the far shoulder |
| Medic | White belt with the green-plus pouch; the green-plus arm band on the camera-side arm |
| Tank | Two broad iron pauldrons (arms out wide on frame 0) and the gauntlet |

### 3. The art (experience-designer, headless Blender: `"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_gear.py`)
**Style.** The Forge style passed at Gate S:
- hand-modelled, chunky proportions;
- bevelled edges with support loops so flat faces stay flat through Roblox's vertex weld;
- cloth sides kept a BACK_GAP apart;
- painted shading on one albedo, warm and friendly;
- not voxel-stepped.

This is a named exception to the studio's voxel rule (Aiden, 2026-11-07), and it matches the town the gear is seen in. Only SmoothPlastic plus TextureID. No SurfaceAppearance, Neon, lights or particles: glows are painted.

**New generator `tools/models/make_gear.py`.** It is separate from `make_world_kit.py`, which it may import read-only for its helpers (support loops, weld simulation).
- **Authoring frame:**
  - Each piece in its attach part's frame, origin at its seat point, 1 unit = 1 stud.
  - After filing, Roblox axes: +X the character's right, +Y up, -Z the character's front.
  - Export pose and axes as `tools/models/make_voxels.py` does. Those meshes are filed by `41_file_models.luau:224-226` with a half turn so their front faces -Z.
  - The run stops if any piece's filed-frame box centre differs from section 2 by more than 0.02. This catches a mirrored export: the Knight pauldron's centre x must be +0.095.
- **Inputs, all read-only:**
  - the six rig boxes from `Config.Character.Rig`;
  - the armature and clips in `art/blender/vw_anim.blend`;
  - the held items, hats and `CapeMesh_Starter` meshes from `art/models/batch-*.fbx` by key, at the sizes in `art/models/manifest.json`;
  - hair carriers from `art/skins`;
  - the grips, scales and layer masks parsed from the mirror's `Config.luau:96-125, 1056-1070`, `Theme.luau:717-747, 797-801` and `RigPreview.luau:121-137`;
  - class unlock kinds and rarity colours parsed from `MetaConfig.luau:498-659`.

  The run stops if a parse does not find 8 classes, 6 rarities and 5 Head rows.

**Outputs:**
- `art/gear/gear_atlas.png`:
  - 1024 × 512, eight 256 × 256 class cells with 4 px gutters.
  - Row 0 (y 0-256): Brawler x 0-256, Builder 256-512, Miner 512-768, Scout 768-1024.
  - Row 1 (y 256-512): Knight, Forager, Medic, Tank at the same x.
  - At least 60 px per stud on every visible face (the run stops under 40). Every class has the same cell, so the same paint budget.
  - Sheets `world_atlas.png`, `_2`, `_3`, `_4` are never touched.
- `art/gear/gear-1.fbx`: 23 meshes, each named its key.
- `art/gear/gear.blend`: each piece an object named its key, at its seat. `make_atlas.py` reads it.
- `art/gear/gear-manifest.json`: per piece { key, class, slot, part, offset, size, centre, tris, cell, hidesHair, digest }, Roblox axes, filed frame. Its offsets are the ones in section 2.
  - If the look needs a seat moved, the designer reports it under OFFSET CHANGES, and the scripter changes the `MetaConfig` row in the same round. C125 compares the two.
- `world/42_file_gear.luau`:
  - Written only once `art/gear/uploaded-gear.json` holds this exact sheet's id (same sha1).
  - `VW_GEAR_FILING_PREVIEW=<file>` writes it with id 0, which refuses to run.
- `art/gear/gear-checks.json`: every number below, per piece and per class.
- **Gate G stills** (`VW_GEAR_ONLY=portraits,lineup,back,hats,contact,compare`). Every render applies the hair rule (no side hair under a hat or a HidesHair piece).

| File | What it shows |
|---|---|
| `art/gear/gear-1-portraits.png` | 2 × 4, each class exactly as its card frames it: `Theme.Voxel3D.PortraitCamera` (FOV 28, Yaw 32, Distance 14, Height 1.5, LookY -0.1), root at the origin, frame 0 of Class_<Id>, skin and class-colour band, Kit[1] at its card grip, head piece on |
| `art/gear/gear-2-lineup.png` | All 8 in rest pose side by side, front-left three-quarter at eye level, so the left-arm pieces the card hides are seen |
| `art/gear/gear-3-back.png` | The lineup from behind, each wearing the real `CapeMesh_Starter` at its hang point |
| `art/gear/gear-4-hats.png` | 8 classes × the 5 Head rows (Beanie, PumpkinHat, Crown, FlameHalo, KnightHelm) at the card camera, head piece off; plus a front-left strip of the Knight, Tank and Forager in the KnightHelm, the shoulder clearance |
| `art/gear/gear-5-contact.png` | Every piece at true scale, labelled |
| `art/gear/gear-6-compare.png` | Three labelled pairs at the card camera: (a) the free Brawler beside the Gem Tank; (b) the bare Knight beside the Knight in `Head_KnightHelm` and `Cape_Knight`; (c) the Miner and the Builder, head piece on, with `Hair_LongBrown` and `Hair_CurlyBlack` (no hair wedge) |

**Budget kind `gear`** (the run stops over it): 600 triangles a piece, 1,500 a class.

**Checks** (each stops the run unless marked "written"):
1. **Frozen:** these stay byte-identical (sha1 before and after):
   - `world_atlas.png`, `_2`, `_3`, `_4`;
   - `art/icons/atlas-v3.png`, `atlas-v4.png`, `icons-v4.json`;
   - every `art/world` and `art/models` batch and fix file.
2. Budgets and texel density.
3. **Weld simulation** (the world kit's method): flat faces at most 10% bent (shield face, buckles, pouch fronts).
4. **Re-import of gear-1.fbx:** 23 meshes, names equal keys, sizes equal the manifest ±0.01.
5. **Sweep.** Every 2nd frame, three sets of runs:

   | Set | Clips | Bodies |
   |---|---|---|
   | Full | every clip in `AnimationData.Clips` (76) | the cape mesh on, no held item |
   | Held | the clips that play with something in hand: Hold* (HoldItem, HoldSword, HoldBlock, HoldBow) composed over Idle, Walk, Run and Sprint with Config's masks; Swing_*; Mine_*; Eat_*; Bow_*; Place_*; Class_<Id> with its Kit[1] prop | each held kind in turn: block, sword, pickaxe, axe, food, bow stave |
   | Hat | rest, Idle, Walk, Run, Sprint, Class_<Id>, Kill_Flex, Win_Dance1-3, Respawn_Pop | each of the 5 Head rows in turn |

   Pass rules:
   - (a) No piece penetrates a body part other than its own by more than max(0.05, d + 0.05). d is how far its own part already penetrates that body in that frame, so gear adds no clip the bare body does not make. Hidden under-arm contacts are at most 0.06 at rest.
   - (b) No piece intersects the held item, the hat or the cape by more than 0.02:
     - at rest, in Hold*, in locomotion and in the Class_ clips;
     - in action clips (Swing_*, Mine_*, Eat_*, Bow_*, Place_*, Kill_Flex), at most 3 consecutive frames (0.1 s) per clip. Every such frame is written.
6. **Band:** at most 15% per torso face, rest pose.
7. **Card read:** in the 256 px card render, the class's gear covers at least 5% of the rig's silhouette pixels without its head piece and 8% with it.
8. **Parity:**
   - every class's triangles within ±25% of the median of the 8;
   - every class's card-read share within ±40% of the median share;
   - the class whose Unlock is Gems is never the strict maximum of triangles, card-read share or rest width;
   - the free class's card-read share is at least 0.8 × the median.
9. **Colour:**
   - each piece's main colour (largest painted area in its cell) is at ΔE2000 ≥ 12 from every rarity colour of Rank ≥ 2;
   - the Knight's pieces' main colours are at ΔE2000 ≥ 10 from `Head_KnightHelm` #D8D8D8 and `Cape_Knight` #5E5E66.
10. **Held, static:** in the Right Arm frame, no right-arm piece intersects the real mesh of any held kind, any card prop at its grip or the mannequin stick by more than 0.02.
11. **Hat envelope, static:** at rest, no non-head piece enters the union box of section 1.

**`tools/models/make_atlas.py`, new mode `VW_ATLAS_GEAR=1`:**
- Starts from `atlas-v4.png`.
- Re-renders only the 8 `Class_` cells: the existing rig on frame 0 of its clip, now with the class's pieces from `art/gear/gear.blend` parented to the rig parts at the manifest offsets. The studs-to-units factor is measured from the rig's Torso (2.25 studs tall), not assumed. The head piece is shown, because no card wears a hat. No held item, as today (`make_atlas.py:517-523`).
- Writes `art/icons/atlas-v5.png`, `icons-v5.json` and `atlas-v5-proof.png` (v4 cell beside v5 cell, at 64 px and 4×).
- The run stops if any other cell differs from v4 by a byte.

### 4. Filing and the boot copy
- **Stand-ins first (luau-scripter, now):** `world/42a_gear_standins.luau`, run in Edit, idempotent.
  - For each section 2 row it makes a Part under `ServerStorage.ClassGearKit.<ClassId>.<Key>`:
    - Size = the box, colour = the class's `Look.Torso`, SmoothPlastic;
    - Anchored, CanCollide, CanQuery and CanTouch false, Massless, CastShadow false;
    - `CFrame = CFrame.new(centre)`, `PivotOffset = CFrame:Inverse()`, so the pivot is the seat;
    - attributes `GearStandIn = true` and `GearOffset` = the row's offset.
  - It never touches a MeshPart already filed there. The code and every C125 mark run on stand-ins before the art exists.
- **Real meshes (Game Master, after Gate G and Import 3D):** `world/42_file_gear.luau`, generated, in Edit.
  - `assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)`.
  - Finds each imported MeshPart by key wherever the importer put it (41's `matchKey`).
  - Destroys that key's stand-in and files the mesh under `ServerStorage.ClassGearKit.<Class>`.
  - Applies 41's frame: `CFrame = CFrame.new(centre) * CFrame.Angles(0, math.pi, 0)`, `PivotOffset = CFrame:Inverse()`, Size from the manifest.
  - Applies the flags: Anchored, CanCollide, CanQuery and CanTouch false, Massless, CastShadow false, SmoothPlastic, Color white, **RenderFidelity Automatic** (in a pcall, as 41), CollisionFidelity Box, SurfaceAppearance removed.
  - Sets `TextureID` to the gear sheet id and the attributes `GearOffset`, `GearClass`, `GearSlot`.
  - Removes the import containers.
  - Returns filed, missing, stand-ins left and warnings. Expected: 23, 0, 0.
- **Boot copy:** `ClassGear.Init()` (server, Polish only) clones `ServerStorage.ClassGearKit` to `ReplicatedStorage.Assets.Gear` once.
  - It asserts `RunService:IsServer()` and `RunService:IsRunning()`, so an Edit chunk can never save the copy into the place.
  - With Polish off the folder never exists: C114 reads that.

### 5. `ReplicatedStorage.Shared.ClassGear` (new ModuleScript)
**Why Shared.** The same attach math dresses server rigs (players in matches, mannequins) and client viewport rigs (cards). Controllers is client-only and Services is server-only.

**Authority.**
- The module decides nothing about which class: the caller passes it.
- Server callers take the class from `LoadoutService.ClassOf(match, player)`. That is the profile's equipped class, checked owned (else Brawler), or the Training trial class `TrainingService` already validated. Gear can never disagree with the stats.
- The only client caller dresses rigs inside its own ViewportFrames, never a character.
- No remote, no attribute read from a player, no write to the profile.

```lua
--!strict
export type Report = { added: number, skipped: { [string]: string }, ms: number }
ClassGear.Init(): number                                   -- server, running, once: kit -> ReplicatedStorage.Assets.Gear; templates copied
ClassGear.Pieces(classId: string): { MetaConfig.GearPiece } -- the rows in priority order; {} for an unknown class
ClassGear.Clear(rig: Model): number                        -- destroys direct children named Prefix..*, returns how many
ClassGear.Dress(rig: Model, classId: string?, maxPieces: number?): Report  -- Clear, then weld up to maxPieces (default MaxPerRig)
ClassGear.Worn(rig: Model): { [string]: string }           -- slot -> piece key (checks)
ClassGear.Validate(cfg: any, kit: Instance?, final: boolean?): ({ string }, number)  -- problems, stand-in count
ClassGear._TestAttachOnly(rig: Model, classId: string)     -- assert(RunService:IsStudio()); attaches without Clear (C125 Redress control)
```

**`Dress`:**
1. Record `t0 = os.clock()`, then `Clear(rig)`. No class or no rows: return.
2. Set `hat = rig:FindFirstChild(Meta.Character.HatName) ~= nil`.
3. For each row in order, until `added = maxPieces or MaxPerRig`:
   1. If `hat` and `HatSkips[row.Slot]`, skip it ("hat").
   2. `attach` = the BasePart named `Slots[row.Slot]`; if there is none, skip it ("no part").
   3. `template` = `ReplicatedStorage.Assets.Gear[classId][row.Key]` (a BasePart); if there is none, skip it ("no template") and `warn("[ClassGear] no template " .. key)` once per key per session.
   4. Clone it. Name it `Prefix .. row.Slot`. Set `PieceAttribute` = the key, and `HidesHairAttribute` = true when `row.HidesHair`. Set Anchored, CanCollide, CanQuery and CanTouch false, Massless true, CastShadow false.
   5. Make a `Weld` named `WeldName` with Part0 = attach, Part1 = clone, `C0 = CFrame.new(row.Offset)` and `C1 = clone.PivotOffset` ("C1 is the pivot", as `InventoryService.luau:173-175`).
   6. Set `clone.CFrame = attach.CFrame * C0 * C1:Inverse()`, then `weld.Parent = clone` (as `InventoryService.luau:183`, `ClassService.luau:211`), then `clone.Parent = rig`.
4. Return `{ added, skipped, ms = (os.clock() - t0) * 1000 }`.

**Properties of `Dress`:**
- It never throws or yields, and it is pose-independent.
- It works on an unparented rig.
- It uses no `Accessory`, so `CharacterService.stripAvatar` cannot eat it.
- It creates no `CapeJoint` and nothing named `Cosmetic_*`, so `CosmeticService.clearWorn` and gear never touch each other.
- `Clear` takes each weld with its piece.

**Cost:** 3 clones and 3 welds, under 1 ms (`DressBudgetMs`, C125).

### 6. Call sites (every one Polish-only; with Polish off ClassGear is never required)
| Where | File, function | When | Class from |
|---|---|---|---|
| Boot copy | `ClassService.Init` | First, under `if Theme.Polish.Enabled`, in a pcall (`warn("[ClassService] gear kit not published", err)`), before `task.spawn(spawnMannequins)` | – |
| Cards | `MetaUI.renderClass3D` → `Icon3D.MountRig(portrait, "Class_" .. row.Id, row.Look, nil, prop, row.Id)` → `RigPreview.Clone(look, gearClass)` | In Clone's class-Look branch (`RigPreview.luau:96-98`), after `CharacterRig.ApplyLook`, before `prepare` and `CharacterSkin.Apply`. Stamps `GearAdded` and `GearMs` on the rig | `row.Id`, the card's own row |
| Mannequins | `ClassService.spawnMannequins` | After `BotService.StandRig` and `addProp` (`ClassService.luau:249-250`), before `rig.Parent = HubActorsFolder()`, so it replicates once | `classId` of the loop |
| In play | `ClassService.Init` registers `MatchEvents.Connect("Spawned", dressSpawned)` | Fired in `Match.SpawnPlayer` after `LoadoutService.ApplySpawn` and `CosmeticService.Dress` (`MatchService.luau:371-379`), every life, Training's `SetClass` respawn included. The bus pcalls it; the listener must not yield | `dressSpawned`: return unless `LoadoutService.Applies(match, p)` (which includes `Participant.IsPlayer`); then `ClassGear.Dress(Participant.Character(p), LoadoutService.ClassOf(match, p), Meta.ClassGear.InMatchMaxPerRig)` |

`LoadoutService.Applies` (`LoadoutService.luau:70-74`) limits this to real players in Bed Wars, Sky Wars and Training, and to harness matches only with `Data.Meta`:
- Bots, Training dummies, Duels, TNT Run, Spleef and Murder Mystery never get gear.
- BotHarness C01-C19 matches (no Meta) never get it.

**Not called (on purpose):**
- `LobbyService.SendToLobby` and `CosmeticService.Dress` / `DressBotLook` in the hub;
- hub bots, keepers, statues;
- `RigPreview.ShowCharacter` (Locker preview) and `ChestCutscene`, both copies of the bare hub character.

### 7. Low-end and flat icons: atlas v5
`IconRects`:
- add `local ATLAS_V5 = ""` (set once uploaded);
- `Atlas = if Theme.Polish.Enabled and ATLAS_V5 ~= "" then ATLAS_V5 elseif Theme.Voxel3D.Enabled then ATLAS_V4 else ATLAS_V3`;
- export `AtlasV4 = ATLAS_V4` and `AtlasV5 = ATLAS_V5` next to `AtlasV3`.

Rects and `V4Only` are unchanged, because v5 keeps every v4 cell byte for byte. UIKit's failure path is untouched: a failed v5 falls to v3, as a failed v4 does today.

The Class_ cells feed:
- the low-end card (`atlasOnly()`);
- MetaUI Index cells;
- the match HUD `ClassStrip.ClassIcon`;
- the class-unlock toast.

Texture memory is unchanged: v5 replaces v4.

### 8. Honesty and content
- **Gear is the class's look, not an item.** Nothing about it is sold, granted, rolled, saved, listed or advertised. No card, plate or panel text changes.
- **Robux reach, said plainly.** The Tank unlocks for 500 Gems, and Gems are sold for Robux (the R$ Gem packs, `MetaConfig.luau:747-784`). So the Tank's gear comes with a class a player can reach with a Robux purchase. Gear changes no price, offer or descriptor.
- **The Gem class is not the showiest.** The parity rules keep it from being the most detailed, the widest or the most visible on the card. The free Brawler's three pieces sit at the class median, and every class has the same paint cell. Gate G puts the Brawler beside the Tank.
- **No piece reads as a prize:**
  - no gold metal, gems, glow, Neon, particles, sparkle, trails, capes or hats-as-signature;
  - no main colour near a rarity hue (check 9);
  - the Knight's kit stays off the paid Knight Helm's and Knight Cape's colours, so the class never reads as part of a crate or store set.
- **Content:**
  - No new weapon: the hammer hangs as a tool and the shield is defensive.
  - No syringes, pills or bottles, so the questionnaire's drugs and alcohol rows stay No.
  - The Medic's mark is a green plus, not a red cross on white (a protected emblem).
  - The shield carries a chevron, not a cross.
  - The Forager's mushroom is a brown bolete, not a red-and-white toadstool.
  - No descriptor changes.

### 9. The hub walk-around: not dressed (recommended)
- The hub's look is the one the player picks in the Locker, and the class does nothing there.
- Gear in the hub would also parade the Gem-reachable Tank look where no class is in use.
- The cards and the hall already show every class.

If Aiden wants it anyway, it is one Polish row plus one call in `LobbyService.SendToLobby` after `CosmeticService.Dress`. It is not built.

### 10. Checks
**C125 (new, MetaHarness + CutsceneProbe).** Nine marks, each with its control run first. `ServerStorage.VoxelTest` attribute `GearMarks` counts the marks passed. Client marks reach the server only through `clientEvidence`, as the Vault's did.

| Mark | Side | Passes when | Control (must fail) |
|---|---|---|---|
| Rows | server | `ClassGear.Validate(Meta.ClassGear, ServerStorage.ClassGearKit, final)` returns no problems. That means:<ul><li>8 classes: the Knight 2 pieces, the others 3 (23 in all);</li><li>one piece per slot, at most one Head, at most MaxPerRig;</li><li>every Slot in Slots;</li><li>keys unique and none a `Meta.Cosmetics.Rows` id;</li><li>every template a BasePart, Anchored, CanCollide, CanQuery and CanTouch false, CastShadow false;</li><li>no Accessory, Tool, script, light, emitter, Weld or Attachment under any template;</li><li>`GearOffset` equal to the row's Offset ±0.001.</li></ul>With `final` (the Game Master passes it after 42): stand-ins 0, every template a MeshPart, and every TextureID equal to `SheetId`, which must be set. Without `final`, the stand-in count is reported, not failed. C40's arithmetic still gives 44. In play, `ReplicatedStorage.Assets.Gear` holds the same 23 keys | Validate on a copy of the kit without `Gear_Knight_Shield` → "no template Gear_Knight_Shield" |
| Mannequins | server | Each `Workspace.HubActors.Mannequin_<Id>`:<ul><li>has exactly its rows' `ClassGear_<Slot>` children, `ClassGear` attribute = key;</li><li>each holds one `GearWeld` as its child: Part0 = the row's part, C0 = `CFrame.new(Offset)` ±0.001, C1 = the PivotOffset;</li><li>pivot within 0.01 of `Part0.CFrame * CFrame.new(Offset)`;</li><li>ClassProp still in the right arm;</li><li>lowest leg bottom on the pedestal top ±0.05.</li></ul>23 pieces in all | Plant Part `ClassGear_Test` under Mannequin_Brawler → fails; remove |
| Hub | server | The player's hub character carries no `ClassGear_*` after spawning, after a Locker equip (`CosmeticService._TestEquip`) and after coming back from Training; no hub bot carries any | `ClassGear.Dress(character, "Brawler")` in the hub → fails; `Clear` |
| Cards | client (`C125Cards`) | ClassesPanel open:<ul><li>8 `ClassCard_<Id>` portraits mounted as rigs;</li><li>each rig's worn set equals its rows (head piece included);</li><li>each rig's `GearAdded` equals its row count and `GearMs` ≤ DressBudgetMs;</li><li>the Locker's "Seen by others" rig carries none.</li></ul>With `CutsceneProbe` "LowEnd" on: no viewport, and each portrait on `IconRects.Atlas` at its `Class_<Id>` rect. `IconRects.Atlas == IconRects.AtlasV5` once `AtlasV5 ~= ""`, else `== IconRects.AtlasV4`. Closing leaves 0 rigs | `RigPreview.Clone(row.Look)` with no class → `GearAdded` absent → fails for that card |
| Trial | server (`t125Trial`) | In Training, `TrainingService.SetClass` through `Classes.Order` (C66's drive and gaps). After each respawn the worn set equals that class's rows and nothing of the last class is left; `TrainingClass` equals the class | The harness Clears the gear after one respawn before reading → fails |
| Hat | server (`t125Hats`, plus the real Beanie path in walkthrough steps 4-7) | For each of the 5 Head rows, the harness plants a `Cosmetic_Head` exactly as `attachFiledHat` does (`CosmeticService.luau:164-175`: clone `Assets.Models.<Id>`, `PivotTo(head.CFrame * Worn.Head[id])`, weld). Then `ClassGear.Dress` for every class:<ul><li>no `ClassGear_Head`;</li><li>every other row present (shoulder pieces included under the KnightHelm);</li><li>the copy removed after.</li></ul>No profile write. Real path: with the Beanie equipped, its pivot is within 0.01 of `head.CFrame * Worn.Head.Head_Beanie`; with the hat off and a respawn, `ClassGear_Head` is back | With the hat on, plant a stand-in `ClassGear_Head` → fails; remove |
| FirstPerson | client (`C125FirstPerson`) | Training as the Knight in first person (the panel's VIEW button): every `ClassGear_*` on the local character has LocalTransparencyModifier ≥ 0.99, and the ViewModel holds no gear. In third person they read 0 | The third-person reading fails the first-person assertion |
| Redress | server (`t125Redress`) | On the live character and on a clone of Mannequin_Brawler:<ul><li>`Dress` twice gives the same set and count;</li><li>"Knight" after "Tank" leaves exactly the Knight's 2;</li><li>`Dress(nil)` and `Dress("Nobody")` leave 0;</li><li>never more than MaxPerRig;</li><li>no `GearWeld` anywhere in the rig except as a child of a `ClassGear_*` part.</li></ul> | `ClassGear._TestAttachOnly` twice → duplicates → fails |
| Match | server (`t125Match`) | In a Bed Wars match:<ul><li>the player wears exactly the first `InMatchMaxPerRig` rows of `LoadoutService.ClassOf`, and every bot wears none;</li><li>after a respawn (the harness kills the player once) the new character is dressed again;</li><li>`GetPartBoundsInBox` over the player's box with Include = the character returns no gear part.</li></ul>In a Duels match (`meta = true`) the player wears none. Reports `workspaceParts` (Workspace BaseParts) and `gearParts`; passes only if `gearParts` ≤ class players × InMatchMaxPerRig + 23 | The harness dresses bot @1 as Brawler → "bots wear none" fails; Clear |

**Updates to existing checks:**
- **C114 (Polish-off boot):** a new handler `c114Gear` (exists with Polish off). It expects:
  - 0 `ClassGear_*` in Workspace;
  - no `ReplicatedStorage.Assets.Gear`;
  - `Meta.ClassGear` nil;
  - `IconRects.Atlas ~= IconRects.AtlasV5` or `AtlasV5 == ""`;
  - each mannequin's children exactly as before (rig plus ClassProp);
  - 0 gear after a harness Bed Wars start with `meta = true`.

  It runs only if Aiden allows the Theme flip (ask 35 is unanswered).
- **roblox-playtester Test 7:** add total Workspace BaseParts with a harness Bed Wars match and one Training arena driven to its 500-block cap (C72's drive) at once. Report it against 5,000, together with the mannequin gear triangles.
- **No literal changes:**
  - C21, C25 (gear is not inventory), C30, C34 (it counts Workspace.Map, and mannequins only by name);
  - C40 (44: gear is not a cosmetic row; its Beanie band is untouched);
  - C52 (it compares with `IconRects.Atlas`);
  - C53 (no extra viewport);
  - C59 (gear is Massless);
  - C62 (the ViewModel is untouched);
  - TrainingHarness C66, C70; BotHarness C01-C19.
- **Regression set:** C21, C25, C30, C34, C40, C52, C53, C59, C62, C66, C70, C01-C19, plus a spot run of C115 (nothing in the town changes).

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SH/MetaConfig | Classes rows; Polish block for the world | Types: `export type GearPiece = { Key: string, Slot: string, Offset: Vector3, HidesHair: boolean? }` and `ClassGearConfig`. The Meta literal gains `ClassGear = nil :: ClassGearConfig?` (as `Hub.World`). The Polish block assigns `Meta.ClassGear` exactly as in Config below, one `{ Key = …, Slot = …, Offset = Vector3.new(…), HidesHair = … }` per line, in priority order | – | Polish off: nil. Slice 6 also adds Polish rows: one scripter at a time, each re-reads the Studio source first |
| SH/ClassGear (NEW) | – | Section 5 in full | Meta.ClassGear, Meta.Character.HatName, Assets.Gear, ServerStorage.ClassGearKit (Init only) | Never throws or yields. Warns once per missing key. Init refuses outside a running server |
| SH/IconRects | V3/V4 by Voxel3D; exports Atlas, AtlasV3 | `ATLAS_V5`, the Polish branch and the exported `AtlasV4` and `AtlasV5` (section 7); header comment updated | Theme | `ATLAS_V5 = ""` keeps v4 until the upload |
| SSS/Services/ClassService | Unlock, equip, mannequins | Polish only:<ul><li>`ClassGear.Init` (pcall);</li><li>Spawned listener `dressSpawned`;</li><li>`ClassGear.Dress(rig, classId)` in spawnMannequins after StandRig and addProp.</li></ul>New requires: `Shared.ClassGear` (lazily, Polish only), `LoadoutService`, `MatchEvents`, `Participant` (no cycle: none requires ClassService) | LoadoutService.Applies / ClassOf, Meta.ClassGear.InMatchMaxPerRig | The listener runs inside SpawnPlayer: no yield. Class_Unlock and Class_Equip are untouched (the routed LOW fix in Risk Areas is separate) |
| CTL/RigPreview | `Clone(look?)` | `Clone(look?, gearClass?)`. In the class-Look branch, when Polish is on and gearClass is a string: `ClassGear.Dress(copy, gearClass)`, then stamp `GearAdded` = report.added and `GearMs` = report.ms on the rig. Header doc updated | ClassGear (lazy require) | Character copies (no look, or a Cos_ row) never get gear |
| CTL/Icon3D | `MountRig(host, key, look, clip?, prop?)` | Adds `gearClass: string?` and passes it to `RigPreview.Clone`; header doc | – | The cache key stays `Class_<Id>`; release destroys the rig and its gear |
| CTL/MetaUI | renderClass3D | Passes `row.Id` as gearClass | – | Gating lives in RigPreview: one client gate |
| CTL/CharacterSkin | Hides `HairHiddenUnderHat` faces when `Cosmetic_Head` exists (`:135`); repaints when that child comes or goes (`:263-269`) | `GEAR_HEAD = if Meta.ClassGear then Meta.ClassGear.Prefix .. "Head" else nil`. `hairSkip` also applies when the model's `GEAR_HEAD` child has `GearHidesHair == true`. `onChild` also repaints for `GEAR_HEAD` | Meta.ClassGear | Polish off: GEAR_HEAD nil, so the behaviour is byte-for-byte today's |
| CTL/CutsceneProbe | C50-C62 client halves | `C125Cards` and `C125FirstPerson` (and an "off" reading for C114) | Icon3D, RigPreview, IconRects, ViewModel | Studio only, as today |
| VoxelTest/MetaHarness | C20-C62, c114Looks | C125 (server marks, `GearMarks`). Handlers `t125Begin {final?}`, `t125Hat {on}`, `t125Hats`, `t125Trial`, `t125Redress`, `t125Match`, `t125Tally`, `t125End`, `c114Gear`. "C125" joins the Polish list in CHECK_IDS | ClassGear, LoadoutService, TrainingService, CosmeticService._TestEquip, StatsService._Test | `t125End` restores the look, class and wallet as C40 does (the Beanie stays owned, as with C40); `t125Hats` writes no profile |
| world/42a_gear_standins.luau (NEW, scripter) | – | Section 4 | Section 2 table | Idempotent; never overwrites a MeshPart |
| world/42_file_gear.luau (NEW, generated) | – | Section 4 | gear-manifest.json | Refuses with id 0 |
| tools/models/make_gear.py (NEW), tools/models/make_atlas.py | – / Class cells without gear | Section 3; `VW_ATLAS_GEAR=1` | Mirror sources (read-only), art/models, art/blender | v4 and every frozen sheet unchanged |
| Unchanged | MatchService, LoadoutService, CosmeticService, InventoryService, ViewModel, BotService, Main, TrainingService, Modes/*, VoxelService, LobbyService, HubDress | – | – | Gear is CanQuery false, so placement, hits, footsteps, Interact and the cameras ignore it, as the HeldItem today |

## Data Flow
| Remote | Kind | Direction | Client payload | Server validation | Effect |
|---|---|---|---|---|---|
| none | – | – | – | none needed | No remote is added or changed. Gear follows state the server already owns and validates: the equipped class (Class_Equip: rate limit, id type, row exists, owned) and the trial class (Training_SetClass, TrainingService's checks). The server applies it at spawn. Cards are local display. No client input reaches gear |

- **Server → client (replication):**
  - welded `ClassGear_*` MeshParts on mannequins (boot) and on class players' characters (every life);
  - `ReplicatedStorage.Assets.Gear` (boot copy, Polish only).
- **Client only:** card rigs in ViewportFrames. Nothing is sent.

## Config (new rows only)
All in `ReplicatedStorage.Shared.MetaConfig`, inside `if Theme.Polish.Enabled then`, as `Meta.ClassGear`.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| KitFolder | string | "ClassGearKit" | ClassGear, 42/42a, C125 | ServerStorage home of the templates |
| AssetsFolder | string | "Gear" | ClassGear | `ReplicatedStorage.Assets.Gear`, the boot copy clients reach |
| Prefix | string | "ClassGear_" | ClassGear, CharacterSkin, C125 | Worn name `ClassGear_<Slot>` |
| PieceAttribute | string | "ClassGear" | ClassGear, C125 | The worn part's key |
| StandInAttribute / OffsetAttribute | string | "GearStandIn" / "GearOffset" | 42a, 42, C125 | Stand-in flag; drift check against the rows |
| HidesHairAttribute | string | "GearHidesHair" | ClassGear, CharacterSkin | A brimmed head piece hides side hair as a hat does |
| AddedAttribute / MsAttribute | string | "GearAdded" / "GearMs" | RigPreview, C125Cards | A card rig's Dress report |
| WeldName | string | "GearWeld" | ClassGear, C125 | Never "CapeJoint", never a cosmetic name |
| MaxPerRig | number | 3 | ClassGear, C125 | Part budget per rig (cards, mannequins) |
| InMatchMaxPerRig | number | 3 | ClassService, C125 | Per-character cap in matches. Drop to 2 if Test 7 shows the two-arena worst case within 250 of 5,000 (keeps the first two rows) |
| DressBudgetMs | number | 1 | C125 | Cost of one Dress on a card or at a spawn |
| SheetId | string | "" | Validate (final), C125 | The uploaded gear sheet. Set with `ATLAS_V5` after the upload |
| Slots | {[string]: string} | Head→"Head", ShoulderL→"Left Arm", ShoulderR→"Right Arm", UpperArmR→"Right Arm", ForearmL→"Left Arm", Chest→"Torso", Belt→"Torso" | ClassGear | Slot to rig part (no ForearmR: held items own it) |
| HatSkips | {[string]: boolean} | { Head = true } | ClassGear | A worn hat wins |
| Pieces.<ClassId> | {GearPiece} | the 23 rows of section 2, in priority order (Key, Slot, Offset, HidesHair) | ClassGear, make_gear.py, C125 | New gear is a row, not a system |

**Tool constants** (`make_gear.py`, not Luau): MAX_TRIS_PIECE 600, MAX_TRIS_CLASS 1500, MIN_PX_PER_STUD 60 (stop 40), PARITY_TRIS 0.25, PARITY_SHARE 0.40, FREE_SHARE_MIN 0.8, RARITY_DE_MIN 12, KNIGHT_PAID_DE_MIN 10, HELD_TOL 0.02, ACTION_FRAMES_MAX 3.

**Content tables:**
- `art/gear/gear-manifest.json` (23 rows).
- `art/gear/uploaded-gear.json`: GearAtlas id and sha1, then the 23 MeshIds after import.
- `art/uploaded-voxel.json` gains AtlasV5.
- `content/assets.json` gains the GearAtlas and AtlasV5 ids as verified (gate C3).

## Existing System Interactions
| System | Interaction | Edge cases |
|---|---|---|
| CosmeticService | Runs first on every spawn; gear reads only whether `Cosmetic_Head` exists | `clearWorn` removes by cosmetic names only, so it never removes gear. A Locker equip saves at any time but re-dresses only in the hub (`CosmeticService.luau:490-492`), so a hat change takes effect, with the head piece's removal, on the next life |
| CharacterService.stripAvatar | Removes Accessories for 2 s | Gear is MeshParts plus Welds: untouched |
| LoadoutService | `Applies` and `ClassOf` decide where and which | An unowned equipped class falls back to Brawler, for both stats and gear |
| Training | SetClass → Respawn → SpawnPlayer → Spawned | Dummies are bots: none |
| VoxelService placement | `GetPartBoundsInBox` with Include = characters | Gear is CanQuery false, so it is never returned (C125 Match) |
| Combat, Interact, MatchCamera, AudioCharacters | Raycasts and queries | Hits go on the Hitbox. Gear is CanQuery and CanTouch false |
| CharacterSkin | Paints body parts by name; hit tint on body parts | HidesHair pieces hide side hair (new predicate). Gear does not flash on a hit (as hats) |
| InventoryService held item, RigPreview.AddProp, mannequin ClassProp | Welded to the Right Arm | Right-arm gear sits at y ≥ +0.50, z ≥ -0.60; check 10 proves it against the real meshes |
| AnimationPlayer, ViewModel | Pose by Motor6D; first person draws its own arm | Gear follows its part, and the engine hides it up close (C125 FirstPerson) |
| BotService.StandRig | Measures the rig's box for the feet | Gear goes on after it |
| Icon3D / C53 | Rig budget, release on close | Gear adds no viewport; release destroys it with the rig |
| IconRects / UIKit / C52 | Atlas selection | v5 only with Polish and an id; fallback to v3 unchanged |
| Death | Dead body becomes scenery | Gear is already non-solid and goes with the body |
| Slice 6 (ArenaDecor) | Edits MatchService.Start and MetaConfig | No shared function. MetaConfig edits are serialized under the DevPlayLock. Slice 6 owns its own decor part cap |

## Build Order
1. **luau-scripter, now, on stand-ins.** Studio writes go under a DevPlayLock, one agent at a time with Slice 6's scripter. Order:
   1. MetaConfig rows and types.
   2. `Shared.ClassGear`.
   3. `world/42a_gear_standins.luau` in Edit; check 23 stand-ins.
   4. ClassService.
   5. RigPreview, Icon3D, MetaUI.
   6. CharacterSkin.
   7. IconRects (`ATLAS_V5 = ""`).
   8. CutsceneProbe and MetaHarness C125, `c114Gear`.

   Prove C125 with every control failing first (Rows without `final`), then the regression set. C114 runs only if Aiden allows the flip.
2. **experience-designer, in parallel with steps 1-4 (Blender only, headless; no Studio, no upload, no Meshy):**
   - `make_gear.py`: sheet, FBX, `.blend`, manifest, 42 preview (id 0), the 11 checks.
   - `make_atlas.py VW_ATLAS_GEAR=1`: `atlas-v5.png` and its proof.
   - The six Gate G stills.
   - Report OFFSET CHANGES, if any (the scripter applies them before step 3).
3. **Game Master, the stand-in build:** mirror, then `node T-Interactive/pipeline/foreman.mjs mirror-gate`, which must PASS (123 scripts).
4. **luau-reviewer** with the Foreman findings, then scripter fixes until `VERDICT: PASS`. Then **roblox-playtester**, the eight tests on the stand-in build with Test 7's new reading, until PASS. Then the Game Master **saves in Studio** by computer use (foreground checked, never Publish). Reviewed code only is ever saved; with Polish off the stand-ins are inert ServerStorage parts.
5. **Gate G (Aiden):** the stills and the v5 proof. Changes go back to step 2.
6. **Game Master, the art:**
   1. Upload `gear_atlas.png` and `atlas-v5.png` with the Studio MCP `upload_image` (served on 127.0.0.1 for the upload only, stopped after). Read both back with `AssetService:CreateEditableImageAsync`.
   2. Record the ids.
   3. Rerun `make_gear.py`: only `world/42` is rewritten, and every art file must stay byte-identical.
   4. Import 3D of `gear-1.fbx` by computer use: Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig.
   5. Run 42 in Edit (expect 23 / 0 / 0).
   6. Set `IconRects.ATLAS_V5` and `Meta.ClassGear.SheetId` (two lines).
   7. In Edit, check flags, PivotOffset, TextureID and GearOffset.
7. **Delta review:**
   - mirror and `mirror-gate` (PASS);
   - luau-reviewer on the two changed lines and 42's output, until PASS;
   - roblox-playtester Tests 6 and 7 only.
8. **Game Master in play:**
   - `H("t125Begin", { final = true })`, C125 on the real meshes, the regression set;
   - stills `art/gear/gear-look-01-cards.jpg`, `-02-hall.jpg` (Mannequin_Knight and Mannequin_Tank, proving handedness), `-03-training-knight.jpg`, `-04-bedwars.jpg`;
   - then **save in Studio**.
9. **computer-player:** the walkthrough below.
10. **Aiden:** the look in play (joins Gate H).

## Part Budget impact
| Area | Before | Added | After | Cap |
|---|---|---|---|---|
| Workspace.Map in play (measured) | 1,836 | 0 | 1,836 | – |
| Mannequins (Workspace.HubActors) | 72 | 23 | 95 | MaxPerRig 3 |
| Players, 16 × 13 | 208 | ≤ 48 | ≤ 256 | InMatchMaxPerRig 3 |
| Bots, 16 × 13 | 208 | 0 | 208 | – |
| Keepers | 24 | 0 | 24 | – |
| Statues | 24 | 0 | 24 | – |
| **Whole place, every actor at its planned maximum** | **2,372** | **71** | **2,443** | **5,000** |
| Card viewports (client-only, not Workspace) | 8 rigs | ≤ 23 MeshParts | – | – |
| Triangles: mannequin gear | – | ≈ 9,880 | town reserve 14,000 → 4,120 left (architecture-town.md:591) | 350,000 town total |
| Triangles: one class character | – | ≤ 1,500 | – | budget kind `gear` |
| Texture memory | ≈ 100 MB | +2.8 MB (1024 × 512 with mips); v5 replaces v4 (+0) | ≈ 103 MB | 160 MB |
| Scripts | 122 | +1 | 123 | – |

**Arenas (per match, as the house plan counts them; architecture-fidelity.md:699).** A Training arena at its 500-block cap measured 1,067 parts (polish-fixes1.md:73).

| Capped arenas at once | Before gear | With gear |
|---|---|---|
| 1 | 3,439 | 3,510 |
| 2 | 4,506 | 4,577 |
| 3 | 5,573 | 5,644 |

The limit is crossed at the third capped arena whether or not gear exists. `Config.Training.MaxArenas` is 4, so the four-arena worst case (6,640 before gear) is a pre-existing gap in the Training budget, routed below. Gear keeps its share at 71, and `InMatchMaxPerRig` 2 would cut that to 55. Slice 6's decor cap belongs to its own document.

## PLAY-TEST WALKTHROUGH
**Goal:** prove with real walks, a real E, real clicks and a real class switch that:
- the 8 cards, the 8 mannequins and the class player in Bed Wars and Training wear exactly their class's gear;
- a hat (each of the five) removes only the head piece;
- re-dressing never duplicates;
- the hub, bots and non-class modes stay bare;
- first person hides the gear;
- nothing in combat, placement, stats or the profile changes.

**Proof:** `ServerStorage.VoxelTest` attribute `GearMarks`, expected 9 within 5 s of step 12. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("GearMarks")`. Also expected: C125 PASS in `ChecksPassed`.

**Controls:**

| What | How |
|---|---|
| Movement | `character_navigation` |
| Prompts | E via `user_keyboard_input` (fallback: `ProximityPrompt:InputHoldBegin()` / `InputHoldEnd()` on the Client, reported as a transport) |
| Training panel | T opens it; tab `Tab_Class`; button `Page_Class.Class_<Id>.Set_<Id>` under `PlayerGui.TrainingHud.Panel` (paths from `scripts/ClientUiQuery.luau`); the VIEW button toggles first person |
| Leave Training | L |
| Classes panel close | `PlayerGui.HubPanels.ClassesPanel.TitleBar.CloseButton` |
| Match leave | the MatchHud leave control (fires `Queue_Request "LeaveMatch"`) |
| Harness | `H(cmd, args)` = `ServerStorage.VoxelTest.HarnessCall:Invoke` (Server) |
| Client marks | `PlayerScripts.Controllers.CutsceneProbe.Run:Invoke(id)` (Client), then `H("clientEvidence", { id, json })` |

**Hazards per zone:**
- `Workspace.Map.SpawnPad`: a harmless 6-stud terrace drop.
- The river: wading, harmless.
- The Training arena: the void past the rim and the VoidIsland gap. Dying there is expected and respawns in 2 s.
- The Bed Wars arena: the void. Dying is expected.
- Everywhere else: none.

**Steps** (`start_stop_play is_start: true`, then `H("t125Begin", { final = true })`, which zeroes GearMarks and runs the Rows and Mannequins marks with their controls):
1. Spawn at `Workspace.Map.SpawnPad.SpawnLocation` (0, 207.6, 76).
   - Expect `TownLayout` true, no `ClassGear_*` on the character, no `[ClassGear]` line in the output.
   - Expect `ReplicatedStorage.Assets.Gear` with 23 templates. GearMarks 2.
2. Walk to `Workspace.Map.ClassesHall.EntrancePromptAnchor` (-72, 203, 12), then along the bays to `Workspace.Map.ClassesHall.Bays.Bay_Knight.PromptAnchor` (-92, 203, 15).
   - Expect `Mannequin_Knight` with `ClassGear_ForearmL` (shield) and `ClassGear_ShoulderR`, and `Mannequin_Tank` (z 33) with both pauldrons and the gauntlet.
   - Take a still.
3. Press E at the Knight bay. Expect `HubPanels.ClassesPanel` open on the Knight's card.
   - Run `C125Cards` and bridge it: 8 rigs with their sets, `GearAdded` and `GearMs` ≤ 1 each, the low-end atlas branch on `AtlasV5`, the Locker rig bare. GearMarks 3.
   - Close with `ClassesPanel.TitleBar.CloseButton`. Expect 0 rigs left.
4. Run `H("t125Hat", { on = true })`: grants and equips `Head_Beanie` through the real equip path, as C40 does.
   - Expect `Cosmetic_Head` on the character, at its Worn row, and still no gear.
5. Walk over the north-east bridge to the Training gate (115, 201.5, -123) and press E on `TrainingGatePrompt`.
   - Expect `Mode = "Training"` and `TrainingClass` = the equipped class, wearing that class's pieces without a head piece.
6. Press T, click `Tab_Class`, click `Set_Miner`.
   - Expect a respawn and the title "CLASS / Miner, for this arena only."
   - Expect `ClassGear_Belt` (ore sack) and `ClassGear_ForearmL` (lantern), and no `ClassGear_Head`, because the Beanie is on.
   - Run `H("t125Trial")` (all 8 classes through SetClass; Trial mark, GearMarks 4).
   - Run `H("t125Hats")` (5 hats × 8 classes, no profile write).
7. Run `H("t125Hat", { on = false })`, then click `Set_Miner` again.
   - Expect `ClassGear_Head` = `Gear_Miner_HardHat` after the respawn. Hat mark, GearMarks 5.
   - Click `Set_Knight`, then the panel's VIEW button (first person).
   - Run `C125FirstPerson` and bridge it. Click VIEW again (third person). FirstPerson mark, GearMarks 6.
8. Run `H("t125Redress")`. Redress mark, GearMarks 7.
9. Press L to leave Training. Expect the hub character bare again: the Hub mark (spawn, Locker equip, return) passes. GearMarks 8.
10. Walk to the Bed Wars mode statue (`ModeStatue_BedWars`, C120's) and press E to queue.
    - When the match starts (bots fill), expect the equipped class's pieces on the player and none on any bot.
    - Run `H("t125Match")`: it reads this match, kills the player once to see the re-dress, runs a harness Duels start (`meta = true`) and expects none, and reports `workspaceParts` and `gearParts`.
    - If no match starts within 60 s, `t125Match` starts a harness Bed Wars (`H("start", { mode = "BedWars", bots = 1, meta = true, brains = "idle" })`), reported as a transport. Match mark.
11. Leave with the MatchHud leave control. Back in the hub, expect a bare character.
12. Run `H("t125Tally")` and read GearMarks = 9. Run `H("check", { id = "C125" })`, then `H("t125End")` (restores the look, class and wallet; no saved change). Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

**Abort if:**
- the output shows `[ClassGear] no template` or `[ClassService] gear kit not published`;
- a `Mannequin_<Id>` is missing;
- E in range opens nothing on two tries (a wiring break, not the player);
- Training will not start on two presses;
- the play view does not render (RenderStepped 0). Report it: the server marks still read, but `C125Cards` needs mounted viewports, so rerun step 3 once Studio draws again.

## Risk Areas
- **[MEDIUM] Whole-place worst case with Training arenas** (pre-existing, not gear).
  - Four Training arenas (`Config.luau:537`) at the 500-block cap give 2,372 + 4 × 1,067 = 6,640 parts before gear. The 5,000 limit is crossed at the third capped arena with or without gear.
  - Mitigation: the Test 7 two-arena reading and the `InMatchMaxPerRig` lever.
  - Routed to the Game Master: Training's `MaxArenas` or `MaxPlacedBlocks` needs a budget decision with Slice 6's decor cap.
- **[MEDIUM] The card camera sees the character's front-right, and six classes wear something on the far, left arm.**
  - Mitigation: a signature piece on the card side, the 5% card-read and parity checks, the shield turned 20°, and the lineup still from the front-left.
- **[MEDIUM] Clipping in motion and against hats.** The arms touch the torso, the Knight Helm reaches the arm tops, and the cape is 0.376 off the back.
  - Mitigation: the reserved zones, the inner-top cut, and the three sweep sets over every clip, every hat and the real cape.
- **[MEDIUM] Team readability.** The band is the team colour in Bed Wars.
  - Mitigation: at most 15% per face; one strap crosses it (14%).
- **[MEDIUM] Weekly limit, two slices at once.**
  - Mitigation: stand-ins let the code, review and structure test finish before the art; Gate G gates only the art; MatchService is not shared with Slice 6.
- **[LOW] Class_Equip has no mid-match guard. It is live in v53.**
  - An exploiter firing the remote can switch among owned classes between lives. There is no currency effect and no unowned access.
  - Gear follows the same `ClassOf`, so it neither widens nor hides this.
  - Fix: luau-scripter — LOW — in `ClassService.equip` (`ClassService.luau:110-134`), return when `player:GetAttribute("Mode") ~= nil`, as `CosmeticService.inHub` (`:448-450`). The only caller is `MetaUI.luau:1237`, and hub panels are disabled whenever Mode is set (`MetaUI.luau:1406`), so no real request is refused. C66's hub-side refusal still holds. Not part of this slice; the Game Master schedules it.
- **[LOW] The bow stave's box already crosses the bare forearm** (pre-existing). Gear avoids the right forearm entirely.
- **[LOW] A voxel body wearing hand-modelled gear.** This is Aiden's 2026-11-07 decision, as in the town. Gate G shows it whole.
- **[LOW] Gear does not flash on a hit** (CharacterSkin tints body parts only, as with hats).
- **[LOW] No gear in first person.** The engine hides the body; the ViewModel draws only the arm and the held item.
- **[LOW] First panel open may show gear untextured for a few frames.**
  - If the Game Master's look sees it, add one `ContentProvider:PreloadAsync` on `Assets.Gear` at the first panel open.
- **[LOW] `RenderFidelity Automatic` drops detail only past about 250 studs.** If a card in a viewport ever reads coarse, refile with Precise (a one-line change in 42).
- **[LOW] Mannequins still hold the coloured stick**, not Kit[1] as the cards do. LATER: one function shared with `RigPreview.AddProp`.
- **[LOW] Phones:**
  - Cost: +3 small MeshParts per class player, +2.8 MB of texture, about 9.9k triangles in the hall.
  - Not measured on a real phone (V9, ask 13).
- **[LOW] Atlas v5 fails to load:** labels fall to v3, as with v4 today.
- **Rollback:**
  - Polish off restores today's cards, mannequins, characters, hair and atlas: `Meta.ClassGear` is nil and nothing is required or copied.
  - `git revert` the code.
  - Delete `ServerStorage.ClassGearKit`. The run-time `ReplicatedStorage.Assets.Gear` is never saved.
  - Set `IconRects.ATLAS_V5 = ""` to return to v4.
  - Workspace.Map and MapTown are never edited.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Gate G, before anything is uploaded or imported: look at art/gear/gear-1-portraits.png (each class as its card shows it), gear-2-lineup.png (all 8 side by side), gear-3-back.png (from behind with a cape), gear-4-hats.png (every class under each of the five hats; each must still read, and the Knight, Tank and Forager shoulders must clear the Knight Helm), gear-6-compare.png (the free Brawler beside the Tank; the bare Knight beside the Knight in the paid Knight Helm and Cape; two hairs under the Miner and Builder hats) and art/icons/atlas-v5-proof.png (old and new flat class icons). Say yes, or what to change per class. Three points to decide: (1) the Knight gets a shield and a leather pauldron but no helm, painted away from the paid Knight Helm and Cape; (2) gear shows on the Classes cards, the hall mannequins and in Bed Wars, Sky Wars and Training, but not in the hub walk-around; (3) the Tank is the one class reachable with Robux (500 Gems); its gear is kept at the class median, not the showiest, and nothing is sold or priced; say if you want it plainer. A yes also lets the Game Master upload gear_atlas.png and atlas-v5.png to your account, import gear-1.fbx through Import 3D and save the place (computer use, foreground checked first, never Publish). Live (v53) is unchanged; nothing is published", "since": "2026-11-07" }
- { "gate": "studio_ui", "ask": "Class gear in play (joins Gate H, ask 32, if it is still open): in Studio (Polish is on there), open the Classes panel, walk the hall's eight mannequins, then enter Training and switch classes on the T panel; say yes or what to change. Also: C114 (a Polish-off boot proving no gear, no Assets.Gear copy and the old icon atlas) still needs the one-line temporary flip of POLISH_ENABLED in ReplicatedStorage.Shared.Theme that the permission system refused; allow it, flip it yourself, or leave it unrun", "since": "2026-11-07" }

ARCHITECTURE COMPLETE
