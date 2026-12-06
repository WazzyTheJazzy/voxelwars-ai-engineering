# VOXELWARS WARDROBE R2-S10-FEEL — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), feature R2-S10-FEEL | Studio: not provided (read-only run, no MCP; src-mirror = Studio at 5c1e862c) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md (2a), architecture-kit.md (8a), reports/v1/roblox-architect-wardrobe-s10.md with reports/v1/game-master-s10-amendments.md (G1-G5), on disk | Task: specify R2-S10-FEEL (the wear sounds WearCloth, WearMetal, WearRare and CapeFlap, and WearSparkle; the try-on motions; the chest-reveal head stand, hanger and mannequin) so luau-scripter, the art session and the audio pipeline can build it. Release 2 waits for it and ships as one publish (Aiden, 2026-11-15)
Task type: C-HYBRID | Genre: VoxelWars, the existing game (Bed Wars and other modes, voxel style)
Feature: R2-S10-FEEL, the wardrobe's feel (w0-spec.md:48-55 and 159-176, exactly as approved)
HOOK: Trying something on now feels like it: a hat drops onto your head with a rustle or a clink, a cape unrolls row by row, an outfit settles from the shoulders down, Epic and up chime and sparkle in their own colour, a kit cape flaps when you break into a sprint, and a hat, cape or outfit you win turns once on its own head stand, hanger or class mannequin in the chest reveal.
ORIGINALITY CHECK: PASS
Originality source: carried from Slice 10 (roblox-architect-wardrobe-s10.md; W0 round-2 board, Aiden 2026-11-11 "I like the list"). This feature changes no loop, metadata or place structure.
CONTENT LABEL TARGET: 16+ declared
KITS USED: none
PART BUDGET: 2012 Workspace BaseParts, unchanged (hard limit 5000; actual before this cycle 2012, state.json 2026-11-14 16:35 UTC)

Paths are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`. Line numbers are from the mirror at 5c1e862c. Find code by string, never by line (KNOWN GOTCHAS).

## Overview
R2-S10-FEEL is the part of the approved W0 spec that Slice 10 left out (s10 spec line 50; Ask W answered 2026-11-15: "wait for R2-S10-FEEL"). It has three parts:
1. **Sounds and sparkle.** WearCloth, WearMetal and WearRare play on a dressing-room try-on and on Wear. CapeFlap plays when a character with a kit cape starts to sprint. WearSparkle gives an Epic-and-up try-on its rarity-coloured sparks.
2. **Try-on motions** on the dressing-room clone: a hat `pop`s on, cape rows `settle` one after another, and an outfit `settle`s from the shoulders down.
3. **Chest-reveal stands.** The won hat, cape or outfit settles onto a head stand, a hanger or a mannequin of its class, then turns once.

Not in this feature:
- W0's Wear-row "rarity colour flashes on the card edge". The locked 2a board's gold edge stays, and the item is not in R2-S10-FEEL's list.
- 2a's "glance up" and Juniper's nod. These are 2a deviations, recorded in architecture-wardrobe.md:1056-1058.
- The Mythic and Legendary effects (Slice 11).
- Armor hiding outfit pieces (R2-8C-HIDE).
- W0's "ease-cam push in" for the reveal (decision 7).

**Finding, MEDIUM: the dressing room is silent today.** The room's eight 2a sound keys have no rows. These are WardrobeOpen, WardrobeClose, TryOn, Wear, TakeOff, TurnTick, Swish and RoomTone. Theme.luau:1033-1045 names them, and a grep of Config.luau and MetaConfig.luau finds none. architecture-wardrobe.md:556 says the room "ships silent until the Game Master's sound step adds verified rows". FEEL's audio pass uses the same pipeline, so this spec carries those eight rows in. They can be taken out separately (decision 12), and the Game Master may drop them.

## Feature Scope
- **Flavour:** C-HYBRID.
  - Code: shared, client and harness.
  - Config rows.
  - Two new saved asset groups in ReplicatedStorage.Assets, written by chunks.
  - No Workspace or zone change.
- **Agents:**
  - Audio pipeline: experience-designer in audio mode picks the sounds; the Game Master verifies the ids.
  - experience-designer art session: the stands chunk, the WearSparkle template and the review stills.
  - luau-scripter: every Luau change and the harness.
  - luau-reviewer: the code and both chunks.
  - roblox-playtester, computer-player.
  - Not needed: world-builder (no zone) and ui-designer (no new GUI).
- **Actuals designed against:**
  - Workspace: 2012 BaseParts.
  - Scripts: 146.
  - Wearables: 38 real templates with 204 parts, 0 stand-ins.
  - StatsService: 40407/1721791440, schema v3, hash ac396a5502ad4479.
  - Room texture peak: R2-S10-ROOMTEX, flat cards, 150 MB peak cap.
  - Test 7 at E1: match 141.5 MB, cutscene 134.8 MB.
  - Check numbers in use: C20-C62, C104-C113, C114, C125, C127, C130, C133, C150-C152 and C160-C162. **C153 is free and is used here.** C154-C159 stay free for Slices 11 and 12.

## Decisions
1. **Try-on motions are procedural; no new clip.**
   - W0's motion column names motion tokens on the item (`pop`, `settle`), not character clips.
   - AnimationPlayer drives them through Motor6D.Transform, the way it already drives CapeRow and HatSpin.
   - AnimationData is not changed, so there is no pack step and no .rbxmx insert.
   - If Aiden later wants a clone reaction clip, the path is: a row in tools/anim/author_clips.py, then pack_clips.py, check_pack.py and clips_to_luau.mjs, then art/anim/AnimationData.rbxmx. Aiden inserts that file by Insert from File, because Source stops at 200,000 characters. It would be its own ask.
2. **The material sound replaces 2a's generic TryOn for kit slots (Head, Cape, Outfit).**
   - Every other slot keeps 2a's `TryOn`.
   - WearRare layers on for Epic and up, on try-on only (w0-spec.md:165).
   - Wear and Wear all play 2a's `{ Equip, Wear }` plus the material sound, because W0 says "try on or wear".
3. **What counts as metal** follows W0's words "helm, crown, halo, brigandine" (w0-spec.md:164):
   - Head_KnightHelm, Head_Crown, Head_FlameHalo, Head_PrismHalo, Head_AntlerCrown, Head_EmberLanternCrown and Outfit_Tank_BulwarkBrigandine;
   - everything else is cloth.
   - A later hat is one row.
4. **WearSparkle replaces 2a's neutral try-on burst for Epic and up. It is not added on top.**
   - Counts: Epic 10, Legendary 12, Mythic 14. All sit inside W0's 8-14.
   - Below Epic, 2a's burst stays as built: 12, or 6 on low-end.
   - The room particle budget stays at 24 (Theme.luau:1452). It becomes a sum over the bursts that are still live.
5. **Sound source.**
   - W0 says "Roblox-authored library audio only". It is read as the polish round did: the Creator Store's licensed sound library, picked from the ProSoundEffects and APMOfficial uploads (experience-designer-polish-audio.md:22-23). No Roblox-owned upload was found there.
   - Nothing is uploaded. The ids are referenced, and the Game Master verifies them.
   - A key with no fitting sound gets no row and plays nothing (the Sfx contract). It is reported at Ask F3. A custom upload would be a new ask; it is never assumed.
6. **When CapeFlap plays.**
   - On every character wearing a kit cape (a `Cosmetic_Cape` Model with a string KitKey): players, bots, in the hub and in matches.
   - At the moment the character becomes grounded, Stance "Sprint" and at least 8 studs/s.
   - Your own plays 2D; others play 3D within 30 studs.
   - A 1 s Gap per character keeps it a one-shot.
7. **"Keep the scene" wins over W0's reveal push-in.**
   - Board choices 8 and 9, Aiden 2026-11-10: the chest, Vault, camera and beats stay; only the rising item changes.
   - So no cue time and no camera move changes. Cam_End's framing keeps the top 21% for text and the bottom 25% for buttons (world/40_vault.luau:39).
   - The stand is a prop inside the existing settle, from RarityPop to End.
   - The push-in is not built. Ask F3 says so.
8. **"Turns once" (w0-spec.md:52, 1.5-2.5 s).**
   - One 360° turn over 2.4 s, Sine InOut, starting at Times.End.
   - It ends front on and then holds still.
   - For stand rows only, this replaces the ±22° sway, whose job was to stop a flat icon showing its edge. Every other row sways as today.
9. **The stands are block-built Parts in the Vault's own look.**
   - The Vault is all Parts (world/40_vault.luau:9) and uses the hub's MaterialVariants (VW_Planks; VW_Quartz tinted gold #FFC83D).
   - So: no mesh, no upload and no new texture.
   - Aiden's "custom Blender models, never voxel" rule covers wearables, not props. Ask F3 confirms it.
10. **"A mannequin of its class" is the Classes hall's mannequin.**
    - `RigPreview.Clone(Classes.Rows[ClassId].Look, ClassId)`: the class skin and band colour, with its ClassGear over the outfit (RigPreview.luau:105-128).
    - It stands at the rest pose, so the rising outfit (posed at rest by the S10 template frames) fits it exactly.
    - No Release 2 chest can roll an outfit: they are Kit-only, `Crates = NONE`. So players do not see this path in Release 2. It is built and checked through the CutsceneProbe so that a later pool needs no code.
11. **No outfit motion while "In a match as" is on.** A lifting outfit would poke through the class gear welded on top, so the outfit appears at rest.
12. **The room's eight 2a keys are carried in** (see the finding above). Each is a gated Config row like FEEL's own rows, and each can be taken out on its own.
13. **The reveal gets no new sound.** W0 says "Rarity sting (existing chest kit)".
14. **Gating: no new switch line**, because world/48 E2 counts them.
    - Code paths read `KitAssets.Enabled()`, or run inside Controllers.Wardrobe, which is required only while the room is on.
    - Config rows sit behind `theme.KitArt.Enabled` or `theme.Wardrobe.Enabled` (the Config.luau:1212 Polish precedent).
    - The two saved asset groups replicate live but nothing reads them there. This is the precedent of Assets.Wardrobe (world/47), which has shipped inert since v561.
15. **Studio-only overrides for the controls** follow S10 decision 21: `assert(Config.IsStudio)`, and nil resets.
    - New: `WardrobeRules._SetWearMaterial(map?)` and `ChestCutscene._SetStands(on?)`.
    - New break names on existing setters: Wardrobe `GenericTryOnSound`, WardrobeStage `SparkleAnyRarity`, AudioMix `FlapEverySprint`.
    - Reused: `UIKit._SetReduced` and `KitAssets._SetEnabled`.

## Feature Design

### Part 1: wear sounds, CapeFlap and WearSparkle

**What the player sees and hears**

| When | Where | Sound | Sparkle |
|---|---|---|---|
| Tap a Head, Cape or Outfit card, owned or locked (they feel the same, board principle 8) | dressing room | WearCloth (soft rustle, about 0.3 s) or WearMetal (light clink, about 0.25 s); plus WearRare (warm two-note chime, quiet, about 0.5 s) when Epic or higher | Below Epic: 2a's burst (12 at the seat; 6 on low-end). Epic+: WearSparkle, 10/12/14 small sparks in the rarity colour (Mythic: Theme.RarityGradients.Mythic), born on a box round the item, drifting out and fading in about 0.8 s; half on low-end |
| Tap any other card (Skin, Hair, Name, Title, Frame, Trail, effects) | dressing room | 2a's TryOn, unchanged | 2a's rule, unchanged |
| Wear, or each item of Wear all as its Cos_<slot> confirms | dressing room | Equip + Wear (2a), plus the item's material sound for kit slots | 2a's gold ring, unchanged |
| A kit-cape character breaks into a sprint | hub and matches | CapeFlap, one soft flap of about 0.3 s, never looped, at most once a second per character | none |
| Chest reveal | Vault | unchanged | unchanged |

**Assets**

| Key | Character (W0) | Target length | Group / space | Source |
|---|---|---|---|---|
| WearCloth | soft rustle | 0.3 s | Ui, 2D | Creator Store licensed library (ProSoundEffects or APMOfficial), 2 alternates |
| WearMetal | light clink | 0.25 s | Ui, 2D | same |
| WearRare | warm two-note chime, quiet | 0.5 s | Ui, 2D | same |
| CapeFlap | one soft flap | 0.3 s | Sfx, 3D, Self2D | same |
| WardrobeOpen, WardrobeClose, TryOn, Wear, TakeOff, TurnTick, Swish (carried) | 2a section 12's characters | 0.6 / 0.3 / 0.4 / 0.5 / 0.25 / 0.1 / 0.3 s | Ui, 2D | same |
| RoomTone (carried) | candle crackle, muffled town, very low | loop | Ambience, 2D, Loop | same |

- **Licence:** the Creator Store terms. The sounds are free to use in an experience, need no attribution and cost nothing.
- **Verification** (Game Master, Edit, the polish precedent):
  - `ContentProvider:PreloadAsync` Success, `IsLoaded` and `TimeLength` read;
  - `GetProductInfo` Creator.Name;
  - each id goes into content/assets.json "verified" (Foreman C3);
  - the picks and alternates go into ui/audio-kit-wear.json and Shared.AudioAlternates.
- **Measure:** in the F1 play session, AudioProbe's `MeasureStart` reads onset and peak (audio-measure.md).
- **Uploads:** none, so there is no upload gate. Aiden's ears are Ask F3.
- **WearSparkle:** the art session builds the ReplicatedStorage.Assets.Fx template in a new chunk, ui/34-wear-sparkle.luau.
  - An Attachment `WearSparkle` with Kind "Burst" and one ParticleEmitter `Spark`.
  - Texture `rbxasset://textures/particles/sparkles_main.dds`, the engine texture ui/07-fx.luau already uses, so no upload.
  - Shape Box, ShapeStyle Surface, ShapeInOut Outward.
  - Lifetime 0.5-0.8, Speed 1-2.5, Size 0→0.22→0, LightEmission 1, Drag 3.
  - Colour white (the room tints it), Rate 0, Enabled false, EmitCount 12.
  - The chunk replaces only its own child. It never rebuilds 07's folder.

