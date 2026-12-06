# VoxelWars: Slices 6 and 7 together (match maps + Blender class gear), as ultracode workflows

## Context
- **Done:** the hub town and the premium Vault are built in Studio, behind the Studio-only Polish switch, and saved 2026-11-07 15:06 UTC. Aiden approved the Vault in full (ask 35 closes; the light shaft stays as it is). Gate H, his play of the whole town, is still open.
- **What remains of the round** (`floofy-wobbling-hamming.md`): Slice 6 (match-map decor), Slice 7 (class gear), then Gate C (full sign-off, switches on, publish).
- **Aiden's call (2026-11-07):** run both slices at once with ultracode, and model the class gear in Blender in the town kit's hand-modelled style, not as voxel pieces.

**What the code says, Slice 6 (match maps)**
- Every match map is built by code when the match starts, in `Workspace.Arenas.Arena<slot>_<Mode>`, which holds a `Blocks` folder and a `Props` folder.
  - `MatchService.Start`, `src-mirror/ServerScriptService/Server/Services/MatchService.luau:624-707`, runs `mode.Build` then `mode.Setup` in a pcall.
  - The arena origin is `Config.ArenaOrigin` (0, 100, 1500) + slot × 900 on X.
  - Mode sizes are fixed per mode (`Config.luau:705-950`), so each mode's map is the same every match.
- Nothing is cloned from a saved model, and no match decor exists.
- **Constraints decor must meet:**
  - Stay out of `Blocks`. Breaking needs a block record (`VoxelService.luau:484-503`).
  - Be `CanQuery=false`. Hover, Murder Mystery shots, arrows and MatchCamera raycast everything except the character.
  - Keep bot paths unchanged:
    - Bed Wars and Sky Wars bots move in straight lines over block cells (`BotNav.luau:173-241`).
    - Murder Mystery bots use PathfindingService, which avoids every CanCollide part.
    - Murder Mystery spawns and gold use the open floor cells (`Modes/MurderMystery.luau:121-129`).
  - Expect blocks to overlap it: block placement checks only bounds and characters, so a block can be placed inside decor.
- **Lights:** the hub's lights and effects bind only to `Workspace.Map`.
- **Parts:** one arena measured 1,067 parts, and the hub in play has 1,828. Two concurrent arenas with decor approach the 5,000-part hard limit.

**What the code says, Slice 7 (class gear)**
- **Classes:** 8 classes (`MetaConfig.luau:498-648`), used only in Bed Wars and Sky Wars. None is sold for Robux. Tank costs 500 Gems.
- **Today a class changes nothing visible in play.**
  - Cards: `MetaUI:572-622` → `Icon3D.MountRig` → `RigPreview.Clone`, which shows only the skin, a chest band and the first kit item.
  - Classes-hall mannequins: `ClassService.luau:215-260`. They hold a coloured stick.
- **The character:** a custom 6-stud R6 voxel rig.
- **How cosmetics attach:** `CosmeticService.Dress` (`:387-406`) clears and re-adds `Cosmetic_Head`, `Cosmetic_Cape` and `Cosmetic_Trail`. A hat is a single MeshPart from `ReplicatedStorage.Assets.Models`. The right hand holds the item, the back holds the cape, the head holds one hat, and the left arm is free.
- **Accessories:** the `Accessory` class is stripped for 2 s after spawn, so gear must not use it.
- **Clients:** `ServerStorage.WorldKit` is not visible to clients. Gear must live where the client portraits can read it: `ReplicatedStorage.Assets.*`, filed the way `world/41_file_models.luau` files item meshes.

## Recommended approach

### Slice 6: match-map decor
- **Runtime:** a new server module `Services/ArenaDecor`, Polish only.
  - `MatchService.Start` calls `ArenaDecor.Dress(match)` right after `Build`/`Setup`, inside its own pcall, so a decor fault can never break a match.
  - It clones `ServerStorage.ArenaDecor.<ModeId>` (pivot = arena origin) into a new `Arena…/Decor` folder, never `Blocks` or `Props`, and pivots it to `match.Arena.Origin`.
  - Every part is Anchored, with CanQuery, CanTouch and CanCollide false. The folder goes with the arena on Close.
- **Placement rule:** nothing inside a mode's build volume (BuildMin to BuildMax plus a margin) and nothing on a Murder Mystery floor cell.
  - Allowed: distant sky islands, trees, rocks and banners around the play area; generator shrines framing the Bed Wars generator pads at their edges; Duels stands beyond the bridge; and wall-mounted dressing in Murder Mystery rooms (paintings, sconces, shelves on the brick walls, rugs flush under the floor line).
  - The Training arena gets a set too.
