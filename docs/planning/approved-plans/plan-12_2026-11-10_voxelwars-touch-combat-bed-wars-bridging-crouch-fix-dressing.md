# VoxelWars: touch combat, Bed Wars bridging, crouch fix, dressing room and the full cosmetics revamp

## Context

Aiden tested v460 (the phone layout fix, live and private; its script sizes match the reviewed build) on his phone and PC on 2026-11-10:
- "Mobile view looks so much better."
- **Phones cannot swing or place blocks.** `Controllers/Interact.luau` reads only MouseButton1/2 (lines 576-613). There is no touch path to attack, break, place, eat or draw the bow (buglist P1, ask 23).
- **No Bed Wars bridging on PC or phone.** Crouch already has an edge guard (`Stance.luau` 224-303, 0.4-stud overhang). Matches force first person (`MatchCamera.luau:178`), and the look-down limit means the crosshair hits the top of the support block, never its side, so the server refuses the placement as "occupied". The server already accepts a side-face placement, which is how bots bridge (`VoxelService.handlePlace` 417-475; `BotNav` 259-315).
- **Crouch looks broken.** `Crouch_Idle`/`Crouch_Walk` tip the torso 28° about the *hip* (RootJoint pivot at the torso bottom). The head is counter-rotated, the arms hang vertical and the straight legs scissor. Nothing lowers the camera (`AnimationData.luau` 3908-4204, authored in `tools/anim/pack_clips.py` 711-752).
- **The Locker preview is low quality and hides cosmetics.**
  - `RigPreview.ShowCharacter` draws a front-on, backlit ViewportFrame clone (FOV 70, `MetaConfig.SeenCamera` with no yaw) that fills about half the frame. The cape is behind the body.
  - The preview strips BillboardGui, Trail and Particles, so the name colour, title and trail cannot show. Frame and kill message were never on the model.
  - Clicking a card equips it at once; there is no try-on.

**Aiden's choices (2026-11-10):**
- Phones get on-screen buttons.
- Bridging gets a bridge assist.
- Cosmetics are viewed in a dressing-room stage.
- The cosmetics revamp is the **full** Part B wave at once: remade and new hats and capes, outfits, textured trails, effect slots and bigger pools. That wave is already specified in `C:\Users\aiden\.claude\plans\typed-imagining-dragon.md` (Part B, Slices 8a, 10, 11 and 12).

**Structure:**
- **Release 1, "Controls":** touch buttons, bridge assist and the crouch fix, as one publish. This is gameplay, and it is broken on phones today.
- **Release 2, "Wardrobe":** the dressing room plus the full cosmetics revamp, as one publish.
- **Order:** Release 2's art starts now, in parallel, because Blender and the boards never touch Studio. Studio code stays serialized under DevPlayLock.

Check ids: Release 1 uses C160-C163. Release 2 uses Part B's C130-C135 (C133 now includes the dressing room). Part C keeps C140-C150.

---

## Release 1: Controls

### 1a. Touch controls (on-screen buttons)

**Interact.luau**
- Extract the bodies of the mouse handlers (576-613) into `primaryDown()`, `primaryUp()`, `secondaryDown()` and `secondaryUp()`. The mouse calls them unchanged, so desktop behaviour stays exactly as it is.
- A touch press uses the screen-centre ray (extend `aimRay` 213-222 to touch) and sets `pressFree = false`.
- `SetEnabled` and `onFocusLost` also clear the touch state.

**New `Controllers/TouchActions.luau`**
- It builds two big buttons in MatchHud, shown when `UserInputService.TouchEnabled` (phones *and* tablets; not `IsPhone`):
  - **Action:** hold breaks blocks and draws the bow; a tap swings.
  - **Use:** hold keeps placing; a tap eats.
- The icons follow the held item (sword, pickaxe, bow, food, block).
- Placement and sizes go in Theme rows plus Theme.Phone rows. They must keep the phone spec's zones (`reports/v1/experience-designer-phone-look.md` CROWDING BUDGET): nothing in the jump corner (x > W-180, y > H-180), nothing in the thumbstick area, and a minimum size of 56 pt.
- The buttons hide with modals (`ClientMain.applyModal` 105-115), outside matches and Training, and in the cutscene.

**Other changes**
- Config: an `Input.Touch` block next to `Config.Input` (486-494).
- Studio hook: `UIKit._SetTouch` (2855) also forces TouchActions on, so a PC session can test the buttons by calling their handlers.
- Docs: buglist P1 and T6, ask 23, and the "Every action has a touch path" ticks in `architecture*.md` are updated once the phone proves it.

### 1b. Bridge assist (client only; the server is unchanged)

**Rule, in `Interact.update` (383-413):** when `Stance.Current() == "Crouch"` and the player stands on a block (the cell under the feet) and either
- the aim hits that support block's **top face** within `Bridge.EdgeBand` studs of an edge, or
- the aim misses into the void while the crosshair points past that edge,

then the target becomes the support block with the **horizontal normal toward the drop**, chosen from the horizontal look direction snapped to the grid. This is the same cell the bots bridge into.