**Code** (detail under Script Modifications)
- **Selection:** WardrobeRules (pure, shared) gains TryOnSounds(row), WearSounds(row) and SparkleFor(row), read from Theme rows and Meta.Wardrobe.WearMaterial.
- **Wardrobe:** plays them on a card tap, on Wear and on Wear all.
- **WardrobeStage.Sparkle:** takes the rarity and builds the WearSparkle box.
- **AudioCharacters:** gains the CapeFlap trigger.

**Gating and safety**
- **Gating:**
  - The room's sounds and sparkle exist only inside Controllers.Wardrobe, which is off live.
  - CapeFlap needs `KitAssets.Enabled()` and a kit cape, and kit capes exist only with KitArt on.
  - The Config rows are added only `if theme.KitArt.Enabled`; the carried room rows only `if theme.Wardrobe.Enabled`. So live clients neither preload nor play them.
- **Performance:**
  - A try-on adds at most 2 voices and a Wear at most 3. Wear all is paced at Locker_Equip's gap plus 0.1.
  - CapeFlap: at most one per character per second, 3D only within RollMax 30, under Limits.Voices3D 20 and MaxVoices 32 (Config.luau:2086-2091).
  - Room particles: at most 24 live.
  - Holder parts: 1 per live WearSparkle burst, at most 2, destroyed after SparkleSeconds 2.
  - Textures: none new. The sparkle texture is already in use by 2a's burst.
- **Phone:**
  - Same behaviour on a phone; no new input.
  - CapeFlap's "faint" level may vanish on a phone speaker. Its volume is set at Ask F3, and the board's phone check is in the K3b proof chain.
- **Accessibility:**
  - Reduced motion (UIKit.Reduced) turns off both sparkle kinds (WardrobeStage.Sparkle already returns under it). Sounds still play.
  - The Sound toggle (AudioToggles: Ambience, Sfx, Ui) mutes every new row.
  - Nothing is told by sound alone: the chime repeats the card's rarity line and colour.
  - The sparkle is one burst, never a strobe (Theme.Fx.MaxFlashesPerSecond 3).
- **Kid safety:**
  - No remote, purchase, roll or text.
  - Locked and owned try-ons sound alike.
  - Library audio only, verified, so no unauthorised audio (KNOWN GOTCHAS).

### Part 2: try-on motions (dressing-room clone only)

**What the player sees** (W0 0.2-0.5 s; Theme.Wardrobe.WearFeel.Motion)
- **Hat:** it appears 0.15 studs above its seat and drops onto the head in 0.18 s, Back Out (`pop`). Prism Halo's turning crystals drop with it.
- **Cape:** it appears rolled up behind the collar, each row folded 36° away from the back relative to the row above (half a roll over 5 rows).
  - It unrolls from the collar down: Row1 first, each next row 0.06 s later, each taking 0.25 s, Quad Out (`settle`). The cape is done at 0.49 s.
  - The hem spring, the idle sway and the turntable swing carry on underneath.
- **Outfit:** it appears lifted 0.2 studs and settles from the shoulders down. The torso goes at 0, the sleeves at 0.075 s and the legs at 0.15 s, each over 0.3 s, Quad Out. It is done at 0.45 s.
  - With "In a match as" on, the outfit appears at rest (decision 11).