- **Authoring:** decor sets are built in Edit as `ServerStorage.ArenaDecor.<Mode>` by world chunks from per-mode placement JSON. This is the MapTown pattern (`tools/world/make_town_art.py`, `world/80_town_art_lib.luau`), retargeted to an arena-local frame.
  - It reuses WorldKit pieces: trees, `Lantern_Post_A`, banners, flowers, rocks, `Tree_Far`, `Island_Underside`, cliffs.
  - The arena-only pieces are new Blender batches 21+ in `tools/world/make_world_kit.py` on a new sheet, `world_atlas_5.png`. Sheets 1-4 stay frozen.
- **Budgets, per arena:** decor at most 250 parts and 60,000 triangles. Lights stay off by day (the panes glow Neon).
  - The architect measures how many arenas run at once and proves that the hub plus N arenas fits under 5,000 parts, or lowers the cap.

### Slice 7: class gear (Blender)
- **Pieces:** 2-3 pieces per class, about 20 in all, hand-modelled in a new generator `tools/models/make_gear.py`. It is separate from make_world_kit.py, so the two designers never share a file.
  - Each piece is one MeshPart on its own painted sheet (`art/gear/gear_atlas.png`), at most about 600 triangles, and at most 1,500 per class.
  - The pieces export to `art/gear/gear-1.fbx` and are filed by a new `world/42_file_gear.luau` into `ReplicatedStorage.Assets.Gear.<ClassId>`.
- **Slots, kept clear of the cosmetics:**
  - left arm or forearm (shield, lamp, bracer)
  - belt and hips (bag, pouches, tools)
  - shoulders and chest front
  - head, as one optional piece
  - Never the back (the cape) or the right hand (the held item).
- **The hat rule:** a worn hat cosmetic wins, and the gear's head piece hides. So each class must read clearly without its head piece.
- **Code:** a `ClassGear` module, `GearDress(rig, classId)`.
  - It clears and re-adds `ClassGear_*` welded parts on every dress, so nothing duplicates.
  - Called from:
    - `RigPreview.Clone`, for the cards;
    - `ClassService`, for the mannequins, after `StandRig`;
    - the match spawn path, in Bed Wars, Sky Wars and Training class trials (`EquippedClass` / `TrainingClass`).
  - Polish only. Not in the hub walk-around, by default.
  - Low-end: the atlas images are re-rendered with gear (`tools/models/make_atlas.py`), so the flat fallback matches.
- **Per character:** at most 3 gear parts. Gear rows are never Index rows, which keeps C40's total at 44.

### Orchestration: ultracode workflows, both waves before the reset (Aiden, 2026-11-07)
- **Usage:** 76% used, reset 2026-11-08 18:00 UTC. Both waves run now, back to back. To fit, the Studio code work starts as soon as the architectures are filed, on stand-ins and the existing WorldKit pieces, while the designers model in Blender. This is how the Vault's scripter ran in parallel with its models.
- **The 95% guard:**
  - **When it is checked:** the Game Master checks `get_usage` before every workflow and between every phase. Workflows are kept short (one phase each) so the check happens often.
  - **What happens at 95%:**
    1. Start no new agent; running agents finish their current step.
    2. Leave Studio in Edit with no lock.
    3. Save Studio (foreground checked, never Publish) if anything changed.
    4. Mirror and gate whatever code is in.
    5. Record `state.json` with the exact next step.
    6. Commit and push.
    7. Notify Aiden (PushNotification plus the closing message), saying what is done and what resumes after the reset.
- **Workflow 1, design and models** (two tracks pipelined in parallel, about 11 agents):
  1. A `roblox-architect` per track, in parallel:
     - `architecture-arenas.md` (TYPE B), with decor zones per mode in arena-local studs, placement rules, budgets and checks;
     - `architecture-gear.md` (TYPE C), with pieces per class, slots, the hat rule, call sites and checks.
  2. Two critics per document, in parallel, each prompted to refute:
     - maps: bots, blocks and raycasts; budgets and concurrency;
     - gear: cosmetic and check conflicts (C21, C25, C30, C34, C40, C52, C53, C59, C62, C66, C70); kid safety and performance.
  3. Each architect revises.
  4. An `experience-designer` per track, Blender headless CLI only:
     - maps: batches 21+, sheet 5, per-mode placement JSON, a still per mode;
     - gear: make_gear.py, the gear sheet, gear-1.fbx, each class wearing its gear (portrait plus a side-by-side of all 8), and the re-rendered card atlas cells.
  5. A completeness critic over both tracks.
- **The Game Master after Workflow 1:**
  - Files both architectures verbatim and verifies hashes and frozen sheets on disk.
  - Sends the stills to Aiden.
  - Opens **Gate M** (maps look) and **Gate G** (gear look). Their yes covers uploading the two new sheets, Import 3D of the new FBX files, and the save, by computer use with the foreground checked and never Publish, as Gate V did.