**Feedback and server**
- A ghost outline shows the target cell, so the player sees where the block goes. It lives in Theme rows and works the same on PC and phone.
- The server already validates reach, line of sight, occupancy, rate and mode rules (`VoxelService` 417-475). No remote changes.
- Config: an `Input.Bridge` block: `EdgeBand`, `MissReach`, `GhostTransparency`.

### 1c. Crouch fix

**Re-author `Crouch_Idle` and `Crouch_Walk` in `tools/anim/pack_clips.py` (711-752):**
- Keep the neck about fixed. Rotate about 20-25° and move the torso back by 12·sinθ px and up by 12(1-cosθ) px with the existing `to` channel. That is a top-pivot tilt on the existing hip joint.
- Legs go back about 4 px, parallel and vertical, with short strides in the walk.
- The head stays upright over the shoulders.
- The arms lie along the body, 0-6° from the chest.
- The upper body drops about 3 px.

**Pipeline (from `art/blender/README.md` and the explore findings)**
- Update `Sneak` (`tools/anim/author_clips.py` 185-191) to match, so `check_crouch` (`tools/anim/check_pack.py` 303-314, which pins the crouch clips to Sneak) keeps guarding them.
- Run, in order:
  1. Blender headless `author_clips.py` + `export_clips.py`.
  2. `node tools/anim/clips_to_luau.mjs`.
  3. StyLua.
  4. `check_pack.py`.
  5. Refresh the strips (`render_pack_strips.py`).
- Update C60's crouch tolerance (`CutsceneProbe.luau` 1182-1187) and the crouch footstep rows (`Config.luau` 2020-2022) if the stride changes.

**Client feel**
- Tween `Humanoid.CameraOffset` down about 0.6 studs while `Stance == "Crouch"` (Stance.luau, local, in a Config row).
- While crouched, skip `applyLean` and use a lower `RootMaxDeg` (`AnimationPlayer.luau` 951-984; `Config.luau` 2361-2362).

**Installing AnimationData:** it is 393 KB, beyond the 200k-character Source limit, so it goes in as an `.rbxmx` that **Aiden inserts with Insert from File** (memory: large-module-install). That is Aiden's one manual step.

**Aiden gate:** a before/after crouch strip (idle, walk, first person) before the import.

### 1d. Proof, then publish

**Order:** luau-scripter (1a, 1b, camera and feel) → luau-reviewer → mirror and mirror-gate → roblox-playtester → computer-player → board → one-chunk clean-up and preflight → Aiden's Alt+P → his phone test.

**Checks**
- **C160 Touch:** with `_SetTouch`, both buttons appear in Bed Wars and Training and hide in the hub, a modal and the cutscene. Their handlers break, place, swing, eat and draw/release the bow through the same remotes as the mouse. The mobile check passes with the buttons at 772 and 844 wide. On desktop: 0 differences.
- **C161 Bridge:**
  - A Bed Wars harness match, crouched at an island edge, walking backwards: 8 blocks bridged over the void with no fall and no refused placement.
  - Control: assist off, the same walk must fail ("occupied", or a top-face placement).
  - Uncrouched, the targeting is unchanged.
- **C162 Crouch:**
  - `check_pack` passes.
  - In-play stills match the strip.
  - CameraOffset drops and restores.
  - C60 passes with its new tolerance.
- **Aiden's phone:** swing, break, place, eat, the bow and bridging in one Bed Wars match.

---

## Release 2: Wardrobe (dressing room plus the full cosmetics revamp)

### 2a. Dressing-room stage (replaces the "Seen by others" viewport)

**Stage and camera**
- A world-space stage at a fixed far-off spot, following the chest cutscene pattern (`Theme.Cutscene.StagePosition`, `ChestCutscene.luau` camera take-over and restore, the CONTRACT-voxel3d rules). It has a podium, a backdrop and its own lighting rig.
- A **client-only clone** of your character, so trails, particles, the name tag and auras all render: no ViewportFrame limits.
- Opening the Locker moves the camera there; closing restores it.
- Drag to orbit, plus front, back and side buttons and a pinch or wheel zoom.
- The clone idles, and walks in place on the Trail tab, so the trail draws.

**Showing every slot**
- The name tag on the clone shows the name colour, the title and the VIP badge.
- Kill message: a sample kill-feed line is drawn.
- Frame: a sample leaderboard row is drawn.
- KillFx, Aura and WinFx (from 2c) play on a stage dummy or on the clone.

**Try-on before wear**
- Selecting a card previews it on the clone. **Wear** equips it (`Locker_Equip`, unchanged).
- Locked items show how to get them: chest, Shop or Gem chest.
- The client attach math moves from server-only `CosmeticService` (157-266) into a shared `Shared.Wear` module, following the `ClassGear` pattern. The server and the preview then use the same code.

**Layout and phones**
- The Locker panel becomes a side list on desktop and a bottom sheet on phones (Theme.Phone rows).
- TouchControls are off while it is open.
- Optional: a "Seen in a match as <class>" toggle (`ClassGear.Dress`).