- **Not a try-on:** Back to mine, Take off, Wear all, the open and the match-look re-wear all show the piece at rest.
- **Rapid taps:** a new try-on on a slot restarts its motion; the old piece's motors go with it (Wear.Remove).

**Assets:** none. No clip, no mesh and no texture (decision 1).

**Code**
- WardrobeStage.Apply gains `motion?`, and the card tap passes true.
- WardrobeStage calls `AnimationPlayer.TryOn(clone, slot)`.
- AnimationPlayer owns every Transform:
  - Head and Outfit pieces: their WeldConstraints to the rig are swapped for Motor6D `TryOnJoint`. A Transform of identity is exactly today's weld pose.
  - Cape: the rows get a per-row fold added to their CapeRow angle.
  - HatSpin: composed with the drop.

**Gating:** only the room calls it, and the room is off live. AnimationPlayer.TryOn refuses non-preview rigs and works only with KitArt on.

**Performance:**
- At most 6 extra Motor6D Transforms on one client-only clone.
- No parts.
- The hard cap is MaxSeconds 0.5, checked by WardrobeRules.ValidateRows.

**Phone:** unchanged. Low-end runs the cape rows at LowEndRate 0.5, as today.

**Accessibility:** reduced motion means no motion at all: pieces appear at rest, which is the board's "cuts instead of eases" (2a section 7).

**Kid safety:** client-only display. A try-on still sends 0 Locker_Equip (C133 TryOn).

### Part 3: chest-reveal head stand, hanger and mannequin

**What the player sees** (Theme.Cutscene times are unchanged; ChestCutscene.luau:822-895)

| Time (s) | Today | With FEEL (Head, Cape or Outfit row whose kit template resolves) |
|---|---|---|
| 0-3.4 | wipe, drop, rattle, lid; the item rises spinning once and lands in your raised hands (Cut_HoldAloft) | unchanged |
| 3.8 RarityPop → 4.3 End | the item glides to Anchor_ItemRest over the open chest (Effects.Item.Settle 0.5 s) and sways ±22° | the same glide, its sway easing to 0 by 4.3. Its stand rises out of the chest mouth on the same Settle curve. **Hat:** a wooden head form on a post. **Cape:** a coat hanger on a post; the cape's outside faces the camera (FaceDegrees Cape 0). **Outfit:** a small mannequin of its class (class skin and band, ClassGear over the outfit) on a plate and post. At 4.3 the item sits on it exactly as worn |
| 4.3-6.7 | sway | stand and item turn once as one, about the post's axis (2.4 s, Sine InOut), ending front on |
| after 6.7 | sway until closed | still until closed; glow parts lit (rest look; Mythic loops never run on reveal clones) |
| Skip | end frame | end frame with the stand in place; the turn still plays from End |
| Reduced motion | today's Still path | the stand is at rest at 3.8 (no rise), no turn |

- Skin, Hair, Eyes and every non-wear row are unchanged. So is any row that falls back to a voxel or icon item (KitArt off).
- Before LidOpen nothing reads the slot. The stand is built at LidOpen and parented only at RarityPop, so C50 holds.

**Assets** (art session, new chunk world/40s_reveal_stands.luau)
- It builds ReplicatedStorage.Assets.RevealStands with three Models, all Parts in the Vault's MaterialVariants.
- Every part: Anchored; CanCollide, CanQuery and CanTouch false; CastShadow false; no Neon.

| Model | PrimaryPart `Anchor` (Transparency 1) = | Visible parts (names fixed) | Parts | Triangles |
|---|---|---|---|---|
| HeadStand | the rig Head box, 1.5 x 1.5 x 1.5; the hat seat is Anchor × AttachOffset | HeadForm (≤ the Anchor box), Neck, Collar, Post 0.4 x 12 x 0.4 centred under the Anchor, Trim_1..3 optional | ≤ 8 | ≤ 96 |
| CapeHanger | the rig Torso box, 1.5 x 2.25 x 0.75 (MetaConfig.luau:715) | Bar (the hanger across the box's top back, under the collar), Hook (≤ 3 blocks above the box top), Post 0.4 x 12 x 0.4 on the box's centre axis (the cape covers it from the camera), Trim_1..3 | ≤ 10 | ≤ 120 |
| MannequinBase | the plate's top centre: the mannequin's feet | Plate 1.6 x 0.2 x 1.0, Post 0.4 x 12 x 0.4 | ≤ 3 | ≤ 36 |

- Each Model's WorldPivot is its Anchor, with the Post on the Anchor's vertical axis, so the turn is about the post.
- A 12-stud post, scaled by the item's fit (about 0.5 for an outfit, about 2 for a hat), always reaches into the chest body or under the Vault floor. The camera never sees into either from Cam_Crane or Cam_End (both at y ≤ 3, looking up at a mouth near y 4).
- No upload and no texture.
- The mannequin itself has no saved model. It is RigPreview's class rig: existing code and the existing skin atlas.

**Code:** ChestCutscene builds the stand at LidOpen, places it at RarityPop, and drives it in a new `updateStand` (detail below). It also adds RevealStands to Preload, a `Stand` entry in Debug and _Snapshot, and `_SetStands`.

**Gating:** the stand is built only when `KitAssets.Enabled()` and `Wear.Template(row.Id)` resolves. Live (KitArt off) the template is nil and today's path runs byte for byte.

**Performance:**
- Hat or cape: at most 10 Parts plus the item.
- Outfit: the rig (7), its gear (at most `InMatchMaxPerRig`), the base (3) and the outfit item (6).
- Everything is under the camera only while the reveal plays and is destroyed by Stop.
- Textures: hat and cape stands add none, and Test 7 scene 3 stays about 135 MB. The outfit mannequin adds the class gear's two sheets (about 11 MB, w0-spec.md:153), about 151 MB in that probe-only scene. That is reported, not capped (R5).

**Phone:** narrow and portrait screens use fitShot's dolly and FOV as today. The stand sits between the chest and the item, which are both already framed.

**Accessibility:** reduced motion means no rise and no turn (above). No sound is added.

**Kid safety:**
- Display only. The server has already rolled and paid; the reveal sends nothing.
- No odds change and no new pool. Outfits stay out of chests.

## Script Modifications
One write per file, in the build order. Read every Studio source first. Each saved state is publish-safe.

**Theme** (src-mirror/ReplicatedStorage/Shared/Theme.luau)
- CURRENTLY:
  - Wardrobe.Sparkle, Times.PopSeconds (unused), Sounds and Budgets are at :1028, :995, :1033-1045 and :1452.
  - Cutscene.Effects.Item is at :1757-1773.
  - The table is deep-frozen.
- CHANGE:
  - New `Wardrobe.WearFeel` and `Cutscene.Effects.Stands` rows (Config table below), inside the frozen table.
  - `Wardrobe.Sounds.TryOn` and `.Wear` stay as they are.
  - The switch lines at :24-28 and :710 are not touched.
- READS: nothing new.
- EDGE CASES: overrides live in their readers' module locals (decision 15).

**Config** (src-mirror/ReplicatedStorage/Shared/Config.luau, inside `if theme.Polish.Enabled`, after `Config.Audio = {...}`)
- CURRENTLY: Config.Audio.Rows is at :1222-2041 and Character at :2111-2159.
- CHANGE:
  - After the table: `if theme.KitArt.Enabled then` add the rows WearCloth, WearMetal, WearRare and CapeFlap; `if theme.Wardrobe.Enabled then` add the eight carried room rows.
  - Ids come from A2's verified kit; no row is written with a placeholder (Foreman C1).
  - `Audio.Character` gains `FlapRow = "CapeFlap"` and `FlapMinSpeed = 8`.
- READS: theme.KitArt.Enabled and theme.Wardrobe.Enabled.
- EDGE CASES:
  - AudioMix builds its rows at load from Config.Audio.Rows (AudioMix.luau:88-103), so the gate decides live presence.
  - Config.Audio is not frozen, and no control writes it.

**MetaConfig** (src-mirror/ReplicatedStorage/Shared/MetaConfig.luau, Meta.Wardrobe near `MannequinCape` :1358)
- CHANGE: add `WearMaterial = { Head_KnightHelm = "Metal", Head_Crown = "Metal", Head_FlameHalo = "Metal", Head_PrismHalo = "Metal", Head_AntlerCrown = "Metal", Head_EmberLanternCrown = "Metal", Outfit_Tank_BulwarkBrigandine = "Metal" }` and `WearMaterialDefault = "Cloth"`, with the comment "w0-spec.md:164; a new metal item is a row".
- EDGE CASES: inert data that only the room reads. Serialise with other slices' MetaConfig edits.

**WardrobeRules** (src-mirror/ReplicatedStorage/Shared/WardrobeRules.luau; pure; already requires Config and Theme)
- CHANGE:
  ```lua
  function WardrobeRules.WearMaterial(id: string): string            -- override, else Meta.Wardrobe.WearMaterial[id], else WearMaterialDefault
  function WardrobeRules.TryOnSounds(row: any): { string }           -- kit slot: { Material[m] } .. (Rare if rank >= Rarities[RareFrom].Rank); else Sounds.TryOn
  function WardrobeRules.WearSounds(row: any): { string }            -- Sounds.Wear .. (Material[m] for a kit slot)
  function WardrobeRules.SparkleFor(row: any): { Kind: string, Count: number, LowEndCount: number, Colors: ColorSequence? }
      -- rank >= Rarities[Sparkle.From].Rank: Kind "Wear", Counts[rarity], floor(Count * LowEndShare), Meta.Rarities colour or Theme.RarityGradients.Mythic
      -- else Kind "Room", Wardrobe.Sparkle.Count / LowEndCount, nil
  function WardrobeRules._SetWearMaterial(map: { [string]: string }?)  -- Studio only (assert Config.IsStudio); nil = Meta's table
  ```
  `ValidateRows(theme?, meta?)` (:85) adds these problems:
  - a Material value not in `Sounds.Material`;
  - `RareFrom` or `Sparkle.From` not a Meta.Rarities key;
  - a Count outside `Sparkle.CountRange`;
  - Pad ≤ 1;
  - a motion longer than `Motion.MaxSeconds`:
    - Hat: Duration;
    - Cape: (RowCount − 1) × RowGapSeconds + Duration;
    - Outfit: max(Order) × GapSeconds + Duration;
  - an empty JointName.
- EDGE CASES: a nil or unknown row returns `Sounds.TryOn`, and SparkleFor returns the Room kind. It never errors.

**Wear** (src-mirror/ReplicatedStorage/Shared/Wear.luau, Validate :690-716)
- CHANGE: `slice10Problems` adds a check of Theme.Cutscene.Effects.Stands: Folder, Models.Head, Models.Cape, MannequinBase, AnchorName and Name are names; Turn.Duration > 0; MannequinGear is a boolean.
- EDGE CASES: pure; never yields and never throws.

**AnimationPlayer** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/AnimationPlayer.luau)
- CURRENTLY:
  - AttachPreview :1896.
  - scan / scanWear :1184-1252.
  - applyCapeRows writes row n as `CFrame.Angles(-math.rad(hem * Steps[n]), 0, 0)` (:1322-1352).
  - applySpin :1355.
  - applyWear :1382-1393.
  - DebugWear :2139.