- **Workflow 2, Studio build and test.** It starts right after the architectures are filed, alongside the Blender step, and the new art drops in after Gates M and G.
  - **Studio writes run one at a time,** under a DevPlayLock, with no play session while a game is in front.
  - **Gates M and G:** sent to Aiden's phone as push notifications the moment the stills exist. Only the upload, the import and the placement of the new pieces wait for his yes.
  - **Code and world:**
    - A `luau-scripter` for ArenaDecor plus the MatchService hook plus the checks runs at the same time as the `world-builder`, which builds `ServerStorage.ArenaDecor` from the JSON, first with existing WorldKit pieces and stand-ins. They touch different instances.
    - Then a `luau-scripter` for ClassGear and its call sites plus the checks, on stand-in gear parts until the real gear is filed.
    - That scripter also takes the folded-in items:
      - T33, the Murder Mystery murderer leak, a Gate C blocker;
      - T67, the old comments;
      - T68, wiring `tools/checks/edit-baseline.luau`;
      - the reviewer's two LOW test-code fixes.
  - **Review:** two `luau-reviewer`s in parallel, one per slice, each with Foreman findings. Then adversarial verification of each finding, and a fix loop until PASS.
  - **Game Master:** mirror and `mirror-gate`.
  - **Testing:**
    - The `roblox-playtester` (structure).
    - Then a `computer-player` per slice, one at a time, playing each of the 6 modes plus Training with decor and gear.
    - The regression: BotHarness C01-C19 (bridging, Murder Mystery pathing, C19 no arena left over), MetaHarness, TrainingHarness, and the town suite.
  - **Close:** stills per mode and per class in play, then the save, commit and push.

## Critical files
- **New:**
  - `src-mirror/.../Services/ArenaDecor.luau`
  - a `ClassGear` module (Shared or Controllers, as the architect places it)
  - `tools/models/make_gear.py`
  - `world/42_file_gear.luau`
  - the arena decor world chunks (`world/9x_arena_*.luau`) and their placement JSON
  - `architecture-arenas.md` and `architecture-gear.md`
- **Edited:**
  - `MatchService.luau` (the hook)
  - `RigPreview.luau`, `ClassService.luau`, `LoadoutService.luau` or `CosmeticService.luau` (the call sites)
  - `MetaConfig.luau` (Polish rows)
  - `tools/world/make_world_kit.py` (batches 21+, sheet 5), `make_town_art.py` (an arena-local target), `tools/models/make_atlas.py`
  - `ServerStorage/VoxelTest/*` (new checks C124 for maps and C125 for gear)
- **Records:** `state.json`, `buglist.md`, `art/uploaded-world.json` plus a gear record, `content/assets.json`.

## Verification
- **New checks:**
  - **C124:** with Polish on, each mode's arena has its Decor set. Nothing is queryable, touchable or solid; nothing sits in Blocks or Props, inside the build volume, or on a Murder Mystery floor cell; and the part cap holds. With Polish off there is no decor, and Close leaves nothing behind.
  - **C125:** gear appears on the 8 cards, the 8 mannequins and in play for the equipped class. A hat hides the head piece. Re-dressing does not duplicate gear. There is none with Polish off, and none in the hub walk-around.
- **Controls:** each check's control is run first, where it can fail.
- **Regression:** BotHarness C01-C19 with decor present, MetaHarness (C21-C70 named above), TrainingHarness C66/C70, the town suite (C114-C123), and C114's Polish-off boot if Aiden allows the Theme flip.
- **Measured:** parts with the hub plus the maximum concurrent arenas under 5,000; triangles per arena; GraphicsTexture under 160 MB with two new sheets; `ClassGear` ms on the cards.
- **Pipeline:** mirror and `foreman mirror-gate` clean, reviewer PASS, playtester PASS, computer-player `Level completed: yes` per slice, and a clean console.
- **Aiden:**
  - Gates M and G (stills, before any upload or import).
  - Then the look in play, with Gate H.
  - Then Gate C, where he decides on the switches.

## Risks
- **Weekly limit:** both waves are meant to finish before the reset. The 95% guard stops cleanly (saved, committed, recorded, Aiden notified) if they don't. Aiden's quick answers at Gates M and G decide whether Wave 2 finishes in time.
- **Studio is a single shared resource:** parallel agents in Studio collide. Studio writes and play sessions run one at a time under a lock.
- **Part budget with concurrent arenas:** the architect proves it, or lowers the cap.
- **Bots:** decor is non-solid and outside the build volumes, and BotHarness reruns with decor present.
- **Phones:** the heavier matches and gear are still unmeasured on a phone (V9, ask 13).
- **Rollback:**
  - Polish off restores today's matches and characters.
  - `git revert` the code.
  - Delete `ServerStorage.ArenaDecor` and `ReplicatedStorage.Assets.Gear`.
