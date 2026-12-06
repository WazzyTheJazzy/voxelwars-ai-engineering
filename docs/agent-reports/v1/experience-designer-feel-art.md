=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2, R2-S10-FEEL, build step A3 (art session, Studio Edit)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-feel-art.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md
Mode: build

SUMMARY: The chest reveal now has its three props saved and inert: a wooden head stand with a gold collar, a brass coat
hanger and a gold mannequin plate, each on a post, in the Vault's own planks and golds (ReplicatedStorage.Assets.RevealStands,
20 parts). The dressing room has its Epic-and-up sparkle template (Assets.Fx.WearSparkle). Nothing reads either yet,
Workspace is still 2012 BaseParts, and the Vault is unchanged. The stills found one HIGH problem the code step must fix:
with today's FaceDegrees.Cape 0, a kit cape shows its lining and the hanger stands in front of it, and its post runs down
the chest's front face. Turned 180 degrees, the cape covers the hanger and only the gold hook shows (stills 08-09).

Inputs note: no `Board:`, `Place guard:` or `Handoff out:` line was given. The approved direction is the one the
architecture quotes: W0, "I like the list" (Aiden, 2026-11-11), and board choices 8 and 9, "Keep the scene" (2026-11-10).
The place guard is the spec's (GameId 10773531246, PlaceId 102398406188704, IsStudio and not IsRunning). The handoff is
the HANDOFF block below. ServerStorage.DevPlayLock was read before every write, and it was nil every time.