**Code touched:** `MetaUI.luau` (`renderSeenByOthers` 845-888, the card click 962-967, `sync3D`, `watchLook` 1610-1635), `RigPreview.luau` (Clone with try-on rows; `STRIPPED_CLASSES` 38-46 no longer applies on the stage), `MetaConfig` (`SeenCamera` becomes Stage rows), and new `ui/` chunks for the saved layout.

**Gate:** an experience-designer board for the dressing room (look, layout and phone sheet), approved by Aiden before the build.

### 2b-2d. The full revamp

These are the Part B slices in `typed-imagining-dragon.md`, unchanged in content.
- **8a kitlib and resolver:** `tools/kit/kitlib/` taken out of `make_gear.py` (byte-identical gear proof). `Shared.KitAssets.Model(key)` routes to `Assets.Wearables`. Templates live in `ServerStorage.KitArt`.
- **Slice 10, Wearables:**
  - Remake the 5 hats and 7 capes in Blender at class-gear quality, with draped, swaying capes.
  - Add 10 hats, 6 capes and 4 outfit sets.
  - `Shared.Wear` over ClassGear (it doubles as 2a's attach module). Layering: armor > class gear > outfit in matches; outfits show in full in the hub.
  - Budgets: hat 1,500 triangles, cape 1,000, outfit 3,800.
- **Slice 11, VFX:** textured trails (5 upgraded plus 5 new) and the new slots KillFx (server to client, rate-limited, within 120 studs), Aura (hub only) and WinFx. Particle caps: hub 120 live, match 80, half on low-end.
- **Slice 12, Loot:** Wood pool 21 → about 41, Gem pool 25 → about 48, per-item odds everywhere, Index pages for the new slots, PolicyGate unchanged (fails closed).
- **Budgets:** GraphicsTexture 150 MB or less with the dressing room open, and in an 8-player match. The rarity glow steps stay as in Part B.

**Aiden's gates:**
- Boards: W0 (outfit direction), then W stills; the F0 storyboard, then F captures.
- The P pool table and odds (ask 18).
- Uploads, Import 3D and Studio saves.
- The Release 2 publish.

### 2e. Proof, then publish

The same chain as 1d, with:
- **C130:** resolver rollback.
- **C133 Wear:** extended to the dressing room. Open, orbit, front and back, try on every slot without equipping, wear, close with the camera restored, 0 stage rigs after close, phone sheet layout.
- **C134:** FX caps, trail and KillFx range.
- **C135:** pools, odds and PolicyGate.
- **roblox-playtester Test 7:** texture memory with the dressing room open, and in an 8-player match.
- **computer-player:** the wardrobe walkthrough.
- **Aiden:** a phone check.

---

## Critical files

**Release 1**
- `src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Interact.luau`, `Stance.luau`, `AnimationPlayer.luau`, `MatchHud.luau`, `ClientMain.client.luau`, the new `TouchActions.luau`.
- `ReplicatedStorage/Shared/Config.luau` (`Input`, `Stance`, `Anim`), `Theme.luau` (Phone and touch rows), `AnimationData.luau` (generated).
- `tools/anim/pack_clips.py`, `author_clips.py`, `check_pack.py`.

**Release 2**
- `Controllers/MetaUI.luau`, `RigPreview.luau`, `ChestCutscene.luau` (pattern only).
- `ServerScriptService/Server/Services/CosmeticService.luau` → the new `Shared/Wear.luau`.
- `MetaConfig.luau` (Cosmetics rows, SeenCamera, Stage rows).
- `ui/04-locker-shop.luau` and new `ui/` chunks.
- `tools/kit/*` and `tools/models/make_gear.py`.

**Reuse**
- `UIKit.WatchPhone`, `ApplyPhoneRows` and `IsPhone`.
- `ui/99-mobile-check.luau` crowding checks.
- `PhoneLayout` Run hook.
- `ClassGear` attach pattern.
- ChestCutscene stage and camera rules.
- `BotNav` bridging normal logic.
- `TrainingProbe` place and bridge probes (about 370-375, 2406).

## Verification (end to end)

1. Every code change goes through: luau-reviewer PASS → mirror (`vwdump` + `mirror_from_log` + `write-mirror --prune`) → `foreman.mjs mirror-gate T-Interactive/games/voxelwars` PASS.
2. roblox-playtester 8 tests, plus the computer-player walkthroughs, with a game check and DevPlayLock for every play session.
3. The new checks have controls that fail first (C160-C162; C130 and C133-C135).
4. Board first, then a one-chunk clean-up and the read-only preflight; nothing writes to Studio after it. Aiden publishes; then published-versions plus `.rbxl` chunk sizes against the mirror, and a schema-snapshot check (no save change in Release 1; Release 2 adds cosmetic ids only, so schema v3 holds unless new Owned shapes appear).
5. Aiden's phone run for each release: touch, bridging, crouch; then the dressing room and new items.