- CHANGE:
  ```lua
  function AnimationPlayer.TryOn(model: Model, slot: string): boolean
  -- Preview rigs only (rig.Preview), KitArt on, a worn kit piece in that slot; else false with nothing changed.
  -- Rescans the rig at once (NextScan = 0, then scan) and writes the first pose before returning.
  -- Head / Outfit: each WeldConstraint under the worn model whose Part0 is a rig part becomes a Motor6D named
  --   Theme.Wardrobe.WearFeel.Motion.JointName (motorAt with world = Part0.CFrame), parented before the weld is destroyed.
  --   Lift(t) = LiftStuds * (1 - ease(Motion, (t - delay) / Duration)), Transform = CFrame.new(0, lift, 0) in the limb frame;
  --   hat delay 0; outfit delay = Order[KitPart] * GapSeconds (the Handle with the Torso).
  -- Cape: no swap; fold_n(t) = FoldDegrees * (1 - ease(Cape.Motion, (t - (n - 1) * RowGapSeconds) / Duration)), clamped;
  --   a rigid cape (no rows) returns false.
  function AnimationPlayer.DebugTryOn(model: Model): { active: boolean, slot: string?, elapsed: number,
      lifts: { [string]: number }, folds: { number } }?
  ```
  - New `applyTryOn(rig, now)` runs before applyWear.
  - applyCapeRows adds `wear.Fold[index]` (degrees, the same sign as the hem) inside its Angles.
  - applySpin writes `CFrame.new(0, wear.TryOnLift, 0) * CFrame.fromAxisAngle(...)`. While Mythic is resting, applyTryOn writes the lift alone to HatSpin.
  - At the end every TryOnJoint Transform and fold is written once at identity, and rig.TryOn is cleared. The motors stay: identity is the weld pose.
- READS: Theme.Wardrobe.WearFeel.Motion, Theme.KitArt.Parts and Joints, TweenService:GetValue (the eased() pattern).
- EDGE CASES:
  - Never a JOINTS name or `CapeJoint`.
  - `Wear.Worn` counts no TryOnJoint (it counts HatSpin and CapeRow* only), so the motors do not change Parity at rest.
  - A destroyed piece's entries are skipped (Parent nil).
  - The town and other rigs are never touched.
  - It runs on the low-end path too; the rows keep LowEndRate.

**WardrobeStage** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau)
- CURRENTLY:
  - `Apply(slot, id?)` :1100-1107.
  - `Sparkle(slot)` :1286-1331: one RaritySparkle under the worn Handle; budget `(live + 1) * Count`.
  - Debug :1347.
  - `_SetBreak` :1382.
- CHANGE:
  - **Apply:**
    - `Apply(slot, id?, motion?)`: after wearSlot, if motion, id ≠ "", not reduced(), not (slot == "Outfit" and s.MatchLook), then `AnimationPlayer.TryOn(clone, slot)`.
  - **Sparkle** becomes `Sparkle(slot, rarity?)`, with the kind chosen by `WardrobeRules.SparkleFor(row)`:
    - Room kind: today's code.
    - Wear kind: one anchored holder Part `WearSparkle.HolderName` at the worn model's GetBoundingBox × Pad. Transparency 1; CanCollide, CanQuery and CanTouch false; CastShadow false; in s.Temp.
    - The `WearSparkle` emitters are cloned into the holder, tinted with Colors, and given `:Emit(count)` with the low-end count when RewardFx.IsLowEnd(). The holder is destroyed after Times.SparkleSeconds.
    - Budget: the sum of live bursts' counts plus the new count ≤ Budgets.RoomParticles, else refused.
    - Break `SparkleAnyRarity` forces the Wear kind.
  - **Debug** adds `sparkles = { { kind, count, color, box } }` for live bursts, and `tryOn = AnimationPlayer.DebugTryOn(clone)`.
- EDGE CASES:
  - Reduced motion: no sparkle and no motion (the existing `reduced()` rule).
  - A burst whose holder has been destroyed stops counting.

**Wardrobe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Wardrobe.luau)
- CURRENTLY:
  - onCard :980-1009 does `Apply(slot, row.Id)`, then `Sparkle(slot)` for KIT_SLOTS, then `playSounds(SOUNDS.TryOn)`.
  - wearOne :423-435 and wearAll :452-489 play `SOUNDS.Wear`.
- CHANGE:
  - onCard calls `Apply(slot, row.Id, true)`, `Sparkle(slot, row.Rarity)` and `playSounds(WardrobeRules.TryOnSounds(row))`. Break `GenericTryOnSound` plays `SOUNDS.TryOn` instead.
  - wearOne and wearAll call `playSounds(WardrobeRules.WearSounds(COS.Rows[id]))`.
  - `_Break` accepts the new name.
- EDGE CASES:
  - The worn-card branch (worn == row.Id) still plays the try-on sound list for its row.
  - The offer-sheet grant keeps `Sounds.Wear` (MetaUI :1493).

**ChestCutscene** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/ChestCutscene.luau)
- CURRENTLY:
  - `lidOpen` sets `s.Item = buildItem(row)` (:655-672).
  - fitItem scales to Effects.Item.Size (:450-458).
  - updateItem's sway is at :1071-1096; Stop :1414; Preload :1486.