BUILT:
- ScreenGuis: none (A3 has no GUI)   Elements: 3 stand Models, 20 Parts   FX templates: 1   Templates edited: none (Assets.Fx gained one child; ui/07's 12 templates untouched)
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 0 (no ScreenGui built; the End-frame band check is below)   Console clean: not readable. Get_console_output was truncated by another session's VWDUMP mirror-dump lines. Both chunks returned normally, with no error.

Chunks (both: place guard plus IsStudio/not IsRunning, idempotent, build detached and parent last, read back, LF, ASCII):
- world/40s_reveal_stands.luau: 11527 bytes, djb2 2434683381 (0x911e51f5)
  - Final return, run twice with the same digest:
    `stands 3, parts 20, digest b2988354 (CapeHanger 9, HeadStand 8, MannequinBase 3; problems: none)`
  - Earlier digests c6ea1056 and 39d4e370 came from the look iterations below and are superseded.
- ui/34-wear-sparkle.luau: 4612 bytes, djb2 1992473568 (0x76c2bbe0)
  - Return, run twice: `WearSparkle 1 emitter (Shape Box/Surface/Outward, Lifetime 0.5-0.8, Speed 1.0-2.5, Drag 3, Enabled false, Rate 0, EmitCount 12, Fx templates 13)`
- Review tool, not a build chunk: reports/v1/wardrobe-art/feel-a3/preview-stands.luau, 10953 bytes, djb2 2683305912 (0x9fefffb8).
  - It builds a temporary Workspace.A3Preview: Vault clones, Chest_Gem with the lid at 112 degrees, the fixture items and the stands placed by the spec's own formula.
  - It then measures and frames the shots. MODE "clear" restores the Edit camera and removes everything it added.

What was created:
- ReplicatedStorage.Assets.RevealStands (Folder), a sibling of Assets.Vault, never inside it.
  - HeadStand (8 parts):
    - Anchor: the rig Head box, 1.5 cube, hidden.
    - HeadForm: 1.4 cube, light wood #C8A06A. Its top is the hat seat.
    - Trim_1: a gold-dark band at the form's base.
    - Neck: wood #8A6440.
    - Collar: gold shoulders, 1.3 x 0.26 x 0.86.
    - Post: 0.4 x 12 x 0.4, wood #7A5636.
    - Trim_2 and Trim_3: gold-dark bands on the post.
  - CapeHanger (9 parts):
    - Anchor: the rig Torso box 1.5 x 2.25 x 0.75, hidden.
    - Bar: brass (#B8923A) across the top back, z 0.18..0.36, behind the cape's rows at 0.47.
    - Trim_1 and Trim_2: gold end caps, out to x = +-0.9, inside the cape's 1.875 width.
    - Trim_3: a gold-dark hub joining the bar to the post.
    - Post: on the Anchor's axis.
    - Hook, Hook_Bend, Hook_Tip: a gold hook, at most 0.5625 above the box top.
  - MannequinBase (3 parts):
    - Anchor: a 0.2 cube, hidden, at the plate's top centre.
    - Plate: gold, 1.6 x 0.2 x 1.0.
    - Post.
  - On every part: Anchored; CanCollide, CanQuery and CanTouch false; CastShadow false; VW_Planks or VW_Quartz; no Neon; no attribute; no tag.
  - Each Model's PrimaryPart is Anchor. Its stored WorldPivot is also the Anchor, so the pivot stays put if code clears PrimaryPart.
  - Totals: 20 parts, 240 triangles (budget 21 parts and 252 triangles).
- ReplicatedStorage.Assets.Fx.WearSparkle: an Attachment with Kind "Burst" and a Note, holding one ParticleEmitter `Spark`.
  - Texture rbxasset://textures/particles/sparkles_main.dds. Shape Box, Surface, Outward.
  - Lifetime 0.5-0.8, Speed 1-2.5, Drag 3.
  - Size 0 -> 0.22 (at 30% of life) -> 0. Transparency 0 until 60% of life, then fading to 1.
  - LightEmission 1, LightInfluence 0. Colour white. Rate 0, Enabled false. EmitCount attribute 12.

Verification (read-only queries after the final runs):
- Workspace BaseParts: 2012 before the work, 2012 after the preview was cleared, and 2012 at the end. Workspace.A3Preview is gone.
- Exactly one RevealStands folder. Counts are 8, 9 and 3. The digest recomputed from the saved tree is b2988354.
- GetPivot equals the Anchor with PrimaryPart set and with it cleared, for all three.
- Flags all correct; 0 tags; 0 attributes.
- Assets.Vault has 281 descendants and none of them is a stand. Nothing was written to the Vault.
- Assets.Fx holds 13 children: ui/07's 12 plus WearSparkle, once. Re-running 34 kept 13.
- inspect_instance read-backs:
  - RevealStands.HeadStand: 8 Part children, PrimaryPart Anchor.
  - RevealStands.CapeHanger.Hook_Bend: VW_Quartz, #FFC83D, the flags above.
  - Fx.WearSparkle.Spark: every property above.

Inert proof (decision 14):
- script_grep finds 0 hits for "RevealStands" and 0 hits for "WearSparkle" across every script in the place.
  - Nothing reads either one in Studio or live until A4's code lands.
  - That code is gated: KitAssets.Enabled() plus Wear.Template for the stands, and Controllers.Wardrobe for the sparkle.
- The stands are not under Assets.Vault, so the Vault scene that ChestCutscene clones has exactly what it had before.
- Mirror check: HubFx and RewardFx look up Fx templates by exact name only (RewardFx :381 FindFirstChild(name)). No code iterates over Assets.Fx or Assets.
- No Kit* attribute and no family name: world/48 E1 and KitAssets' family rules are unaffected.
- What live clients do get is the replicated templates: 20 untextured Parts and one disabled emitter. That is the Assets.Wardrobe precedent.

Stills (reports/v1/wardrobe-art/feel-a3/):
- How they were made:
  - Each is a PrintWindow frame of the Studio window (screen_capture showed a white 3D viewport, the KNOWN GOTCHAS case), JPEG, 1040 x 770, 82-98 KB each, about 1.0 MB in all.
  - Each is cropped to the middle of the viewport, clear of the Edit-mode hub HUD.
  - "camend" is Cam_End's exact position and look, at FOV 70. "close" is 8 studs along the same line of sight toward the stand.
  - The lighting is the cutscene's: torches at 0.4 / 10, key at 0.8, the MouthLight. The Edit camera was restored afterwards.
- The stills:
  - a3-01-headstand-empty-camend.jpg: the empty head stand above the open Gem chest. Reads as a wooden head on a gold collar against the dark vault door.
  - a3-02-headstand-empty-close.jpg: the same, closer. Form, gold-dark band, neck, gold shoulders, banded post.
  - a3-03-headstand-crown-camend.jpg: Head_Crown on the stand at End. The crown sits on the form's top exactly as worn.
  - a3-04-headstand-crown-close.jpg: the same, closer.
  - a3-05-hanger-empty-face0-camend.jpg: the empty hanger placed as the spec places it today (FaceDegrees.Cape 0). Its post runs down the chest's front face (issue #1).
  - a3-06-hanger-starfall-face0-close.jpg: Cape_Starfall at FaceDegrees 0. The camera sees the lining, with the hub, caps and post in front of it (issue #1).
  - a3-07-hanger-empty-face180-close.jpg: the empty brass hanger in the proposed placement. Brass bar, gold caps and hook, wooden post.
  - a3-08-hanger-starfall-face180-camend.jpg: Starfall at 180 on the hanger. The star side with the shooting star faces the camera, only the gold hook shows above the collar, and the post goes into the chest mouth.
  - a3-09-hanger-starfall-face180-close.jpg: the same, closer.
  - a3-10-mannequinbase-empty-camend.jpg: the empty mannequin base, a gold plate on a thin post.
  - a3-11-mannequinbase-gambeson-close.jpg: the Outfit_Knight_SquiresGambeson pieces over the base. The class rig is not in the still: RigPreview is client code the Edit VM does not run here. The leg bottoms sit 0.11 below the plate top (issue #3).
- Judged against the Vault:
  - The first head form (the Vault crate tone #A07A4C) disappeared into the vault door. It is now lighter wood (#C8A06A); redo done.
  - The first hanger bar was wood (#8A6440) and vanished in the empty still, leaving two floating gold nubs. It is now brass; redo done.
  - The head stand's first base band (1.48 wide) read as a plate. It is now a thin 1.44 band, with broader 1.3 gold shoulders; redo done.
  - All three now read as Vault furniture: planks and gold, blocky, no new texture.

End-frame band (Cam_End, 16:9, FOV 70; NDC of everything above the chest mouth, stand plus item):
- Head with Crown: y -0.04..0.49.
- Cape at face 0: y 0.22..0.57. At 180 the hook top is the same height.
- Outfit pieces without the rig: y 0.22..0.51.
- All three sit inside the free middle band (top <= 0.58).
- The class mannequin's head (rig 6 x fit 0.705 above the plate) would reach about 0.58-0.6. That path is probe-only in Release 2 (issue #6).

Spec-open decisions I made:
1. HeadForm is 1.4, 0.05 inside the 1.5 head box, with its top on the seat (0.75). A hat built for the 1.5 head never shares a face with it.
2. Colours:
   - The form is lighter wood than any Vault crate.
   - Neck and posts use the Vault's shelf woods.
   - Collar, caps and hook are #FFC83D. Bands, hub and the hanger bar are #B8923A.
3. The hook is three blocks named Hook, Hook_Bend and Hook_Tip. The spec says "Hook (<= 3 blocks)"; "Hook" is the stem. Its height is 3 rig pixels, so it never reaches the text band.
4. MannequinBase.Anchor is a 0.2 cube; the spec gave only its point.
5. The stored WorldPivot is set to the Anchor as well as the PrimaryPart.
6. The 40s digest is djb2 of a canonical text of every part relative to its Anchor (defined in the chunk header). A reviewer can recompute it from the saved tree.
7. Sparkle additions the spec did not list: a tail fade (Transparency 0 -> 0 at 60% -> 1), LightInfluence 0 so it glows evenly in the candle-lit room, Rotation 0, and the house size curve (peak at 30% of life).
8. Faces: no two faces of a stand share a plane (bands and caps stand 0.02-0.05 proud), because Cam_End and Cam_Crane look up at the undersides.

PRINCIPLES CHECK:
- 1 World first: PASS. The won hat, cape or outfit is shown on a physical stand in the Vault; no panel is added.
- 2 Show, don't tell: PASS. Head form, coat hanger and class mannequin say "hat, cape, outfit" without a word; the sparkle carries the rarity colour.
- 3 Every action answers back: PASS. A try-on of Epic and up answers with a burst of 10-14 sparks in its colour, and the reveal's End gains the stand's turn. The sounds belong to A2 and A4.
- 4 One clear goal: PASS. Nothing is added to the HUD or to the reveal's text band (End-frame NDC tops 0.49 / 0.57 / 0.51, at most 0.58).
- 5 The fair is alive: PASS. The Vault's look is kept (planks, two golds, no new texture), and the stand gives the End frame its one slow turn.
- 6 Players' words: PASS. No text is added.
- 7 Phone first: PASS. No GUI; the stand sits between the chest and the item, which fitShot already frames on narrow screens.
- 8 Calm, kind and honest: PASS. Display only: no purchase, roll or odds change. One burst of at most 14 particles, never a strobe; reduced motion turns it off in WardrobeStage.
- 9 Test hooks never shape the UI: PASS. Stable Names for code and the probes (RevealStands, HeadStand, CapeHanger, MannequinBase, Anchor, Post, WearSparkle, Spark); no visible text and no hook attributes on the stands.

HANDOFF:
- In this report (no `Handoff out:` was given): 4 templates, 2 moments (try-on sparkle, reveal stand), 3 open questions (issues #1-#3).
- RevealStands.HeadStand <- ChestCutscene.buildStand (Head row; KitAssets.Enabled() and Wear.Template):
  - Build: Clone, ScaleTo(item:GetScale()), then PivotTo(Handle * scaled(AttachOffset)^-1).
  - At RarityPop: parent the stand and rise it on Effects.Item.Settle.
  - From End: turn once with Stands.Turn.
  - motion settle (0.5 s Sine InOut rise) + Stands.Turn (2.4 s Sine InOut) | sound none (decision 13) | fx none
- RevealStands.CapeHanger <- ChestCutscene.buildStand (Cape row):
  - Build: same, with PivotTo(Handle * scaled(CapeJointC1) * scaled(CapeJointC0)^-1).
  - Needs the kit cape at FaceDegrees 180 (#1).
  - motion settle + Stands.Turn | sound none | fx none
- RevealStands.MannequinBase <- ChestCutscene.buildStand (Outfit row):
  - Build: a clone beside RigPreview.Clone(Look, ClassId) inside Stands.Name.
  - Base Anchor at torso * (0, -3.375 * scale, 0) (#3).
  - motion settle + Stands.Turn | sound none | fx none
- Fx.WearSparkle.Spark <- WardrobeStage.Sparkle(slot, rarity), Wear kind:
  - Clone the Spark emitter, not the Attachment, into the anchored WearSparkleBox holder (bounding box x Pad 1.15).
  - Color = the rarity colour or the Mythic gradient.
  - :Emit(SparkleFor count), halved on low-end. Destroy the holder after SparkleSeconds.
  - motion none (one burst) | sound WearRare (Audio key from A2, played by Wardrobe) | fx WearSparkle
- Re-run order: ui/34 must run after any re-run of ui/07-fx.luau, because 07 rebuilds Assets.Fx. world/40s depends only on Assets.Vault existing.

ISSUES:
#1 [HIGH]: Kit capes face the reveal camera with their lining, so the hanger stands in front of the cape and its post runs down the chest's front
Location: Theme.Cutscene.Effects.Item.FaceDegrees.Cape (0), ChestCutscene updateItem / buildStand; stills a3-05, a3-06 vs a3-08, a3-09
Expected: the cape's outside toward Cam_End, with the hanger hidden behind it (spec Part 3; C153 Stands "dot > 0")
Actual (Cape_Starfall at face 0):
- The rig back's dot with the direction to Cam_End is -0.916. The torso anchor is at Vault z 1.124, in front of the cape (rows at z 1.6-1.9).
- The post, 0.91..1.34 wide in z, stands 0.188 in front of the chest body's front face (z 1.1) from the mouth to the pedestal, at rest.
- At face 180: the dot is +0.928, the anchor is at z 2.476 and the post is inside the chest. There is no protrusion at rest or during the rise, and the star side with the shooting star faces the camera.
Impact: the player sees the plain lining with a pole through it and a pole stuck to the chest front; C153 Stands fails its cape mark.
Fix: luau-scripter (Theme row; the architect confirms):
- Reveal kit cape templates at 180 degrees, for example a `FaceDegrees.KitCape = 180` used when itemTemplate resolves a kit Wearables template.
- Voxel capes (KitArt off, live) keep 0.
- Re-run C50 and C51.

#2 [MEDIUM]: The head stand slides up through the chest's front wall at the start of its rise
Location: ChestCutscene updateStand (spec: Rest lowered by Rise straight down); Assets.RevealStands.HeadStand
Expected: the stand rises out of the chest mouth (R4)
Actual:
- With Head_Crown (fit 1.557), HeadForm and Trim_1 stand up to 0.43 studs in front of the chest body's front face (z 1.1) from RarityPop until the form clears the mouth, about the first 0.23 s of the 0.5 s Settle.
- The cause is depth, not width. Anchor_ItemRest is 1.2 in front of the chest centre, and a 1.4-deep form at hat scale is 2.2 studs deep.
- The cape at 180 and the outfit base do not protrude.
Impact: a wooden block pushes through the chest's painted front for a quarter second while the item settles.
Fix: luau-scripter, in updateStand:
- Start the rise on the chest's centre line: offset Rest by (0, -Rise, dz) with dz = Anchor_Chest.Z - Rest.Z, both eased by the same Item.Settle.
- Measured over 41 samples per stand: 0 protrusion for all three.
- Shrinking the form instead would leave a hat overhanging a 0.9-deep head.

#3 [LOW]: The mannequin's feet sink into the base plate
Location: spec ChestCutscene "base's Anchor at torso * CFrame.new(0, -CharacterRig.RootCenterY() * scale, 0)"
Expected: the plate top at the rig's feet
Actual:
- RootCenterY is 3.25, but the rig's torso centre is 3.375 above its feet (Config Rig.Parts.Torso.Center 18 px x 0.1875).
- So the plate top sits 0.125 x scale too high: 0.088 studs at the outfit's fit of 0.705.
- Measured: the Gambeson legs end at 7.000 and the plate top is at 7.110 (Vault space).
Impact: the feet sink into a 0.14-stud gold plate; a small but visible seam on the mannequin.
Fix: luau-scripter: use Rig.Parts.Torso.Center.Y * Rig.PxStuds (3.375) for the base offset.

#4 [LOW]: Re-running ui/07-fx.luau deletes WearSparkle
Location: ui/07-fx.luau (destroys and rebuilds Assets.Fx)
Expected: Fx replays keep every template   Actual: 07 rebuilds the folder without WearSparkle
Impact: the try-on sparkle would silently fall back to nothing. WardrobeStage should warn once; C153 Sparkle catches it.
Fix: Game Master: note "run ui/34 after ui/07" wherever the ui replay order is kept. This is also stated in 34's header.

#5 [LOW]: Assets.RevealStands is a new saved Assets child that KitAssets does not know
Location: ReplicatedStorage.Shared.KitAssets SAVED_ASSETS
Expected: the saved Assets folders listed, so no future kit family can target one   Actual: the list has 8 names and not RevealStands
Impact: none today; a later family named RevealStands would collide.
Fix: luau-scripter: add "RevealStands" to SAVED_ASSETS in the A4 KitAssets pass, which is optional.

#6 [LOW]: The class mannequin's head reaches the top of Cam_End's free band
Location: ChestCutscene buildStand, Outfit row (probe-only in Release 2)
Expected: everything at End inside y -0.49..0.58   Actual: rig 6 x 0.705 = 4.2 studs above a plate at y 7.1, so the head top is about 0.58-0.6
Impact: none in Release 2, because no chest rolls an outfit. A later outfit pool could put the head under the reveal's title text.
Fix: architect, when outfits join a pool: fit the mannequin rig rather than the outfit to Item.Size, or lower the rest point for outfit rows.

WAITING ON AIDEN:
- None new. The three stands and the sparkle join Ask F3, the feel review (studio_ui), which the architecture already files.
  - F3 also asks Aiden to confirm block-built stands in the vault's own wood and gold.
  - My two look calls go to F3 as well: the lighter wood head form and the brass hanger bar.

Not done here, on purpose: no commit. The two chunks, the preview tool and the 11 stills are untracked files for the Game Master's commit. No script Source was written. The Edit camera was moved for the stills and restored.

READY FOR REVIEW
