# VOXELWARS CLASS GEAR — Architecture Document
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