- CHANGE:
  - **Build, at LidOpen:** `s.Stand = buildStand(s, row, s.Item)`. It returns nil unless the stands are on (override, else true), `KitAssets.Enabled()`, the slot is in Theme.KitArt.WearSlots and `Wear.Template(row.Id)` exists. Otherwise:
    - `local scale = item:GetScale()` and `handle = item:FindFirstChild(Theme.KitArt.HandleName)`. `scaled(cf) = cf.Rotation + cf.Position * scale`.
    - **Head:** anchor = `handle.CFrame * scaled(attachOffset):Inverse()`, where attachOffset is the template Handle's AttachOffset, else Seats.Head. The stand is a clone of `Assets.RevealStands.HeadStand`.
    - **Cape:** anchor = `handle.CFrame * scaled(COS.CapeJointC1) * scaled(COS.CapeJointC0):Inverse()` (Wear.Attach's cape placement, inverted). The stand is a clone of `CapeHanger`.
    - **Outfit:** anchor = `handle.CFrame`. The stand is a Model `Stands.Name` holding `RigPreview.Clone(META.Classes.Rows[row.ClassId].Look, if MannequinGear then row.ClassId else nil)` and a `MannequinBase` clone. The base's Anchor goes at `torso * CFrame.new(0, -CharacterRig.RootCenterY() * scale, 0)`, and WorldPivot is the torso.
    - Then prepareParts, `ScaleTo(scale)`, and PivotTo so the Anchor (or the torso) equals anchor.
    - Keep `Rel = item:GetPivot():ToObjectSpace(stand:GetPivot())`. Do not parent yet.
  - **Place, at RarityPop** (rarityPop, run also while skipping):
    - `Rest = itemRest * Rel`, where itemRest is `CFrame.new(ItemRest) * CFrame.Angles(0, face, 0)`.
    - `Rise = if s.Still then 0 else math.max(0, top(Rest) - s.Mouth.Y)`.
    - Parent under s.Cache.Model and add the stand to s.Temp.
  - **updateItem**, for stand rows only:
    - from RarityPop, sway × (1 − settleAlpha);
    - from End, `θ = 2π · ease(Stands.Turn, (t − End) / Turn.Duration)`, 0 under Still;
    - item = R(θ) · itemRest, where R turns about the vertical through Rest.Position.
  - **New `updateStand(s, t)`** after updateItem:
    - from RarityPop to End: `CFrame.new(0, -Rise * (1 - eased(Item.Settle, a)), 0) * Rest`;
    - after End: `R(θ) * Rest`.
  - **Preload** adds Assets.RevealStands.
  - **Debug** adds `Stand = { kind, parented, yaw, anchorError, top }`, and `_Snapshot` prints it once it is parented.
  - New `ChestCutscene._SetStands(on: boolean?)`, Studio only.
- EDGE CASES:
  - A missing stand model warns once and the row plays today's path.
  - The mannequin's gear may load late; it is preloaded with the class's gear rows (R5).
  - Stop destroys the stand through s.Temp.

**AudioCharacters** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/AudioCharacters.luau)
- CURRENTLY: stepOne :210-310 tracks Stance (:289) for strides; there are early returns for air, distance and speed.
- CHANGE:
  - Tracked gains `Sprinting: boolean`.
  - In stepOne, once grounded and past the distance check: `local sprinting = stance == SPRINT and speed >= CHAR.FlapMinSpeed`; if `AudioCharacters.FlapDue(t.Sprinting, sprinting, kitCape(model), quiet)` then `playAt(t, CHAR.FlapRow, own, position)`; then `t.Sprinting = sprinting`.
  - Every early return sets `t.Sprinting = false`.
  - `kitCape(model)` runs only on a rising edge: `Cosmetic_Cape` (Theme.Wardrobe.Wear.CapeName) is a Model with a string KitKey.
  - `function AudioCharacters.FlapDue(was: boolean, now: boolean, kitCape: boolean, quiet: boolean): boolean` returns `KitAssets.Enabled() and now and not was and (kitCape or AudioMix.Broken("FlapEverySprint")) and not quiet`.
- READS: Shared.KitAssets and Shared.Theme (new requires, with no cycle).
- EDGE CASES: a voxel cape never flaps. A teleport or spawn is quiet (SpawnQuietSeconds). The row's Gap 1 per source is enforced by AudioMix.

**AudioAlternates** (src-mirror/ReplicatedStorage/Shared/AudioAlternates.luau, Studio only)
- CHANGE: a "Wardrobe" section with the 4 FEEL rows and the 8 carried rows, each `{ Short, Seconds, Alts }` from ui/audio-kit-wear.json.

