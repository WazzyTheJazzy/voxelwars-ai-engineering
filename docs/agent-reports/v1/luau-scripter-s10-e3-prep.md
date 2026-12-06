=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, Slice 10 phase E3 (code half)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-e3-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decision 17 :175, IconRects :413-418, Checks :579-584, E3 :705-708) and reports/v1/game-master-s10-amendments.md
Mode: B targeted fixes (offline prepare only; nothing applied to Studio or the repo)
Task: Wire atlas-v6 (rbxassetid://111383700155179) into IconRects with the 34 KIT_CELLS rows, and fold in R2-S10-V6FAIL (V6Only, read by UIKit's failure test) and R2-S10-FLATCARDHOOK (Wardrobe mountIcon), as one reviewed set.

## In short

- **Nothing was applied.** Studio was used read-only: two hash chunks and one chunk that read the room card template. No multi_edit, no Source write, no play session. Studio equals the mirror at the start (146 of 146) and at the end (the 3 targets and 9 related modules re-hashed at 02:45 UTC).
- **3 scripts are prepared:**
  - **IconRects** (5 edits): `ATLAS_V6` set, the 34 `KIT_CELLS` rows, and the new `V6Only` field. Rects now takes the cells through `V6Only`, under the same condition as before.
  - **UIKit** (1 edit): showIcon's failure test now skips a `V6Only` key the same way it skips a `V4Only` key (R2-S10-V6FAIL).
  - **Wardrobe** (2 edits): the reviewer's #2 `mountIcon` block, which contains #1 (R2-S10-FLATCARDHOOK), with one adjustment that the V6Only change makes necessary (below). Edit 2 changes only a comment.
- **Every gate is kept.** `KIT_ATLAS_ON = Theme.KitArt.Enabled and ATLAS_V6 ~= ""` is unchanged, and Theme.KitArt.Enabled is `IS_STUDIO` until K3b. So:
  - live keeps atlas-v5, with `V6Only = {}` and no new Rects;
  - in Studio, Atlas becomes atlas-v6, the 34 keys get their cells, and the flat-card rule (already applied, until now inert) turns on.
- **One adjustment to the reviewer's block:** the failure re-mount also keeps a locked card's Icon up.
  - **Why:** with V6Only, a failed atlas-v6 hides a v6-only key instead of drawing v3, and the re-mount's own SetIcon hides it again.
  - Everything else in the block is the reviewer's text, except its comment, which described the v3 draw.
- **No check needs an edit.**
  - C52 noCell goes 34 → 0 and missing 8 → 0 through the existing code.
  - C125's `wantAtlas` already follows V6 (A4).
  - CutsceneProbe already reports `v6`.
  - C152 Cards never goes through SetIcon.
  - I did not add the flat-card D3 mark (not trivial). A hand-run, read-only Client snippet is in calc/ instead.
- **Gate preview** (mirror-gate on a scratch copy with the 3 files swapped in): **PASS, totals clean**, the same as the base copy.
  - A planted control (the new id removed from `verified`) gives exactly one C3 finding, at IconRects.luau:26. So the gate does see the id, and `content/assets.json` clears it.
  - StyLua 2.5.2 and Selene 0.29.0 are clean on all 3 new files.
- **make_atlas.py's bust change touches nothing this set reads.** Every cell place in icons-v6.json equals the pre-change test table. Only the 8 outfit `source` strings differ.

## Files

Scratch root: `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/s10-e3/`
- **`new/`:** the full new Sources (`IconRects.luau`, `UIKit.luau`, `Wardrobe.luau`).
- **`edits/`:** the multi_edit lists (`IconRects.json` 5 edits, `UIKit.json` 1, `Wardrobe.json` 2). Each carries `target` and `datamodel_type: "Edit"`. `summary.json` gives the apply order and the bytes, djb2 and lines before and after.
- **`orig/`:** the starting Sources. They equal src-mirror and Studio.
- **`calc/`:**
  - `make_edits.py`: the builder (Python).
  - `replay.mjs`: the independent replay (Node).
  - `cells.py`: the 34-row cross-check.
  - `hashcheck.py`, `studio-hashes-start.json` (all 146 scripts) and `studio-hashes-end.txt`.
  - `IconRects.diff`, `UIKit.diff`, `Wardrobe.diff`.
  - `selene-ctl/`: the Selene run and its planted control.
  - `flat-reading.client.luau`: the optional hand-run flat reading.
- **`gate/`:**
  - `gate-preview-base.txt/.json` and `gate-preview-new.txt/.json`: the Foreman reports from the scratch copies `gate/base` and `gate/new`;
  - `gate-control-c3.txt`: the C3 control, run on `gate/ctl-c3`.

**Starting point proved.** One read-only execute_luau (02:35:34 UTC) computed bytes and djb2 for every LuaSourceContainer.
- 146 of 146 equal `.mirror-manifest.json` (mirrored 2026-11-15T01:18:58Z, placeVersion 610), with 0 differences.
- Every mirror file on disk equals its manifest entry (`calc/hashcheck.py`).
- src-mirror has no diff between 8d1fe071 and HEAD (8c1bcbd7).

| Script | bytes | djb2 |
|---|---|---|
| Shared.IconRects | 7490 | 2674319321 |
| Controllers.UIKit | 89360 | 1852084121 |
| Controllers.Wardrobe | 58575 | 767242592 |
| Shared.Theme (read, unchanged) | 75876 | 2136451213 |
| Controllers.Icon3D (read, unchanged) | 23757 | 1733810138 |
| Controllers.CutsceneProbe (read, unchanged) | 83143 | 29578712 |
| VoxelTest.MetaHarness / GearHarness / KitArtHarness (read, unchanged) | 135267 / 51802 / 52078 | 3180326428 / 784779635 / 164258829 |

**The edit lists were checked offline** with `calc/replay.mjs` (Node), which is independent of the Python builder:
- the edits apply in order, and each `old_string` occurs exactly once at its turn;
- the result equals `new/` byte for byte;
- line 1 is `--!strict`, the files are LF only with no CR, and each last line is `return <Module>`.

## SCRIPTS CREATED:
- None

## SCRIPTS MODIFIED: (prepared, NOT applied; lines follow the manifest's convention, newlines + 1)
- **ReplicatedStorage.Shared.IconRects** (ModuleScript, 217 -> 256 lines; 7490 -> 9323 bytes; djb2 2674319321 -> 3977026944) [surgical, 5 edits]
  1. **Header:** one added line, "V6Only names its KIT_CELLS for UIKit's failure test (empty unless v6 is the atlas)". The existing header lines are unchanged.
  2. **`local ATLAS_V6 = "rbxassetid://111383700155179"`** (:26). Its comment (:24-25) now says when the atlas was uploaded and read back, and that `""` is the rollback.
  3. **`KIT_CELLS`** (:64-103; the rows at :69-102): the 34 rows exactly as reports/v1/art-session-s10-e3.md lists them, one row per line as V4_ONLY is written, in the report's (atlas reading) order. The comment now names icons-v6.json as the source and says what happens on a failure.
  4. **`V6Only = if KIT_ATLAS_ON then KIT_CELLS else {}`** (:118-120), beside V4Only. This is the reviewer's line (luau-reviewer-s10-a5-server.md #2). Its two comment lines are rewrapped to 100 columns; the reviewer's ran to 115.
  5. **The merge:** `for key, rect in IconRects.V6Only do IconRects.Rects[key] = rect end` (:251-253) replaces `if KIT_ATLAS_ON then for ... KIT_CELLS ...`. These are the same rows under the same condition, and this is the reviewer's block.
  - **The 12 live hat and cape keys keep their Rects places with no row.** `calc/cells.py` proves the rows:
    - 34 distinct keys, each equal to its icons-v6.json cell (64 x 64);
    - none overlaps any of the 154 existing cells, and all sit on the 64 px grid;
    - every other icons-v6.json cell equals its IconRects place, and the 12 live keys sit at their v5 places;
    - the 34 equal, as a set, the last recorded C52 noCell list (luau-scripter-s10-b3b.md).
  - **Five edits instead of a rewrite, as in the flat-cards prep.**
    - The replay proves the list byte for byte.
    - Every prefix of the list is valid Luau and live-safe. After edit 2 alone, Studio already draws atlas-v6, and the 12 live keys go flat on their re-rendered cells.
    - If you prefer one write, `new/IconRects.luau` (9.3 KB) is the equivalent whole Source, and it has the same read-back hash.
- **StarterPlayer.StarterPlayerScripts.Controllers.UIKit** (ModuleScript, 2990 -> 2991 lines; 89360 -> 89433 bytes; djb2 1852084121 -> 1699255379) [surgical, 1 edit]
  - showIcon (:489-492), the reviewer's expression:
    ```lua
    -- With the atlas gone a cell only v4 or v6 has is no use (v3 has no pixels there): the key goes
    -- on to its text mark or its caller's swatch.
    if rect and not (atlasFailed and (IconRects.V4Only[rectKey] or IconRects.V6Only[rectKey])) then
    ```
  - **Effect after a failed atlas-v6, for the 34 keys:** the label is no longer drawn from `AtlasV3` at a v6 offset, which v3 has no pixels for. None of the 34 has a Theme.Icons row, an IconFallback or an IconMark, so the label hides.
    - Then the existing failure branch takes over: `iconHook` (a mounted model keeps its label up), `keepLocked` (R2-K3-ICONFAIL: a visible Lock keeps its label up) and the caller's Swatch.
    - The 12 live keys still fall to v3's own older cells at their places, as today.
  - `usableIconId` (:448-458) is unchanged. Its V4Only rule ("the atlas beats the key's old pixel row") has nothing to do for the 34 keys, because none of them has a Theme.Icons row.
- **StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe** (ModuleScript, 2050 -> 2068 lines; 58575 -> 59533 bytes; djb2 767242592 -> 2358489954) [surgical, 2 edits]
  1. **mountIcon (:615-646):** luau-reviewer-s10-flatcards-prep.md #2's block (it contains #1), with the adjustment below.
  2. **showLock's comment (:648-650):** comment only. It used to say SetIcon hides only "the Kit titles until R2-C52". It now names the case that remains after E3: a v6-only cell while atlas-v6 failed to load.

### R2-S10-FLATCARDHOOK: the block as folded in, and the one adjustment

The new lines after the reviewer's `Icon3D.Release(label)` in the flat branch:

```lua
	label:GetPropertyChangedSignal("Image"):Once(function()
		if roomState == "Open" and label.Parent and label.Image ~= IconRects.Atlas then
			local lock = label:FindFirstChild("Lock")
			local locked = if lock and lock:IsA("GuiObject") then lock.Visible else false
			local current = selectedRow()
			mountIcon(label, row, current ~= nil and current.Id == row.Id)
			if locked then
				label.Visible = true
			end
		end
	end)
```

**What stays exactly as the reviewer wrote it:**
- `local label: ImageLabel = icon`, Release, SetIcon;
- the early return for a non-kit slot or a key with no template;
- `isSelected or not flatCard(...)` → Mount, then return;
- `Icon3D.Release(label)` in the flat branch (#1);
- the `Once` guard and the `selectedRow()` re-mount.

**What changed, and why the V6Only change requires it:**
- **The reviewer's premise:** a late failure redraws the card's label as `AtlasV3` with Visible true. The re-mount's SetIcon then draws v3 again, and the label stays visible.
- **With V6Only:**
  - UIKit's failure redraw hides a v6-only key (Image "", Visible false). The `Once` still fires (Image changed from the atlas to ""), and `label.Image ~= IconRects.Atlas` still holds.
  - The re-mount's SetIcon hides the label again. Icon3D.Mount puts it back up (`host.Visible = true`, Icon3D.luau:581) whenever it mounts.
  - Where Mount returns false, the label stays hidden, and a locked card would lose its Lock. Mount returns false on a low-end client (atlasOnly), and for a key whose model cannot be built.
  - In the deferred order, watchIcon's `keepLocked` has already run before the handler, so the re-mount undoes it.
  - renderCards (:700) and Sync3D (:1858) both re-assert the Lock after mountIcon, through showLock. The handler now does the same.
  - The Lock's own Visible is never touched by SetIcon or Mount, so reading it before the re-mount is exact. Studio read: `HubPanels.Templates.WardrobeCard.Icon.Lock` is an ImageLabel, a direct child of Icon.
- **Both signal orders end in the same state.** (Workspace.SignalBehavior cannot be read from the plugin context.)
  - **Deferred:** the handler runs after the watcher loop.
  - **Immediate:** the handler runs inside showIcon, before its final `Visible = false`. Then watchIcon's own `iconHook` (a mounted entry: Visible true) and `keepLocked` restore the label.
- **The comment:** it said a late failure shows "an empty v3 cell". It now says a v6-only cell hides and a live cell goes to v3's older art.
- **Other properties hold:**
  - The `Once` dies with the card, because renderCards destroys every card on each render.
  - A Sync3D can add a second pending `Once` on a flat card, which is bounded and harmless (reviewer's note).
  - A re-mounted card is no longer flat (its Image is not the atlas, and iconFailed is sticky), so the handler never re-arms itself.
- **Before E3 the block is inert.** No card is flat while AtlasV6 is "".

### Studio-only and live-safe
- **Live:**
  - `KIT_ATLAS_ON` is false because Theme.KitArt.Enabled = `KIT_ART_ENABLED and POLISH and VOXEL3D`, and `KIT_ART_ENABLED = IS_STUDIO` (Theme.luau:25, :710).
  - So Atlas stays `ATLAS_V5`, `V6Only = {}`, and Rects gains nothing.
  - UIKit's new `IconRects.V6Only[rectKey]` is nil for every key, so showIcon takes today's branches exactly.
  - Wardrobe is required only `if Theme.Wardrobe.Enabled` (MetaUI.luau:67-69), which is IS_STUDIO.
- **Who reads AtlasV6 ~= "":** only Wardrobe.flatCard and the Studio harnesses (GearHarness, KitArtHarness). CutsceneProbe, WardrobeProbe and KitProbe load only under `Config.IsStudio` (MetaUI.luau:2736, :2762, :2776).
- **A publish at any point of the apply order ships no live change.** The one ordering hazard is below: UIKit must not land before IconRects.

## REMOTES:
- None (no remote, handler or fire added or changed)

## INTERFACE CONTRACT: (mode B)
- N/A
- New read-only field `IconRects.V6Only: { [string]: { number } }`.
  - It equals KIT_CELLS while v6 is the atlas, and is empty otherwise.
  - Writer: IconRects at module load. Reader: UIKit showIcon.
- `IconRects.AtlasV6` is now the id instead of "". Readers: Wardrobe.flatCard, GearHarness C125, KitArtHarness c114Kit, CutsceneProbe.

## INSTANCES CREATED:
- None

## ASSETS USED:
- rbxassetid://111383700155179: atlas-v6 (art/icons/atlas-v6.png, file sha1 9d4b208b...). Set as `IconRects.ATLAS_V6` (IconRects.luau:26).
  - It is already recorded in art/kit/wear/uploaded-wear.json `IconAtlasV6` and in content/assets.json `verified`. The gate preview's C3 is clean, and the C3 control proves the gate sees the id.
  - No new entry is needed.

SCHEMA MODULE: N/A (no saved-data change; the schema-guard preview reads version 3, hash ac396a5502ad4479, unchanged)

## FIXES APPLIED: (prepared, not applied)
- **E3 wiring** (decision 17): ATLAS_V6 and the 34 KIT_CELLS rows in IconRects.
  - VERIFIED (offline): the edit list replays to new/ exactly; `calc/cells.py` PASS.
- **R2-S10-V6FAIL** [LOW] (luau-reviewer-s10-a5-server.md #2; luau-scripter-s10-flatcards-prep.md #3): the gated `V6Only` in IconRects, and the UIKit failure test reads it.
  - VERIFIED (offline): both replays match; the expression is the reviewer's.
- **R2-S10-FLATCARDHOOK** [LOW] (luau-reviewer-s10-flatcards-prep.md #1 and #2): mountIcon as in #2's block, plus the Lock step explained above.
  - VERIFIED (offline): the replay matches. The flat and failure paths are proved by reading, not in play.

## Checks whose expectation moves now that the cells exist

| Check | What it reads | Today (ATLAS_V6 "") | After this set (Studio) | Edit? |
|---|---|---|---|---|
| C52 (CutsceneProbe runC52 :651-752 → MetaHarness CHECKS.C52 :3185-3216) | Rects census of every key; the 31 V4Only keys through the real SetIcon; v3Live | FAIL: noCell 34 (exactly the 34 rows), missing 8 (the Kit titles); B3b: keys 165, mesh 106, cube 16, head 20, rig 8, atlas 7 | **PASS expected:** noCell [] and missing []. The atlas count goes 7 → 15 (the 8 titles now count as atlas). v4Only 31, onAtlas 31, v3Live 0, and `atlas` = rbxassetid://111383700155179. The other counts stay as at B3b if the census is still 165 keys | no: KIT_CELLS reaches Rects through V6Only, and MetaHarness already demands noCell 0 and missing 0 |
| C125 Cards (GearHarness :669-689) | `wantAtlas`, the client's atlas evidence, low-end Class_ images and offsets | wantAtlas = AtlasV5 | wantAtlas = AtlasV6 on both sides (the server's IconRects is v6 in Studio too). v6 keeps the Class_ cells byte for byte (art byte proof), so **9/9 expected** | no: written in A4 |
| CutsceneProbe atlas readings: C125 evidence `{atlas, v4, v5, v6}` (:1838-1843), runC52 `atlas`, runC114Gear `atlas`, `atlasV5` (:1924-1925) | IconRects ids | v6 "" | v6 is the id, and atlas = v6. runC114Gear runs with Polish off, where KitArt is off, so it still reads v4 | no |
| c114Kit (KitArtHarness :1462-1467) | atlas "unset" / "v6" / "not v6" | "unset" | Switch-off boot: "not v6", a pass. Switch-on control: "v6", so "atlas v6 in use" joins its on-state fails, as designed | no |
| c114Gear (GearHarness :1443) | "atlas v5 in use" with Polish off | unchanged | unchanged (Polish off turns KitArt off) | no |
| C152 Cards (WardrobeProbe c152Cards :2186-2225) | Icon3D.Mount on its own hosts in ScreenGui C152Cards; no SetIcon | unchanged | unchanged | no |
| Flat-card D3 reading (reviewer Q5) | viewports per room card | not written | **Not added as a mark.** It needs room driving, a worn hat, the `_SetFlatCards(false)` control with a guarded reset, and WearMarks 10 → 11, so it is not trivial. Instead, `calc/flat-reading.client.luau` is a hand-run read-only Client chunk with no require and no writes (StyLua and Selene clean) | no mark |
| C133, 13 marks (WardrobeHarness and WardrobeProbe) | the clone, tray, Locker_Equip, State text, Locks | flat rule inert | the flat rule is live for the first time. No mark reads a card viewport or Image (flat-cards prep, reviewer Q5) | no; re-run as regression |
| C150 8/8 and C151 (KitProbe) | card names, `Icon.Lock` on screen; Icon, Icon2 and Icon3 images reported | unchanged | The Lock is unchanged: showLock runs after mountIcon, and the new handler keeps it on failure. C151's *reported* Icon2/Icon3 may now name the v6 id. They are not judged | no; re-run as regression |
| C53, C130 WearOnly, C101, TrainingProbe reopen | Icon3D mounts under RoomOff | unchanged | unchanged. Icon3D mounts by model, never by cell (BindTree and refreshGrid, Icon3D.luau:680-720). In C130's KitAssets-off state the atlas stays v6 (decision 17 keys it on Theme.KitArt), and no reading depends on that | no |
| MetaHarness V4_ONLY_CELLS = 31 | IconRects.V4Only | 31 | 31 (V6Only is a separate table, as A4-3 D3 decided) | no |
| Test 7 scene 1 (WearHarness t152Load Room) | Client GraphicsTexture peak | about 160 MB | The R2-S10-ROOMTEX re-measure, now that cards can go flat. Flat-cards prep estimate: 123-126 MB when browsing, 146-151 MB on the try-all driver | procedure |

## Checks to run in play after applying, in order

0. **Edit, before play:**
   - the read-back hashes (How to apply);
   - get_console_output;
   - Script Analysis (strict) on IconRects, UIKit and Wardrobe;
   - re-mirror and mirror-gate, expecting PASS with C3 clean.
1. **The session:** Aiden's word that no game is open and the display is awake. Then check get_studio_state is Edit and DevPlayLock is nil (decision 23).
2. **C52 first.** It is the cheapest proof that atlas-v6 is in use and the 34 cells exist (expectations in the table).
   - **Stop and look** if `v3Live > 0` or `onAtlas < 31` after a few seconds. That is the sign that atlas-v6 failed to load on the client, and every later reading would be moot.
3. **Test 7 scene 1, the R2-S10-ROOMTEX re-measure**, inside `t152Begin` … `t152End`:
   - the t152Load Room procedure, and a chips-only visit;
   - each with `_SetFlatCards(nil)` and `_SetFlatCards(false)`.
   - Then t152End (snapshot restored).
   - It runs first among the room checks because decision 22 runs C133, C130 and C125 only after t152End.
4. **C125, 9/9:** wantAtlas follows v6, and the low-end Class_ cards sit on v6.
5. **C133, 13/13:** wear Beanie and Cape first (R2-2a-PARITYCTL). This is the room with flat cards live, plus the new mountIcon.
6. **C150 8/8, then C151.** The room card Locks with flat cards.
7. **Optional, by hand: the flat reading.**
   - Room open on the Head chip with a hat worn. Run `calc/flat-reading.client.luau` (Client).
   - Expect `viewports` = 1 (the worn or selected card), `flat` = `kitCards` − 1, and `notFlat` [].
   - Tap another hat and read again: the one viewport moves.
   - On the Outfit chip with nothing worn, tried or selected: `viewports` 0.
8. **Optional regression under RoomOff:** C53, C130 (both switch states), C101, TrainingProbe reopen. Their expectations are unchanged.
9. **Stop play, then the save ask** (the MCP cannot save).

No play reading can force an atlas failure without a code change, so the V6Only branch and the `Once` re-mount stay proved by reading only. See Not confirmed.

## The tool change (make_atlas.py, art report ISSUES #1)

The 14-line change (commit b6e6c76b: +10/−4) does three things:
- it adds `OUTFIT_BUST`;
- it drops the leg meshes in main_wear's outfit branch;
- it changes the docstring and the outfit `source` text from "head to feet" to "bust".

It does not touch cell placement ("the new cells take the free cells after v5's last used one").

**This set reads two things from the art, and neither moved:**
1. **The asset id.** The uploaded image is the post-change file: atlas-v6.png sha1 9d4b208bafca9061d858a65d061b5f790e740c2d = uploaded-wear.json `fileSha1`, read back equal by the Game Master.
2. **The 34 cell places.** icons-v6.json against reports/v1/art-session-s10-icons-v6-test.json (the pre-change table):
   - 188 of 188 keys;
   - 0 position differences and 0 other-field differences;
   - only the 8 `Cos_Outfit_*` `source` strings differ, and no Luau reads `source`.

The bust pixels are art, judged by the art session's proof sheet. The diff itself is still the reviewer's to read (art ISSUES #1).

## How to apply (after review; Aiden publishes on sight)

**Order: IconRects, then UIKit, then Wardrobe.** One `multi_edit` per script, `datamodel_type` "Edit", with the edits in the order given (`edits/*.json`).

| Step | Read-back bytes / djb2 / lines | Last line |
|---|---|---|
| 1. IconRects (`edits/IconRects.json`) | 9323 / 3977026944 / 256 | `return IconRects` |
| 2. UIKit (`edits/UIKit.json`) | 89433 / 1699255379 / 2991 | `return UIKit` |
| 3. Wardrobe (`edits/Wardrobe.json`) | 59533 / 2358489954 / 2068 | `return Wardrobe` |

**Publish-safe at every step:**
- **After 1 alone:**
  - Live: Atlas v5, `V6Only = {}`, no new Rects.
  - Studio: atlas-v6 and the 34 cells. The flat rule (already applied) turns on, and UIKit still has today's failure branch: a failed v6 would draw AtlasV3 at v6 offsets (pre-existing, Studio only).
- **UIKit must not land before IconRects reads back at its final hash.** UIKit indexes `IconRects.V6Only`. Without that field, a live client whose atlas-v5 fails on a non-V4Only key would index nil inside showIcon. Only edit 4 adds the field.
- **After 2:** live is unchanged (`V6Only[rectKey]` is nil). Studio has the V6Only failure branch.
- **Wardrobe:** Studio-only module. It is order-free against UIKit; it is listed last only so that the failure path it guards exists first.
- **Apply all three in one sitting before any play,** because step 1 already changes the room in Studio.
- **If any read-back differs, stop.** Re-hash against `summary.json` and re-apply that script's list from orig/ (or restore it from orig/), never a later one.

**Then:**
- re-mirror and run mirror-gate;
- read Script Analysis on the three files;
- run the play checks above.

## VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was written to Studio (prepare-only). Instead:
  - the 3 lists replay to new/ byte for byte (`calc/replay.mjs`, Node, independent of the Python builder);
  - line 1 is `--!strict`, LF only, and each last line is `return <Module>`.
- [x] Remote cross-reference: no remote touched (R1 n/a)
- [x] Purchase-finished handlers are UI-only (R2); no purchase code touched; ProcessReceipt assignments in place: 1 (unchanged; ReceiptService, not touched)
- [x] Every handler: none added or changed (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 3, unchanged in the schema-guard preview
- [x] No magic numbers outside config: the id and the 34 places are IconRects data rows, the same form as V4_ONLY. No loadstring (E3), no permission flag (E2)
- [x] Instances proved: none created. Studio state proved read-only:
  - 146 of 146 Sources equal the manifest at 02:35 UTC;
  - 12 Sources (the 3 targets and 9 modules this prep reasons about) re-hashed at 02:45 UTC, unchanged;
  - the WardrobeCard template's `Icon.Lock` was read.
- [ ] get_console_output: not run (nothing was written to Studio).
  - StyLua 2.5.2 `--check` is clean on all 3 new files with the game's stylua.toml.
  - Selene 0.29.0 gives 0 findings; its planted control gives 1 error and 1 warning, so the linter is live.
  - mirror-gate on a scratch copy: PASS, totals clean, the same as the base copy. The C3 control flags the id at IconRects.luau:26 when it is removed from `verified`.
  - The widest added line is 100 columns at tab width 4.
- [ ] Strict type check: not run (no luau-analyze on this machine). Types were read by hand:
  - `V6Only` infers `{ [string]: { number } }`, as V4Only does;
  - `local label: ImageLabel = icon` follows the same IsA guard the old code relied on;
  - `locked` uses Sync3D's `if lock and lock:IsA("GuiObject") then lock.Visible else false`.
  - Script Analysis must be read after apply.

## ISSUES:

#1 [LOW]: The V6Only failure branch and the flat card's failure re-mount cannot be exercised in play
- **Location:** StarterPlayer.StarterPlayerScripts.Controllers.UIKit:489-492; Controllers.Wardrobe:630-646.
- **Expected:** a play reading that a failed atlas-v6 hides the 34 keys (or keeps their Lock or model) and that flat cards re-mount.
- **Actual:**
  - Both paths need `iconFailed[atlas-v6]`, a local in UIKit set only by a real PreloadAsync failure.
  - No probe or Studio override can set it, and an execute_luau `require` gets a fresh UIKit copy, not the running one.
- **Impact:** none today. The paths are proved by reading; Studio only.
- **Fix:** none needed now. If the reviewer wants a play proof, the smallest one would be a Studio-only `UIKit._FailIcon(id)` override (decision 21's pattern). That is new scope for a later touch, and not proposed for this set.

#2 [LOW]: A future Theme.Icons row for one of the 34 keys would beat its v6 cell
- **Location:** StarterPlayer.StarterPlayerScripts.Controllers.UIKit usableIconId (:448-458).
- **Expected:** while v6 stands, its cell wins, as a V4Only key's does.
- **Actual:** usableIconId's "the atlas beats the old pixel row" rule reads V4Only only.
- **Impact:** none today: none of the 34 keys has a Theme.Icons row, an IconFallback or an IconMark (Theme.luau:185-240).
- **Fix:** none now. If such a row is ever added, extend that line with `or IconRects.V6Only[key]`.

**Not confirmed** (needs Studio play, the apply, or Script Analysis):
- C52 PASS with noCell 0, and C125 9/9 on v6;
- that every unselected kit card shows its own v6 cell and the one 3D mount follows the selection (the flat reading);
- the Test 7 scene 1 peak and rest with and without `_SetFlatCards(false)`;
- Script Analysis on the three applied files;
- which signal order the place runs (both are covered by reading).

## WAITING ON AIDEN:
- None new. The play checks need his usual word that no game is open and the display is awake, and the phase ends with his save, as decision 23 sets for every phase.

TOTAL: 3 scripts prepared, 5315 lines after the change (256 + 2991 + 2068); none applied
READY FOR REVIEW
