=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, Slice 10 (R2-S10-ROOMTEX)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-flatcards-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (R3, Test 7, decision 17) and reports/v1/game-master-s10-amendments.md
Mode: B targeted fixes (offline prepare only; nothing applied to Studio or the repo)
Task: Prepare Aiden's "flat cards, one in 3D" change for R2-S10-ROOMTEX: new Sources, multi_edit lists, check impact and the expected memory effect.

## In short

- **Nothing was applied.** Studio was used read-only: two hash checks and one chunk that read module values and instance names. No multi_edit, no Source write, no play session. The end-of-run re-hash (21:11 UTC) still equals the mirror.
- **2 scripts are prepared:**
  - **Theme** gets one row, `Theme.Wardrobe.Cards.Flat = true`.
  - **Wardrobe** gets the rule in `mountIcon`, plus a Studio-only `_SetFlatCards(on?)` override.
  - Icon3D, UIKit and IconRects are unchanged.
- **The rule:** a Head, Cape or Outfit card that is not selected keeps its atlas image and mounts no model. Only the selected card mounts.
  - It applies only while **atlas-v6 is the atlas in use** and SetIcon has put the key's own cell on the label.
  - Otherwise the card mounts exactly as today.
- **One correction to the task's premise (issue #2):** it is not true that no wear id has a cell today.
  - 12 kit card keys (the 5 live hats and 7 live capes) already have **atlas-v5** cells, drawn from the old pre-kit models.
  - Read in Studio: 12 keys with a cell, 26 without, 38 templates.
  - If the rule only asked "does the key have a cell", those 12 cards would go flat at once and show the old art. That is why the rule also requires atlas-v6.
  - **Before atlas-v6, the room behaves exactly as now**, with the switch on or off.