**Harness**
- **FeelHarness (new):** `src-mirror/ServerStorage/VoxelTest/FeelHarness.luau`, loaded by MetaHarness the way WearHarness is. It adds C153 only with Theme.Wardrobe and Theme.KitArt on; a failure there only warns.
  - `t153Begin`: it refuses, changing nothing, unless a chest Head row is unowned (G1's rule). It returns `locked` = the first such row (today Head_FlameHalo). Then:
    - `metaGrant { snapshot = true }`;
    - `StatsService._Test.Grant` of Head_Beanie;
    - the town character wears Cape_Starfall by metaGrant's `wear` (no ownership).
  - `t153End`: `metaGrant { restore = true }` and a check that Owned and Equipped equal the snapshot.
  - `check C153`: Choice runs server-side; the other six marks are judged from clientEvidence.
  - Attribute `FeelMarks` on ServerStorage.VoxelTest.
- **WardrobeProbe:** ids C153Played, C153Sparkle and C153Motion.
  - C133Parity, C133KitOnly and C133TryOn read worn transforms only after `AnimationPlayer.DebugTryOn(clone).active == false`, bounded by WearFeel.Motion.MaxSeconds + 0.1.
- **CutsceneProbe:** id C153Stands, using the existing Hold, Seek and Release.
- **AudioProbe:** ids C153Rows and C153Flap.
- **MetaHarness:** loads FeelHarness. Script count goes from 146 to 147.

**Chunks** (art session; both assert GameId 10773531246 and PlaceId 102398406188704 and `RunService:IsStudio() and not RunService:IsRunning()`; both are idempotent)
- world/40s_reveal_stands.luau returns `stands 3, parts <n>, digest <djb2>`.
- ui/34-wear-sparkle.luau returns `WearSparkle 1 emitter`.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Locker_Equip (existing, unchanged) | RemoteEvent | C→S | `slot: string`, `cosmeticId: string \| false` | unchanged: RateLimiter.Guard, slot in SLOT_SET, `RateLimiter.IsId` or false, `COS.Rows[id].Slot == slot`, owned or free, changed (CosmeticService.luau:481-523); fails silently | one Equipped op. FEEL only adds sounds around it, on the client |
| HarnessCall t153Begin / t153End / check C153 (Studio only) | existing harness path | C→S (harness) | command name | asserts IsStudio; harness only | the C153 marks; the profile is snapshotted and restored |

- Server → client pushes: none new.
- No new remote.
- Try-ons, motions, sparkles, sounds, CapeFlap and stands are client-only displays of state the server already owns.

## Config (new rows only)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Theme.Wardrobe.WearFeel.Sounds.Material | table | `{ Cloth = "WearCloth", Metal = "WearMetal" }` | WardrobeRules | w0-spec.md:163-164 |
| ...Sounds.Rare / RareFrom | string | "WearRare" / "Epic" | WardrobeRules | :165; section 12's "WearRare ... as for every Epic item" |
| ...Sounds.KitSlots | table | `{ Head = true, Cape = true, Outfit = true }` | WardrobeRules | the slots that take a material (decision 2) |
| ...Sparkle.Template / HolderName | string | "WearSparkle" / "WearSparkleBox" | WardrobeStage | :172 (Assets.Fx) |
| ...Sparkle.From | string | "Epic" | WardrobeRules | :172 "Epic and up" |
| ...Sparkle.Counts | table | `{ Epic = 10, Legendary = 12, Mythic = 14 }` | WardrobeRules | inside 8-14 (decision 4) |
| ...Sparkle.CountRange | table | `{ 8, 14 }` | WardrobeRules.ValidateRows | :172 |
| ...Sparkle.LowEndShare | number | 0.5 | WardrobeRules | half particles on low-end (board section 15) |
| ...Sparkle.Pad | number | 1.15 | WardrobeStage | sparks born just outside the item |
| ...Motion.JointName | string | "TryOnJoint" | AnimationPlayer | never a JOINTS name or CapeJoint |
| ...Motion.MaxSeconds | number | 0.5 | WardrobeRules.ValidateRows | :50 "0.2-0.5 s" |
| ...Motion.Hat | row | `{ LiftStuds = 0.15, Motion = motion(0.18, Back, Out) }` | AnimationPlayer | :50 "drops 0.15 studs", `pop` (Theme.Motion.Pop) |
| ...Motion.Cape | row | `{ FoldDegrees = 36, RowGapSeconds = 0.06, Motion = motion(0.25, Quad, Out) }` | AnimationPlayer | :50 "unrolls row by row", "0.06 s apart"; 0.49 s total |
| ...Motion.Outfit | row | `{ LiftStuds = 0.2, GapSeconds = 0.075, Order = { Torso = 0, ["Left Arm"] = 1, ["Right Arm"] = 1, ["Left Leg"] = 2, ["Right Leg"] = 2 }, Motion = motion(0.3, Quad, Out) }` | AnimationPlayer | :50 "shoulders down, sleeves then legs"; 0.45 s |
| Theme.Cutscene.Effects.Stands.Folder | string | "RevealStands" | ChestCutscene | ReplicatedStorage.Assets.RevealStands |
| ...Stands.Models | table | `{ Head = "HeadStand", Cape = "CapeHanger" }` | ChestCutscene | :52 head stand, hanger |
| ...Stands.MannequinBase / AnchorName / Name | string | "MannequinBase" / "Anchor" / "CutsceneStand" | ChestCutscene | the stand contract |
| ...Stands.MannequinGear | boolean | true | ChestCutscene | "a mannequin of its class" (decision 10); false = look only |
| ...Stands.Turn | motion | `motion(2.4, Sine, InOut)` | ChestCutscene | :52 "turns once", 1.5-2.5 s (decision 8) |
| Config.Audio.Character.FlapRow / FlapMinSpeed | string / number | "CapeFlap" / 8 | AudioCharacters | :166 "sprint start"; half of WalkSpeed 16 |
| Config.Audio.Rows.WearCloth (gated KitArt) | row | `{ Id = <A2>, Volume = 0.4, Speed = 1, Group = "Ui", Space = "2D", Gap = 0.05, StopAfter = 0.35 }` | AudioMix | :163 |
| ...WearMetal (gated KitArt) | row | `{ Id = <A2>, Volume = 0.35, Speed = 1, Group = "Ui", Space = "2D", Gap = 0.05, StopAfter = 0.3 }` | AudioMix | :164 |
| ...WearRare (gated KitArt) | row | `{ Id = <A2>, Volume = 0.3, Speed = 1, Group = "Ui", Space = "2D", Gap = 0.1, StopAfter = 0.6 }` | AudioMix | :165 "quiet" |
| ...CapeFlap (gated KitArt) | row | `{ Id = <A2>, Volume = 0.25, Speed = 1, Group = "Sfx", Space = "3D", Self2D = true, RollMin = 4, RollMax = 30, Gap = 1, Jitter = 0.05, StopAfter = 0.35 }` | AudioMix, AudioCharacters | :166 "one soft flap, never looped" |
| ...WardrobeOpen, WardrobeClose, TryOn, Wear, TakeOff, TurnTick, Swish (gated Wardrobe; carried) | row | Ui, 2D, Volume 0.35, StopAfter 0.6 / 0.35 / 0.4 / 0.6 / 0.3 / 0.1 / 0.35; TurnTick Gap 0.25 (TicksPerSecondMax 4) | AudioMix | 2a board section 12 |
| ...RoomTone (gated Wardrobe; carried) | row | `{ Id = <A2>, Volume = 0.15, Speed = 1, Group = "Ambience", Space = "2D", Gap = 0, Loop = true }` | AudioMix | "the one ambient bed, very low" |
| Meta.Wardrobe.WearMaterial / WearMaterialDefault | table / string | 7 Metal ids / "Cloth" | WardrobeRules | decision 3 |

- Volumes are starting levels, set at Ask F3.
- `<A2>` is filled only from verified ids. A key without one has no row.

## Existing System Interactions
- **CosmeticService and the server's Wear:** unchanged. TryOnJoints exist only on the client clone, and the server never calls TryOn.
- **C133 (2a):**
  - TryOn still sees 0 Locker_Equip.
  - Parity and KitOnly read after the motion ends (the WardrobeProbe change). At rest, a TryOnJoint at identity equals the weld pose and is not counted by Wear.Worn.
  - Sounds.Wear and the ring are unchanged.
- **C152 (Slice 10):** unchanged. Town rigs never get a motion. Cape idle and hinge readings run on the town character.
- **AnimationPlayer's cape spring:** the fold is additive and returns to 0. HatSpin is composed with the lift and is identity at rest.
- **ChestCutscene and C50/C51:**
  - Nothing changes before LidOpen: the stand is built at LidOpen and parented at RarityPop.
  - If C51 reads an end-frame yaw for a kit item, its expectation moves to the stand turn. luau-scripter reads runC51 before A4 and reports.
- **Rewards' end card:** unchanged. The stand stays inside Cam_End's middle band, between the chest and the item.
- **MetaUI:** the offer-sheet grant keeps Sounds.Wear.
- **AudioMix limits and the toggles:** new rows use the existing groups.
- **AudioCharacters steps:** unchanged. The sprint stride logic is untouched; the flap reads the same Stance attribute, which StanceService writes.
- **KitArt.Validate and world/48:** not affected. Stands and the sparkle template are not kit families.
- **Foreman:**
  - C3 needs every new rbxassetid in content/assets.json verified (A2).
  - C1 needs no id 0.
  - Schema: unchanged; StatsService is not touched and S2 stays quiet.
- **Switch-off readings:** they cannot run in Studio (Theme switches = IS_STUDIO, the R2-S10-C114OFF precedent), so they join the release preflight's switch-off boot list:
  - no WearCloth, WearMetal, WearRare or CapeFlap rows with KitArt off;
  - none of the room's carried rows with the room off;
  - FlapDue false;
  - no stand built.

## Checks
Every mark runs its control first, and the control must fail.

**C153 (new): FeelHarness, attribute `FeelMarks`, 7 marks**

| Mark | Side | Passes when | Control (must fail first) |
|---|---|---|---|
| Rows | client (AudioProbe C153Rows) | For WearCloth, WearMetal, WearRare and CapeFlap, plus the 8 carried keys when filed: `AudioMix.Row(key)` exists with the Group and Space above; a temp Sound gets PreloadAsync Success, IsLoaded and TimeLength > 0; the heard length `min(TimeLength / Speed, StopAfter)` is within 0.5-1.6 × W0's length (loops exempt); MeasureStart onset ≤ 0.08 s and peak × Volume ≥ 10. C104 is re-run alongside | a fixture row with AudioProbe's BAD_ID reads not loaded |
| Choice | server, pure | TryOnSounds, WearSounds and SparkleFor give exactly the fixture table below; `WardrobeRules.ValidateRows()` and `Wear.Validate()` return 0 problems | `_SetWearMaterial({})`: Head_Crown gives `{ WearCloth, WearRare }` (reset nil); and a fixture theme with Cape.RowGapSeconds 0.2 gives ≥ 1 ValidateRows problem |
| Played | client (WardrobeProbe C153Played), room open, `_Act("Card", id)` | Sfx.PlayCount deltas: Head_Beanie WearCloth +1, TryOn 0, WearRare 0; t153Begin's locked row its material +1 and WearRare +1 iff rank ≥ Epic; Cape_Phoenix WearCloth +1, WearRare +1; Title_Rookie TryOn +1 and no wear key; `_Act("Main")` on the Beanie gives Equip +1, Wear +1, WearCloth +1, and Server `Cos_Head` = Head_Beanie within 1.5 s | `Wardrobe._Break("GenericTryOnSound", true)`: Beanie gives TryOn +1, WearCloth 0 (reset) |
| Sparkle | client (WardrobeProbe C153Sparkle), stage-level `Apply` then `Sparkle(slot, rarity)` | Head_Beanie: one Room burst of 12 (6 low-end), no WearSparkleBox. Cape_Phoenix: one Wear box of count 12, colour FFB02E, box ≥ the worn bounding box × Pad (±0.01). Head_PrismHalo: 14 with the Mythic gradient's keypoints. Three calls in one frame: live total ≤ 24 and the third refused. Under `UIKit._SetReduced(true)`: no burst | `WardrobeStage._SetBreak("SparkleAnyRarity", true)`: the Beanie gets a Wear box (reset) |
| Motion | client (WardrobeProbe C153Motion), stage-level `Apply(slot, id, true)`, then DebugTryOn | **Head_Beanie:** same frame, active and every lift 0.15 ±0.005; at elapsed ≥ 0.28, inactive, lifts 0 and `Wear.Worn(clone).Head.Handle` = head × AttachOffset within 0.001. **Cape_Starfall:** same frame folds 36 ±0.5; at every sample folds do not decrease from Row1 to Row5 and are within ±3° of the formula at the sample's elapsed; at ≥ 0.6, all 0 and inactive. **Outfit_Knight_SquiresGambeson** (match look off): same frame every piece 0.2; a sample in (0.08, 0.15) has torso lift < arm lift and legs at 0.2; at ≥ 0.55, all 0 and Worn equal to its attach-time rest. With the match look on: no outfit motion | `UIKit._SetReduced(true)`: Beanie's same-frame lift 0 and inactive (reset false) |
| Stands | client (CutsceneProbe C153Stands): Hold Gem, Legendary, Head_Crown; Seek | **3.0:** Stand built, not parented. **3.81:** parented, top ≤ mouth + 0.05. **4.3:** anchorError ≤ 0.01 (head form vs Handle × scaled(AttachOffset)⁻¹), yaw 0, the post bottom below the mouth. **5.5:** yaw 180 ±3 for stand and item together (anchorError ≤ 0.01). **7.2 and 7.7:** yaw 0 ±1 and equal (still). **Cape_Starfall (Mythic):** hanger, anchorError ≤ 0.01 (Handle × C1 × C0⁻¹ scaled), the cape's outside toward Cam_End (dot > 0). **Outfit_Knight_SquiresGambeson:** mannequin, torso = Handle ≤ 0.01, GearAdded > 0, band colour = Knight Look.Torso. **Title_Rookie:** no stand, sways as today. **`KitAssets._SetEnabled(false)` with Head_Crown:** no stand (reset nil). **Reduced:** at 3.81 the stand is at rest; at 5.5, yaw 0 | `ChestCutscene._SetStands(false)`: no stand at 4.3 (reset nil) |
| Flap | client (AudioProbe C153Flap) | **Pure FlapDue fixtures:** rising edge with a kit cape gives true; held gives false; no cape false; voxel cape false; quiet false; `KitAssets._SetEnabled(false)` false. **Live:** AudioMix.Log since t153Begin holds exactly 2 CapeFlap entries from the local character with Self true (walkthrough step 4: three sprint starts, the second inside the Gap) | `AudioMix._Break("FlapEverySprint", true)`: the no-cape fixture gives true (reset) |

Choice fixtures:
- **Try-on:**
  - Head_Beanie → { WearCloth };
  - Head_Crown → { WearMetal, WearRare };
  - Head_FlameHalo → { WearMetal, WearRare };
  - Cape_Starfall → { WearCloth, WearRare };
  - Outfit_Knight_SquiresGambeson → { WearCloth, WearRare };
  - Outfit_Tank_BulwarkBrigandine → { WearMetal, WearRare };
  - Title_Rookie → { TryOn }.
- **Wear:** Head_Beanie → { Equip, Wear, WearCloth }; Title_Rookie → { Equip, Wear }.
- **SparkleFor:**
  - Head_Beanie → Room 12/6;
  - Cape_Phoenix → Wear 12/6, FFB02E;
  - Head_StargazerHat → Wear 10/5;
  - Cape_Void → Wear 14/7, Mythic.

**Existing checks**
- C133: 13/13; Parity, KitOnly and TryOn wait for the motion's end.
- C152: 10/10.
- C50 and C51.
- C104: loads every row, the new ones included.
- C130: 8/8 in both switch states.
- C125: 9/9.
- roblox-playtester Test 6: ValidateRows 0; Wear.Validate 0; Assets.Fx.WearSparkle (Attachment, 1 ParticleEmitter, Shape Box); Assets.RevealStands with HeadStand ≤ 8 parts, CapeHanger ≤ 10 and MannequinBase ≤ 3, each with an `Anchor` PrimaryPart and the part flags above.
- Test 7:
  - scene 1 (room, every Head, Cape and Outfit chip visited) at most 150 MB peak GraphicsTexture; room particles ≤ 24; AudioMix.Debug().peak ≤ 32;
  - scene 3 (Gem reveal of Cape_Starfall, now on its hanger) at most 150 MB;
  - reported, not capped: Outfit_Knight_SquiresGambeson on its mannequin by the probe.
- "Release 2 FEEL complete" means C153 at 7/7 plus the re-runs above. It becomes a K3b precondition.

## Build Order
Rules for every step:
- Each save is publish-safe.
- The switch lines stay as they are.
- No "PASS" or "gates passed" line is written before a step ends (memory aiden-publishes-on-gates-passed).
- No play session runs while a game is in front.

**(a) Offline and in Edit (no Aiden)**
1. **A1 Game Master:** file this spec; move next_planned R2-S10-FEEL to in progress; reserve C153.
2. **A2 Audio pipeline** (experience-designer audio mode picks; the Game Master verifies in Edit; nothing is uploaded):
   - 12 keys (4 FEEL and 8 carried), each with a pick and 2 alternates, from the Creator Store licensed library, characters and lengths per the Assets table.
   - Edit verification: PreloadAsync, IsLoaded, TimeLength, Creator.Name. Controls: BAD_ID and a fake rbxasset path must both fail.
   - Writes: ui/audio-kit-wear.json, and content/assets.json "verified" with the new ids. Commit.
3. **A3 Art session** (experience-designer; Edit only):
   - write and run world/40s_reveal_stands.luau and ui/34-wear-sparkle.luau;
   - record their returns and byte sizes;
   - Edit stills of each empty stand from Cam_End's angle;
   - commit.
4. **A4 luau-scripter** (Edit; one write per file, in this order):
   1. Theme
   2. Config (with A2's ids)
   3. MetaConfig
   4. WardrobeRules
   5. Wear
   6. AnimationPlayer
   7. WardrobeStage
   8. Wardrobe
   9. ChestCutscene
   10. AudioCharacters
   11. AudioAlternates
   12. FeelHarness, MetaHarness, WardrobeProbe, CutsceneProbe and AudioProbe
   - Read runC51 first and report whether it reads an end-frame yaw.
5. **A5 Game Master:** mirror and mirror-gate (C1 and C3 clean, S2 quiet).
6. **A6 luau-reviewer:** every diff plus both chunks. Fix loop (luau-scripter or the art session) until `VERDICT: PASS`.
7. **A7 Game Master:** file Asks F1, F2 and F3 (F3 once there is something to review).

**(b) Session (Ask F1)**
1. Foreground check in its own call: no game, RenderStepped > 0, Edit, DevPlayLock nil.
2. roblox-playtester: Tests 1-8, with Test 6 and Test 7 as above.
3. luau-scripter: t153Begin, check C153 7/7, t153End; then C133 13/13, C152 10/10, C50, C51, C104, C130 8/8 and C125 9/9.
4. computer-player: the walkthrough by real input.
5. Art session with the Game Master: review stills and PrintWindow frame strips, covering:
   - each motion at 0, 0.1, 0.2 and 0.5 s;
   - the sparkle at Epic, Legendary and Mythic;
   - the three stands at 3.9, 4.3, 5.5 and 7.0 s;
   - the cape flap.

**(c) Save (Ask F2):** Aiden saves, and the Game Master confirms the log line "Saved new changes".

**(d) Review (Ask F3) and redo loop**
- A sound swap is one Config row Id taken from AudioAlternates (re-verify, C153 Rows).
- A motion or turn tune is a Theme row.
- A stand look is a re-run of world/40s.
- Then the reviewer on the diff, mirror-gate, C153 again, and a save under F2's wording.

**(e) Record:**
- state.json R2-S10-FEEL done;
- K3b precondition "C153 7/7";
- the preflight switch-off readings;
- buglist entries;
- commit and push.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace (actual 2012) | +0 | nothing saved in Workspace |
| ReplicatedStorage.Assets.RevealStands | +≤ 21 | HeadStand ≤ 8, CapeHanger ≤ 10, MannequinBase ≤ 3; ≤ 252 triangles in all |
| ReplicatedStorage.Assets.Fx.WearSparkle | +0 | an Attachment and one ParticleEmitter |
| Dressing-room stage at run time | +≤ 2 | WearSparkle holders, 2 s each; under Budgets.StageParts 300 |
| Chest reveal at run time | +≤ 10 (hat, cape) / ≤ 7 + gear + 3 (outfit) | under the camera only while playing |
| Scripts | 146 → 147 | FeelHarness |

Total Workspace: 2012 of 5000; reserve 2988.

## PLAY-TEST WALKTHROUGH
**Goal:** in Studio, the wardrobe feels as W0 approved:
- try-on sounds by material and rarity;
- the Epic-and-up sparkle;
- hat, cape and outfit try-on motions;
- a cape flap at a sprint start;
- the won item turning once on its head stand, hanger or class mannequin.

**Proof:**
- `ServerStorage.VoxelTest` attribute `FeelMarks` = 7. Read with execute_luau, datamodel "Server", within 10 s of `check C153` (step 10): `return game:GetService("ServerStorage").VoxelTest:GetAttribute("FeelMarks")`. The evidence reads `controls=7/7 failed as expected`.

**Controls:**
- W to walk; LeftControl to sprint (Config.Stance.SprintKey); E on the HubStation-tagged Locker part (`Station = "Locker"`); Q closes a panel.
- Left click on PlayerGui paths (`user_mouse_input` instance_path; list them with scripts/ClientUiQuery.luau).
- Harness (Server): `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<cmd>", {}))`.
- Probes (Client): `Controllers.WardrobeProbe.Run:Invoke(id)`, `Controllers.CutsceneProbe.Run:Invoke(id, ...)` and `Controllers.AudioProbe.Run:Invoke(id)`; then Server `call:Invoke("clientEvidence", { id = id, json = <string> })`.
- Studio overrides, each reset after use: `UIKit._SetReduced`, `KitAssets._SetEnabled`, `ChestCutscene._SetStands`, `WardrobeRules._SetWearMaterial`, `Wardrobe._Break`, `WardrobeStage._SetBreak` and `AudioMix._Break`.

**Hazards per zone:**
- Workspace.Map (the town): none. There is no combat in the hub, and dying here is not expected.
- The Vault stage and the dressing room are client-only: none.

**Steps:**
1. **Edit:**
   - get_studio_state is Edit, DevPlayLock nil, no game in front, RenderStepped > 0.
   - Expect `ReplicatedStorage.Assets.Fx.WearSparkle`, with one ParticleEmitter `Spark` of Shape Box.
   - Expect `ReplicatedStorage.Assets.RevealStands.HeadStand`, `.CapeHanger` and `.MannequinBase`, each with an `Anchor` PrimaryPart.
   - Install AgentHelpers.
2. **start_stop_play.** Expect Server and Client datamodels, the player attribute `ProfileLoaded` true within 30 s, and no `[Wardrobe]`, `[WardrobeStage]`, `[ChestCutscene]` or `[AnimationPlayer]` warning in get_console_output.
3. **Server `t153Begin`.** Expect `{ ok = true, locked = "<a chest Head id>" }` and the Client's `Players.LocalPlayer.Character.Cosmetic_Cape` with KitKey "Cape_Starfall".
4. **Real input in the town:**
   - hold W for 1.5 s;
   - press and hold LeftControl for 1.5 s, release it for 0.5 s, then hold it again for 1 s (the second start is inside the Gap);
   - release both keys and wait 2 s;
   - hold W and LeftControl together for 1.5 s.
   - Expect Client `AudioProbe.Run:Invoke("C153Flap")` to report `live = 2`. Send it as clientEvidence.
5. **Open the room:** navigate to the Locker station and press E. Within 1.5 s, expect `PlayerGui.HubPanels.LockerPanel.WardrobeList.Visible` true and `workspace.CurrentCamera.Wardrobe.WardrobeClone` present.
6. **Hat try-on and Wear:**
   - Click `...LockerPanel.WardrobeList.Groups.LookTab`, then `...WardrobeList.Sections.HeadChip`, then `...WardrobeList.CardGrid.ItemCard_Head_Beanie`.
   - Expect the clone's `Cosmetic_Head` KitKey "Head_Beanie", and Client `WardrobeStage.Debug().tryOn.active` true at the click, false within 0.4 s.
   - Click `...ActionBar.MainButton`. Expect Server `Cos_Head` = "Head_Beanie" within 1.5 s.
7. **Cape try-on:** click `...Sections.CapeChip`, then `...CardGrid.ItemCard_Cape_Phoenix`. Expect a `WearSparkleBox` under `workspace.CurrentCamera.Wardrobe` for at most 2 s, and the rows unrolling (DebugTryOn folds falling to 0 within 0.6 s).
8. **Probes:** Client `C153Played`, `C153Sparkle` and `C153Motion` (WardrobeProbe), then `C153Rows` (AudioProbe), each sent as clientEvidence with its id. Each returns `ok = true`.
9. **Close and reveal:**
   - Click `...LockerPanel.StageControls.CloseButton`. Within 0.6 s, expect CameraType Custom and no WardrobeClone.
   - Client `CutsceneProbe.Run:Invoke("C153Stands")`. It runs Hold, Seek and Release for Head_Crown, Cape_Starfall, Outfit_Knight_SquiresGambeson and Title_Rookie. Send it as clientEvidence.
   - Expect afterwards: `ChestCutscene.Debug().Playing` false and CameraType Custom.
10. **Server `check { id = "C153" }`.** Expect pass true, `FeelMarks` = 7 and `controls=7/7 failed as expected`.
11. **Server `t153End`.** Expect `{ ok = true, restored = true }`.
12. **Re-runs:** C133 (13/13), C152 (10/10), C104, C50 and C51, each by its own walkthrough's commands.
13. **Stop play.** In Edit: DevPlayLock nil, no WardrobeClone, CutsceneStand, WearSparkleBox or AgentHelpers left.

**Abort if:**
- Assets.Fx.WearSparkle or Assets.RevealStands is missing;
- any C153 control did not fail;
- t153Begin returns ok false;
- a TryOnJoint appears on any character outside `workspace.CurrentCamera`;
- a stand is visible before RarityPop;
- any purchase prompt appears;
- RenderStepped stays 0 (display asleep: run the frame-free marks only and ask Aiden to wake it).

## Risk Areas
- **R1 MEDIUM, Parity read mid-motion.**
  - A lifted hat or outfit differs from the server's pose for up to 0.5 s.
  - Mitigation: the probes wait for DebugTryOn inactive, and at rest identity is the weld pose.
- **R2 MEDIUM, sounds picked by listing and not yet heard.**
  - Mitigation: AudioProbe measure, then Ask F3. A swap is one row from AudioAlternates.
- **R3 MEDIUM, the room's 8 carried sounds widen the scope.**
  - Mitigation: they are separable rows, and the Game Master or Aiden may defer them (F3 says so).
  - If they are deferred, the room still ships silent except for FEEL's keys.
- **R4 MEDIUM, a rising stand pokes out of the chest's sides at the start.**
  - Rise starts with the form's top at the mouth.
  - The widest form (a mannequin about 1.1 wide; a hanger bar about 2 at fit) is inside the 6-wide chest.
  - The F1 stills check it. The levers are Stands rows and the world/40s geometry.
- **R5 LOW, the outfit mannequin's gear in the reveal.**
  - It costs about 11 MB of gear sheets (about 151 MB in that scene) and may load late. It is probe-only in Release 2.
  - Levers: `MannequinGear = false`, and preloading the class's gear rows.
- **R6 LOW, C51 may read the kit item's end-frame yaw.** It is read before A4, and its expectation moves to the stand turn.
- **R7 LOW, metal by name** (Antler Crown, Ember Lantern Crown, Flame Halo). Each is one MetaConfig row.
- **R8 LOW, CapeFlap may be inaudible on phone speakers.** The volume is set at F3, and the board's phone check comes before Release 2.
- **R9 LOW, a skipped reveal still turns once from End.** This is by design: the end frame's own motion.
- **R10 LOW, a one-frame flash of the piece at rest.** TryOn writes the first pose synchronously, before the next render.
- **R11 LOW, publish on sight.**
  - Every FEEL path is behind IS_STUDIO switches or the room, so a stray Alt+P is inert.
  - The asks still say not to publish mid-session.
- **R12 LOW, Team Create drop.** Re-list studio_id and re-check hashes. The chunks are idempotent.

## Mobile Checklist
- [x] every action has a touch path (no new input; the existing card taps and touch sprint)
- [x] UI Scale-based, 44 px targets (no new GUI)
- [x] parts under budget (Workspace +0; run-time additions are client-only and capped)

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "About 60 minutes with no game open on the PC and the display awake, for the R2-S10-FEEL checks and pictures: in the dressing room, the new try-on sounds, the Epic-and-up sparkle and the try-on motions (a hat dropping on, a cape unrolling, an outfit settling); in the town, the cape flap when you sprint; in the chest reveal, the head stand, coat hanger and class mannequin. Then the dressing-room, wear, cutscene and sound checks again and the structural playtest. Claude drives Studio; nothing for you to click. Everything stays Studio-only until the Release 2 switch-on.", "since": "2026-11-15" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place in Studio (File > Save to Roblox) once the R2-S10-FEEL code is reviewed and proven: Theme, Config, MetaConfig, WardrobeRules, Wear, AnimationPlayer, WardrobeStage, Wardrobe, ChestCutscene, AudioCharacters, AudioAlternates, the new FeelHarness and probes, the new head stand, hanger and mannequin base, and the WearSparkle effect. All of it is Studio-only, and saving publishes nothing. The MCP cannot save.", "since": "2026-11-15" }
- { "gate": "studio_ui", "ask": "Feel review (one page): listen to the 4 new wear sounds (cloth rustle, metal clink, the quiet chime for Epic and up, the cape flap at a sprint) and the 8 dressing-room sounds the room was built with but never had (open, close, try-on, wear bell, take off, turn tick, swish, room tone). Each one is on its Creator Store page with two alternates. Also watch the try-on motions, the sparkle and the three reveal stands, and mark each one good or Redo. Please confirm two calls of mine: the stands are built from blocks in the vault's own wood and gold (no upload), and the reveal camera stays exactly as it is (no push-in), as your 'Keep the scene' said. If you would rather the room's 8 sounds come later, say so and they come out of this step.", "since": "2026-11-15" }

No upload gate: the sounds are referenced from the Creator Store library and nothing is uploaded; the stands are Parts; the sparkle uses an engine texture. No AnimationData .rbxmx insert, because no clip changes (decision 1). No spending, pricing or questionnaire change. The Release 2 publish itself stays K3b's `live_publish` gate on the roadmap.

ARCHITECTURE COMPLETE