- **No check's numbers change before atlas-v6, and no check needs an edit in this set.** After atlas-v6, only Test 7 moves (it is the target). R2-LOCKER-CHECKS would need new room expectations if it moves checks onto the room (issue #4).
- **Memory, as an estimate (issue #1, MEDIUM):**
  - Room at rest and plain chip browsing: about **123-126 MB**, against 131-143 MB today.
  - Test 7 scene 1 as E1 drove it (every card tried on, 0.4 s apart): about **146-151 MB**, **at the cap, not clearly under it**.
  - The reason: the clone still tries on every item, so every texture still loads once, and the E1 data shows unused textures staying resident for about 6-9 s.
- **Gate preview** (mirror-gate on a scratch copy of the mirror with both files swapped in): **PASS, totals clean**, the same as the baseline copy. StyLua 2.5.2 and Selene 0.29.0 are clean on both new files.

## Files

Scratch root: `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/s10-flatcards/`
- `new/Wardrobe.luau`, `new/Theme.luau`: the full new Sources.
- `edits/Wardrobe.json` (5 edits), `edits/Theme.json` (1 edit), `edits/summary.json`: the multi_edit lists, with target path and `datamodel_type`.
- `orig/Wardrobe.luau`, `orig/Theme.luau`: the starting Sources, equal to src-mirror and to Studio.
- `calc/`:
  - `make_edits.py` builds the lists;
  - `replay.py` is the independent replay;
  - `memory.py` and `memory.txt` hold the estimate;
  - `Wardrobe.diff` and `Theme.diff`;
  - `studio-hashes-start.txt` is the start-of-run Studio hash of all 146 scripts;
  - `selene-ctl/` holds the Selene run and its planted control.
- `gate/gate-preview-new.json` and `gate/gate-preview-base.json`: Foreman reports from the scratch copies `gate/new` and `gate/base`.

**Starting point proved.** One read-only execute_luau computed bytes and djb2 for every Script, LocalScript and ModuleScript in Studio.
- 146 of 146 equal `.mirror-manifest.json` (mirrored 17:41:41 UTC, commit 758162f7), with 0 differences.
- Every mirror file on disk also equals its manifest entry (146 of 146).

| Script | bytes | djb2 |
|---|---|---|
| Controllers.Wardrobe | 56595 | 3203633868 |
| Shared.Theme | 75538 | 2277711711 |
| Shared.IconRects (read, unchanged) | 7490 | 2674319321 |
| Controllers.Icon3D (read, unchanged) | 23757 | 1733810138 |
| Controllers.UIKit (read, unchanged) | 89360 | 1852084121 |
| Controllers.MetaUI (read, unchanged) | 94617 | 317919905 |

**Each edit list was checked offline** (`calc/replay.py`, independent of the builder):
- applied in order to the original, with each `old_string` occurring exactly once at its turn;
- the result equals `new/` byte for byte;
- line 1 is `--!strict`, LF only, no CR.

## SCRIPTS CREATED:
- None

## SCRIPTS MODIFIED: (prepared, NOT applied; line counts follow the manifest's convention)
- ReplicatedStorage.Shared.Theme (ModuleScript, 2070 -> 2075 lines; 75538 -> 75876 bytes; djb2 2277711711 -> 2136451213) [surgical, 1 edit]
  - Adds `Flat = true` as the last row of `Theme.Wardrobe.Cards`, with a 4-line comment naming R2-S10-ROOMTEX and Aiden's decision. Its only reader is Controllers.Wardrobe.
  - Theme is deep-frozen, so the Studio override lives in Wardrobe (decision 21's pattern).
  - Nothing iterates Cards: WardrobeRules.ValidateRows and world/47v do not read it, and world/48 E2's switch lines are untouched.
- StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript, 2013 -> 2050 lines; 56595 -> 58575 bytes; djb2 3203633868 -> 767242592) [surgical, 5 edits]
  1. Header: a 4-line "Cards (R2-S10-ROOMTEX)" paragraph and an "Also Studio only: _SetFlatCards(on?)" line. The existing "Studio only:" line is unchanged.
  2. `local IconRects = require(Shared:WaitForChild("IconRects"))`, in alphabetical place.
  3. `local flatOverride: boolean? = nil`, beside the other Studio-only state (`sourceRule`).
  4. New `flatCard(icon, key)` (line 604), called by `mountIcon` (line 615). See "The rule" below.
  5. `Wardrobe._SetFlatCards(on: boolean?)` (line 1980), after `_SetSourceRule`. It does `assert(Config.IsStudio, ...)`, sets the override (nil goes back to the Theme row) and calls `render()`, as `_SetSourceRule` does.
  - Five edits break the house "3+ edits means rewrite" rule. I used a list anyway, for two reasons:
    - the replay proves it byte for byte;
    - a whole-Source rewrite of 58.6 KB would need chunking past the ~48 KB transport.
  - CharacterSkin (7 edits) and AnimationPlayer (4) went in the same way in OUTFITGAP.

### The rule (new Wardrobe lines 598-629)

```lua
local function flatCard(icon: ImageLabel, key: string): boolean
	local on = if flatOverride ~= nil then flatOverride else CARDS.Flat
	local rect = IconRects.Rects[key]
	return on
		and IconRects.AtlasV6 ~= ""
		and IconRects.Atlas == IconRects.AtlasV6
		and rect ~= nil
		and icon.Image == IconRects.Atlas
		and icon.ImageRectOffset == Vector2.new(rect[1], rect[2])
end
...
	Icon3D.Release(icon)
	UIKit.SetIcon(icon, key)
	if
		KIT_SLOTS[row.Slot]
		and Wear.Template(row.Id)
		and (isSelected or not flatCard(icon, key))
	then
		Icon3D.Mount(icon, key, { Static = not isSelected, Priority = isSelected, NoHover = true })
	end
```

- **The cell query is reused, not invented.**
  - `IconRects.Rects[key]` is C52's noCell query (CutsceneProbe:726) and UIKit's (UIKit:487).
  - The label test is C52's own onAtlas reading: Image == IconRects.Atlas and ImageRectOffset == the rect (CutsceneProbe:707-711).
  - The atlas test is GearHarness C125's `wantAtlas` idiom: `IconRects.AtlasV6 ~= "" and IconRects.Atlas == IconRects.AtlasV6`.
- **The label test does real work.** It is false for a key that SetIcon drew from a Theme.Icons row or from an IconFallback's cell, and for an atlas UIKit already knows failed (it draws AtlasV3 then). All three mount.
- **Switch false, or no atlas-v6:** `flatCard` returns false, so the condition is today's `KIT_SLOTS[row.Slot] and Wear.Template(row.Id)`.
  - Same calls, same order, same arguments.
  - `flatCard` only reads two tables and two label properties, with no side effects.
  - Wear.Template is still called exactly when it was.
- **Selection moves:** every path that changes the selection calls `render()`, which calls `renderCards`:
  - `onCard`, a tray chip, `backToMine`, `setChip`, `setGroup` and `HideOffer`;
  - renderCards runs `Icon3D.ReleaseTree(grid)`, destroys every `ItemCard_`, and rebuilds through `mountIcon`.
  - So the old card's mount is released and its model destroyed, and the new selection mounts.
  - `Wardrobe.Sync3D` re-runs `mountIcon` per card, and mountIcon calls `Icon3D.Release(icon)` first, which restores ImageTransparency.
  - Chip or tab change and room close (`clearRoomGui`) still call `ReleaseTree(grid)`, unchanged.
- **Unchanged paths:**
  - the room character: WardrobeStage try-on and the clone are untouched;
  - low-end devices (Icon3D's atlasOnly) and FlatHostParents;
  - the Lock (showLock), card State text, borders and the order of cards.

### Studio-only and live-safe
- MetaUI requires Controllers.Wardrobe only `if Theme.Wardrobe.Enabled` (MetaUI.luau:67-69). Theme.Wardrobe.Enabled is `WARDROBE_ENABLED and KIT_ART_ENABLED and ...`, and both of those are `IS_STUDIO` (Theme.luau:25, 28). No other non-probe file requires it.
- The flat path also needs `IconRects.Atlas == IconRects.AtlasV6 ~= ""`. That holds only while `Theme.KitArt.Enabled` (IS_STUDIO) and ATLAS_V6 is set (IconRects.luau:66-73).
- Read in Studio: KitArt true, Wardrobe true, Atlas = AtlasV5 rbxassetid://131432723560294, AtlasV6 "", so the rule is off today.
- A publish ships the inert Theme row and a Wardrobe module that no live client requires: **no live change**.

## REMOTES:
- None (no remote, handler or fire added or changed)

## INTERFACE CONTRACT: (mode B)
- N/A
- Config key: `Theme.Wardrobe.Cards.Flat = true`. Controllers.Wardrobe is its only reader.
- Studio override: `Controllers.Wardrobe._SetFlatCards(on: boolean?)`. nil goes back to the Theme row, and the open room re-renders at once.

## INSTANCES CREATED:
- None

## ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved-data change; the schema-guard preview shows version 3, hash ac396a5502ad4479, as the baseline)

## FIXES APPLIED: (prepared, not applied)
- #1 [HIGH] R2-S10-ROOMTEX: ReplicatedStorage.Shared.Theme and StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe, as above.
  - VERIFIED (offline): both edit lists replay to the new Sources exactly.
  - Studio shows the rule is off today: AtlasV6 "" and Atlas = v5. Of the 38 kit card keys with templates, the 12 with a cell are all v5 cells.
  - The flat path itself cannot run before atlas-v6. It was proved by reading the code, not in play.

## Checks that read card mounts or card images (task item: checks)

What each check sees before atlas-v6 ("Before"), after atlas-v6 lands ("After v6"), and whether it needs an edit in this set.

| Check | What it reads | Before | After v6 | Edit now? |
|---|---|---|---|---|
| C152 Cards (WardrobeProbe c152Cards) | `Icon3D.Mount` on scratch hosts in its own ScreenGui `C152Cards`: the Starfall back and the Stargazer corners | unchanged; it never goes through Wardrobe | unchanged; the rule is in Wardrobe.mountIcon, not Icon3D | no |
| C125 Cards, `wantAtlas` (GearHarness:670) | class cards and the low-end Class_ images on the atlas in use | unchanged | wantAtlas becomes AtlasV6 through its existing code (decision 17); not from this change | no |
| C133, 13 marks (WardrobeHarness + WardrobeProbe) | the clone, tray, Locker_Equip fires, ring plays, card State text and Locks, the shots | unchanged; no mark reads a card's viewport or Image. The KitOnly control renames Head_Beanie, so with no template no mount happens either way | unchanged: the clone still wears every try-on, State text and Locks are the same, and a flat card's Icon is Visible | no |
| C53, "LockerPanel live 6 moving 6 rigs 1" (CutsceneProbe runC53, MetaHarness C53) | Icon3D.Debug() while each panel is open | unchanged; it runs under RoomOff (today's Locker; architecture-wardrobe.md, Existing System Interactions) | unchanged under RoomOff. In the room (R2-LOCKER-CHECKS) a kit chip reads live and moving ≤ 1. The default Skin chip already reads 0 ("mounted nothing") with the room on today | no; issue #4 |
| C101, leaks and idle cost (TrainingProbe runC101 and runC101Idle) | `Icon3D.Debug().live` before and after cycles; frame times in the idle hub | unchanged (RoomOff; closing releases everything either way) | unchanged; fewer mounts while open, 0 after close in both states | no |
| TrainingProbe UI-motion reopen (`iconsAfterReopen ~= 0`) | Icon3D live after a Locker reopen | unchanged (RoomOff) | unchanged under RoomOff. In the room the Skin chip is 0 already today | no; issue #4 |
| C130 WearOnly (CutsceneProbe c130Wear; KitArtHarness:1073 needs mounted > 0 and kitKeyed == mounted) | `ItemCard_Cape_*` with an Icon3D viewport under LockerPanel | unchanged (RoomOff, today's ItemGrid; "mounted 7, kitKeyed 7") | unchanged under RoomOff. In the room it would read mounted ≤ 1, and 0 unless a cape is selected or worn | no; issue #4 |
| C150 and C151 (KitProbe chipCards, chipRows, bundleReading) | card names, ProductOnly ownership, `Icon.Lock` on screen | unchanged | unchanged; flat Icons are Visible and the Lock is set after mountIcon | no |
| C52 (CutsceneProbe runC52) | `Icon3D.KindOf` and `IconRects.Rects` census | unchanged; noCell 34 | noCell 0 from KIT_CELLS (decision 17); not from this change | no |
| CutsceneProbe "Counts", WorldProbe panel list, MetaHarness `rigsOpen` | Icon3D.Debug and preview rigs per panel | unchanged (RoomOff) | unchanged | no |
| Test 7 scene 1 (roblox-playtester; WearHarness t152Load Room) | Client GraphicsTexture peak | unchanged: about 160.3 (nothing is flat before v6) | the target; see the estimate below | no (procedure) |

**Why no check must change in this set:**
- Before atlas-v6 the rule cannot hold, so every card mounts exactly as today, and every reading above is unchanged.
- After atlas-v6, the only checks whose numbers move are the ones that would read the room's mounts. Today all of them run under RoomOff by design.

**Proposed for D3, not written now** (it cannot pass before v6, and it would change C152's "WearMarks 10 of 10"): a flat reading in C152 Cards.
- Open the room on the Head chip with a worn hat.
- Expect `Icon3D.Debug().live == 1`, and every unselected kit card's Icon with Image == IconRects.Atlas, the offset equal to its rect, and no `Icon3D` viewport child.
- Control: `Wardrobe._SetFlatCards(false)` gives live equal to the number of kit cards with templates.

## Expected memory effect (an estimate; only the re-measure after atlas-v6 decides)

**Inputs:**
- Test 7 scene 1, E1: hub 118.54; first-pass peak 160.29; open at rest 142.88; second pass 142.88 -> 151.07 -> 142.83; room closed 125.50 MB.
- The spec's sizes: 30 × ~1.4 MB and 8 × ~5.6 MB.
  - Measured on the item PNGs: 16 hats and 14 capes at 512 px, 8 outfits at 1024 px.
  - So 1.398 MB and 5.592 MB, which is RGBA8 with a full mip chain.
  - That gives 86.7 MB for all 38 and 83.9 MB for the 36 shown.
  - Per chip: Head 15 → 21.0, Cape 13 → 18.2, Outfit 8 → 44.7 MB.

**Model (`calc/memory.py`):** measured = hub + B + s × (spec MB of wear textures resident).
- Fitted from the E1 first pass, assuming:
  - at the peak, all 36 shown textures were resident (the driver went Head, then Cape, then Outfit, at TRY_WAIT 0.4 s);
  - 5 s later only the 8 outfit cards of the Outfit chip were resident.
- Result: **s = 0.445** measured MB per spec MB (the GPU holds less than the RGBA-with-mips figure), and **B = 4.44 MB** for the room itself.
- Check against the second pass, which the fit did not use: predicted 152.2, measured 151.07.
- From the E1 timings, an unused texture stays resident for about 5.6-8.6 s:
  - the hats were still resident in the Outfit phase;
  - the capes were gone 5 s after the pass.

| Room state | Today | Flat cards (after atlas-v6; one selected item; 123.0 with none selected) |
|---|---|---|
| Open at rest or browsing, Head chip | 132.3 | 123.6 |
| Cape chip | 131.1 | 123.6 |
| Outfit chip | 142.9 (measured 142.88) | 125.5 (E1's rest had no outfit selected after TrayRemove, so 123.0) |
| Test 7 scene 1 as E1 drove it (all 36 tried on, 0.4 s apart), textures resident 2 s / 5 s / 5.6 s / 7 s / 9 s after last use | 151.0 / 151.0 / 151.0 / 160.3 / 160.3 | 135.4 / 145.4 / 146.0 / 148.5 / 151.0 |
| The same, if textures stayed for the whole pass | 160.3 | 160.3 |

- **Raw spec arithmetic, as asked:**
  - Today's card term is up to 86.7 MB (spec R3, every card mounted), or 44.7 MB on the worst chip.
  - With flat cards it is at most one outfit, 5.6 MB, plus the clone's other two slots, 2.8 MB: 8.4 MB in spec units.
  - At s = 0.445 that is ≤ 3.7 MB measured.
- **Reading:**
  - Flat cards remove the per-chip burst: up to 17.4 MB on the Outfit chip, 7.5-8.7 on Head and Cape.
  - With the E1 driver, the peak comes from the clone, which tries on all 36 items in about 16 s inside a 6-9 s residency window. The prediction is 146-151 MB.
  - That is **inside the cap's margin of error, not clearly under 150** (issue #1).
- **atlas-v6's size:** decision 17 gives no dimensions. It says v6 = v5 byte for byte except 46 cells, so v6 has atlas-v5's size.
  - **1024 × 1024 px, RGBA8** (PNG colour type 6).
  - atlas-v5.png is 548,880 bytes on disk, and 4.19 MB decoded (5.59 MB with mips).
  - It has 256 cells of 64 px: 154 used, 188 after.
  - v6 replaces v5 as IconRects.Atlas on every surface while KitArt is on, so the expected change is +0. If any label kept v5 resident, it would be +4.2 MB.

## How to apply (after review; Aiden publishes on sight)

**Order:** Theme (`edits/Theme.json`), then Wardrobe (`edits/Wardrobe.json`). One `multi_edit` per script, `datamodel_type` "Edit", with the edits in the order given.

**Either order is fail-safe at runtime:**
- with no Theme row, `CARDS.Flat` is nil, so the card mounts;
- applying Theme first only keeps Script Analysis from flagging an unknown key.

**Read-back after each write:** bytes and djb2 must equal the values above, line 1 must be `--!strict`, and the last 10 lines must end `return Wardrobe` / `return Theme`.

**Then:**
- Re-mirror and run mirror-gate.
- Read Script Analysis on Wardrobe (strict types were not checkable offline).
- After atlas-v6 lands (D3/E3), re-run Test 7 scene 1 in two ways:
  - the t152Load Room procedure, and a chips-only visit;
  - each with `_SetFlatCards(nil)` and `_SetFlatCards(false)`, for the A/B.

## VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was written to Studio (prepare-only). Instead:
  - the edit lists replay to the new Sources byte for byte (`calc/replay.py`);
  - line counts were computed (2050 and 2075);
  - line 1 is `--!strict` in both new Sources, with LF only.
- [x] Remote cross-reference: no remote touched (R1 n/a)
- [x] Purchase-finished handlers are UI-only (R2); no purchase code touched; ProcessReceipt assignments in place: 1 (unchanged; not touched)
- [x] Every handler: none added or changed (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 3, unchanged in the schema-guard preview
- [x] No magic numbers: the switch is `Theme.Wardrobe.Cards.Flat`; the atlas, rect and cell values come from IconRects. No loadstring (E3), no permission flag (E2)
- [x] Instances proved: none created. Studio state proved read-only:
  - all 146 Sources equal the manifest at the start;
  - 10 Sources (the two targets plus every module this prep reasons about) re-hashed at 21:11 UTC, unchanged.
- [ ] get_console_output: not run (nothing was written to Studio).
  - StyLua 2.5.2 `--check` is clean on both new files with the game's stylua.toml.
  - Selene 0.29.0 gives 0 findings. A planted control (an unused local reading an undefined global) was flagged, so the linter is live.
  - mirror-gate on a scratch copy: PASS, totals clean, the same as the base copy.
  - No added line exceeds 100 columns.
- [ ] Strict type check: not run. This machine has no luau-analyze. Every expression's type was read by hand: `on` is boolean, `rect` is `{ number }` and guarded, the Vector2 comparison is valid. Script Analysis must be read after apply.

## ISSUES:

#1 [MEDIUM]: Flat cards may not bring Test 7 scene 1 under 150 MB as E1 drives it
- **Location:** Test 7 scene 1 (WearHarness t152Load Room: every chip, and `_Act("Card", id)` through every card; E1 used C133KitOnly at TRY_WAIT 0.4 s); Controllers.WardrobeStage try-on.
- **Expected:** peak ≤ 150 MB.
- **Actual (estimate):**
  - at rest and when browsing chips, 123-126 MB (today 131-143);
  - with every card tried on at 0.4 s, about 146-151 MB.
- **Why:** the clone still wears every item it tries on (Aiden's decision keeps that), so a try-everything pass still loads all 36 textures once. E1's timings show an unused texture staying resident for about 6-9 s, and the pass takes about 16 s.
- **Impact:** the R2-S10-ROOMTEX re-measure after atlas-v6 may still read 146-151 MB on the peak.
- **Fix:** Game Master and roblox-architect, after the re-measure:
  - if the peak is still over 150, the remaining lever is texture size. The outfits are 1024 px, 4× a hat; at 512 px the outfit phase falls by about 15 MB measured. That is an art change, so architect and Aiden;
  - or a judgement on how fast the driver may try cards on.
  - No code change here can lower it without touching the clone's try-on.

#2 [LOW]: The task's premise "today every wear id has no cell" holds only for atlas-v6 cells
- **Location:** ReplicatedStorage.Shared.IconRects.Rects (v5): Cos_Head_PumpkinHat, Beanie, KnightHelm, Crown, FlameHalo; Cos_Cape_Red, Autumn, Knight, Emerald, Phoenix, Starfall, Starter (V4Only).
- **Expected:** no kit card key has a cell before atlas-v6.
- **Actual:** 12 of the 38 have v5 cells, drawn from the pre-kit voxel models (read in Studio).
- **Impact:** with a bare "has a cell" rule, those 12 cards would go flat as soon as the change is applied in Studio, and show the old art.
- **Fix:** luau-scripter, done in this set. The rule also requires `IconRects.Atlas == IconRects.AtlasV6 ~= ""`.

#3 [LOW]: If atlas-v6 fails to load, its v6-only cells fall to the v3 atlas at v6 offsets
- **Location:** StarterPlayer.StarterPlayerScripts.Controllers.UIKit showIcon (UIKit.luau:487-504); ReplicatedStorage.Shared.IconRects (KIT_CELLS has no `V4Only`-style list).
- **Expected:** a failed atlas leaves a v6-only key hidden, or on its row.
- **Actual:** the key draws `AtlasV3` at its v6 offset. This is pre-existing for every v6-only surface (the offer sheet chips, Champion Icon2 and Icon3).
- **Impact:** with flat cards, an unselected new-wear card would show the wrong pixels until the next render. Every render after the failure mounts it again, because Image is then AtlasV3, not Atlas. Studio-only, and only after E3.
- **Fix:** luau-scripter at E3, when KIT_CELLS is filled:
  - IconRects gains `V6Only = if KIT_ATLAS_ON then KIT_CELLS else {}`;
  - UIKit's rect fallback skips `IconRects.V6Only[rectKey]` when the atlas failed, as it does for V4Only.

#4 [LOW]: R2-LOCKER-CHECKS readings need room expectations after atlas-v6
- **Location:** CutsceneProbe runC53 (LockerPanel), c130Wear (KitArtHarness:1073 `mounted > 0`), and TrainingProbe UI-motion `iconsAfterReopen`.
- **Expected:** when these move onto the room before the Release 2 publish, their expectations describe the room.
- **Actual:** today they run under RoomOff by design. In the room after v6:
  - a kit chip mounts at most 1;
  - the default Skin chip mounts 0, as it already does today with the room on.
- **Impact:** none now (Studio only). A move without new expectations would fail "mounted nothing" and "mounted > 0".
- **Fix:** roblox-architect, then luau-scripter, inside R2-LOCKER-CHECKS. Use the proposed C152 flat reading, whose control is `_SetFlatCards(false)`.

**Not confirmed** (it needs atlas-v6 and Studio play):
- that the flat path shows the right v6 cell on every unselected Head, Cape and Outfit card, and that tapping moves the 3D mount;
- the Test 7 peak and rest with and without `_SetFlatCards(false)`;
- Script Analysis (strict) on the applied Wardrobe.

## WAITING ON AIDEN:
- None. Issue #1 may become a choice for him after the re-measure (outfit texture size), but it is not a gate today.

TOTAL: 2 scripts prepared, 4125 lines after the change (2050 + 2075); none applied
READY FOR REVIEW
