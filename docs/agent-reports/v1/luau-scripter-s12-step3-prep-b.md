## Revision 2

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 Slice 12 Loot, build step 3 revision 2 (Mode B targeted fixes)
Studio: not called (offline; no Studio MCP tool used, nothing written to Studio, nothing committed)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s12-step3-prep-b.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (unchanged since revision 1)
Mode: B targeted fixes
Task: assemble review B's fixes #1-#7 (reports/v1/luau-reviewer-s12-step3-b.md, NEEDS FIXES, read whole) into new\, edits\ and the apply tables, offline and NOT applied. Review A's #1 (PolicyGate 3213 / 2879037427) was already accepted by the Game Master and is not touched.

Revision 1 is kept in scratchpad\s12-step3\rev1\ under the same relative paths. I copied with no-clobber:
- new\LootProbe.luau, new\ui-36-crate-items.luau, new\MetaUI.luau, new\LootHarness.luau
- edits\LootProbe.json, edits\MetaUI.json, edits\MetaUI.whole.json, edits\LootHarness.json
- calc-b\apply-b.json, calc-b\readback-hash-b.luau

The backups read back at revision 1's figures (LootProbe 38041 / 2674465517, ui/36 12296 / 2574713669, MetaUI 109821 / 2862248279, LootHarness 77190 / 4034641138).

rev1\ already held the Game Master's PolicyGate backup and rev1\calc-a\apply-a.json (the revision 1 table, from before the PolicyGate fix), so I left both as they were. Rewards is new this round, so revision 1 had no Rewards file to keep.

SCRIPTS CREATED:
- None new this round. LootProbe's create list was rebuilt for its new bytes: StarterPlayer.StarterPlayerScripts.Controllers.LootProbe (ModuleScript, 1070 -> 1085 lines). It carries review B #2-#5:
  - c135Index fails unless the Head page read Copy.RewardsClaimed.
  - The Sheet control counts only rows that exist.
  - The trail case never seeks the clock backwards.
  - The header no longer claims a server cross-check that the harness does not make.

SCRIPTS MODIFIED:
- StarterPlayer.StarterPlayerScripts.Controllers.Rewards (ModuleScript, 1753 -> 1765 lines) [review B #1, 2 exact-string edits, surgical]
  - New step 15.5. Bought with `workshop == true` uses the server's `currency` and `spend` and their sound. Every other Bought keeps the rotation row's values, the same expressions in every case.
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 3212 -> 3213 lines in new\; 2843 -> 3213 from the mirror) [review B #7, one hunk; the list is now 21 edits plus the whole alternate]
  - A found Index cell no longer forces ImageColor3 white. Only a missing one is set to the silhouette colour, so a CardImage keeps its tint under the ATLAS_V7 = "" rollback.
  - Live-identical: the IndexCell template's Icon is white, cells are fresh clones every render, and showIcon never writes ImageColor3.
- ServerStorage.VoxelTest.LootHarness (half A's create, ModuleScript, 2445 -> 2448 lines) [review B #2 half A side, 2 hunks]
  - t135Begin's grant adds `{ Op = "Max", Path = "IndexClaimed.Head", Value = 2 }` with the reviewer's comment, exactly as given.
  - Header line 11 now reads "...then HubGold +10,000, Gems +3,000 and IndexClaimed.Head 2; returns { ok, pools = { Wood, Gem } }". Only line 11 was changed, so it now runs to 143 columns. It is a comment: StyLua leaves it alone and Selene is clean.
- ui/36-crate-items.luau (execute_luau chunk, 367 -> 369 lines) [review B #6]
  - SeeItemsButton takes the OddsTable's own Position and Size at run time, (0.36, 0.03) / (0.62, 0.55) in Studio per the review. It now ends above the PityLine. The chunk already asserts that each OddsTable exists.

StatsService grant path (review B #2), confirmed by reading:
- LootHarness `grant(p, ops)` calls `StatsService._Test.Grant`, which calls `StatsService.Apply(p, ops, "harness")`. Apply refuses the whole batch if any op fails `validOp`.
- `validOp` for Max needs `allowed("Max", path)` and a number Value.
- FIELDS.Max lists `["IndexClaimed.*"] = true`, and `allowed` matches `^([^%.]+)%.[^%.]+$` against `head .. ".*"`, so "IndexClaimed.Head" passes. It is the same op IndexService uses (header row: Max ... IndexClaimed.<page>).
- MetaHarness's `metaGrant` (half A has not changed it) restores by writing the whole snapshot over the Studio store, then `StatsService._Test.Reset` and copying it over the live profile. So t135End puts IndexClaimed.Head back even though a Max can only raise a value.
- t135End's `keptFaults` compares against `keptOf(profile)`, taken in t135Begin before the grant, so IndexClaimed.Head is held to its pre-session value.
- No C135 mark claims the Head page: claimAnswer is called only for Season fixture pages, the control and empty fixture pages, and KillFx. The grant cannot disturb another mark.

REMOTES:
- None new. Meta_Result (RemoteEvent, server->client, Bought { offerId, workshop, currency, spend } from half A's StoreService Workshop path) is now read by Rewards.onBought. Its sender, StoreService, is unchanged. Store_Buy's callers are unchanged from revision 1: callers 55.

INTERFACE CONTRACT:
- Meta_Result Bought fields: `workshop` (boolean) is set only by StoreService's Workshop path; `currency` (string) and `spend` (number) are read by Rewards only when `workshop == true`.
- Config keys: none new.
- Authority: unchanged. The server charges and grants, and the client only shows what the server sent.

INSTANCES CREATED: (prepared only; ui/36 when run) unchanged names, as in revision 1. Only SeeItemsButton's geometry changed (#6).

ASSETS USED:
- None new (rbxassetid://74498086087950 is unchanged from revision 1).

SCHEMA MODULE: N/A (no saved-data change; IndexClaimed.* is an existing open map, and the grant is Studio-harness only and restored at t135End)

FIXES APPLIED:
- #1 [MEDIUM] Rewards (new step 15.5): new\Rewards.luau = review-s12b\proposed\Rewards.luau; orig\Rewards.luau = the mirror file. edits\Rewards.json = review B #1's two exact-string edits, made by calc-b\rewards_edits.mjs. VERIFIED:
  - cmp shows both files identical to their sources.
  - All four strings, stripped of indentation, equal the review's four code blocks.
  - Each old_string is unique in orig\, and the two edits rebuild new\ byte for byte. replay_b is equal=true.
- #2 [MEDIUM] LootProbe + LootHarness (lands as a pair): new\LootProbe.luau = proposed, and its create list was rebuilt. LootHarness was edited as given and its create list rebuilt. calc-a\apply-a.json's LootHarness row now shows after 77460 / 929736459 / 2448; the script asserts every other half A row is unchanged. VERIFIED:
  - cmp shows LootProbe identical to proposed.
  - The LootHarness replacement is present and the current text gone (checked against review B's code blocks).
  - Line 11 carries the phrase.
  - replay-a is REPLAY OK and replay_b is equal=true.
- #3, #4, #5 [LOW] LootProbe: in the proposed copy (see #2). VERIFIED: cmp identical, and the diff against revision 1 is exactly review B's replacement code.
- #6 [LOW] ui/36: new\ui-36-crate-items.luau = proposed. VERIFIED: cmp identical, and the diff is review B's replacement.
- #7 [LOW] MetaUI: edited as given in review B #7, then new\MetaUI.luau, edits\MetaUI.json, MetaUI.whole.json and apply-b.json were rebuilt. VERIFIED: the replacement is present and the current text gone; the diff against revision 1 is one hunk; replay_b shows MetaUI.json (21 edits) equal=true and MetaUI.whole.json equal=true.

REVISION 2 FILE TABLE (scratchpad\s12-step3\; bytes / djb2 / lines):
| File | Source | Bytes / djb2 / lines | cmp / proof |
|---|---|---|---|
| new\Rewards.luau | review-s12b\proposed\Rewards.luau | 50953 / 2474255021 / 1765 | cmp identical to proposed |
| orig\Rewards.luau | src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Rewards.luau | 50417 / 3295405079 / 1753 | cmp identical to mirror; equals the manifest row |
| edits\Rewards.json | review B #1's two exact strings (calc-b\rewards_edits.mjs) | 1946 / 1469109377 / 15 | blocks equal the review; replay equal=true |
| new\LootProbe.luau | review-s12b\proposed\LootProbe.luau | 39153 / 2992131798 / 1085 | cmp identical to proposed |
| edits\LootProbe.json | rebuilt (create) by make_edits_b.py | 42557 / 1131803558 / 13 | replay equal=true |
| new\ui-36-crate-items.luau | review-s12b\proposed\ui-36-crate-items.luau | 12429 / 3738265905 / 369 | cmp identical to proposed |
| new\MetaUI.luau | my edit, review B #7's replacement as given | 109933 / 278437880 / 3213 | replacement present, old gone; 1 hunk vs rev1 |
| edits\MetaUI.json | rebuilt by make_edits_b.py (21 edits) | 23047 / 3277019924 / 91 | replay equal=true |
| edits\MetaUI.whole.json | rebuilt by make_edits_b.py | 223595 / 740929344 / 11 | replay equal=true |
| new\LootHarness.luau (half A) | my edit, review B #2's half A replacement as given, plus header line 11 | 77460 / 929736459 / 2448 | replacement present, old gone; 2 hunks vs rev1 |
| edits\LootHarness.json (half A) | rebuilt (create) by calc-b\lootharness_r2.py in make_edits_a.py's format | 85198 / 501789724 / 13 | replay-a equal=true |
| calc-a\apply-a.json (half A) | LootHarness row only (after, lastLine) | 4699 / 1727971078 / 227 | other rows asserted unchanged; vs rev1 only PolicyGate (the Game Master's) and LootHarness differ |
| calc-b\apply-b.json | make_edits_b.py (Rewards at order 15.5, kept list) | 4586 / 764033838 / 205 | replay_b table=true for every row |
| calc-b\readback-hash-b.luau | my edit: MetaUI, Rewards and LootProbe after values | 3170 / 731967523 / 89 | rows equal apply-b.json; StyLua and Selene clean |
| calc-b\targets-b.json, make_edits_b.py | my edit: the Rewards row (keepEdits) | 2246 / 898806302 / 13; 6393 / 1712377987 / 160 | the rebuild left the other 7 half B lists byte-identical (sha1 before and after) |
New proof files in calc-b\ this round:
- rewards_edits.mjs, lootharness_r2.py
- replay-b-r2.txt, replay-a-r2.txt, stat-b-r2.txt
- stylua-check-r2.txt, selene-r2.txt
- gate-copy-ab-r2.txt, gate-ab-r2.txt
- edits-sha-before-r2.txt, edits-sha-after-r2.txt

APPLY TABLE (revision 2; half B, in apply order):
| # | File | Before | After | Edits |
|---|---|---|---|---|
| 10 | IconRects | 9323 / 3977026944 / 256 | 11743 / 1679581285 / 301 | 5 (unchanged) |
| 11 | UIKit | 89433 / 1699255379 / 2991 | 92022 / 463750265 / 3054 | 5 (unchanged) |
| 12 | HubShowpieces | 21541 / 2102689453 / 732 | 21751 / 3665831514 / 733 | 2 (unchanged) |
| 13 | ChestCutscene | 64969 / 79070710 / 2007 | 73616 / 957499909 / 2231 | 16 + whole (unchanged) |
| 14 | Wardrobe | 63377 / 3269679286 / 2140 | 64418 / 2778892181 / 2153 | 4 (unchanged) |
| 15 | MetaUI | 94617 / 317919905 / 2843 | 109933 / 278437880 / 3213 | 21 + whole (rev 2) |
| 15.5 | Rewards (new step) | 50417 / 3295405079 / 1753 | 50953 / 2474255021 / 1765 | 2 (rev 2) |
| 16 | ui/36-crate-items (chunk) | none | 12429 / 3738265905 / 369 | chunk (rev 2) |
| 17 | LootProbe (create) | none | 39153 / 2992131798 / 1085 | 1 (rev 2) |
| 18 | WorldProbe | 89454 / 3222612816 / 2699 | 91180 / 1739782054 / 2741 | 5 (unchanged) |
Half A item 19, LootHarness (create): none -> 77460 / 929736459 / 2448, 1 edit (rev 2). All other half A rows are as the Game Master left them; PolicyGate is 3213 / 2879037427.

Apply edges for this round:
- 15.5 Rewards has no hard edge. It requires no new module and reads only Meta_Result Bought's `workshop`, `currency` and `spend`, which half A's StoreService (6) sends only with Theme.KitArt on. Live never sends `workshop`, so every branch gives today's values.
  - Before 15.5 is applied, a Studio Workshop buy shows the rotation row's values or none, which is the bug being fixed. Applying it later is harmless. After MetaUI (15) is suggested, not required.
  - Every prefix that includes 15.5 is publish-safe.
- 15 MetaUI's #7 changes no edge: it still needs 3 LootRules, as in revision 1.
- 16 ui/36: soft, as before. It reads each card's OddsTable at run time and asserts it exists.
- 17 LootProbe and 19 LootHarness are a pair for C135 mark 8: Studio only, and the probe passes C135Index only once 19 grants IndexClaimed.Head. This is not a publish edge: both are Studio-only and loaded only under Config.IsStudio.
- Revision 1's hard edges stand: 1 before 13, 3 before 15, 10 before 11.

VERIFICATION: (offline proofs only. NOTHING WAS APPLIED: no Studio call, no Studio write, no commit.)
- [x] Every list rebuilds new\ byte for byte.
  - calc-b\replay_b.mjs over all 10 half B lists, Rewards included: `REPLAY OK: every half-B list rebuilds new/ byte for byte`. ChestCutscene.whole and MetaUI.whole are equal=true. --!strict is on line 1, there is no CR, and every last line is correct.
  - calc-a\replay-a.mjs: `REPLAY OK: every list rebuilds new/ byte for byte`, LootHarness 77460 / 929736459 among them.
- [x] The proposed copies are accepted by byte comparison: cmp is identical for Rewards, LootProbe and ui/36, and orig\Rewards is identical to the mirror and its manifest row.
- [x] StyLua --check is exit 0 and Selene reports 0 errors, 0 warnings and 0 parse errors on the five changed files (Rewards, LootProbe, ui-36-crate-items, MetaUI, LootHarness) with the voxelwars tomls. The read-back chunk is clean too.
- [x] Mirror-gate, both halves (calc-b\gate_copy_b.mjs ab, now with Rewards from apply-b.json and LootHarness and PolicyGate from half A's new\), then `node T-Interactive/pipeline/foreman.mjs mirror-gate <copy>`: MIRROR GATE PASSED, 155 scripts.
  - remote-audit 0 (handlers 28, callers 55), exploit-lint 0, content-lint 0, schema-guard 0 (v3), selene 0, stylua 0. Blocking: 0. Output in calc-b\gate-ab-r2.txt.
  - The gate ran on a scratch copy and wrote nothing in the repo.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments: 1, unchanged. Rewards' Bought moment runs on a Meta_Result, not a purchase-finished signal, and grants nothing.
- [x] No new handler (E5, R3). DataStore writes (E4): none in half B. The LootHarness grant is a harness Apply op in Studio. SCHEMA_VERSION = 3.
- [x] No magic numbers outside config; no loadstring; no permission flag set false.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not run: offline, no Studio.
- [ ] get_console_output clean
  Not run: offline, no Studio.
- I wrote no summary.json; the Game Master re-assembles it, with step 15.5 added and steps 15, 16, 17 and 19 at their revision 2 bytes.

ISSUES:
- None new. Revision 1's #2 and #3 are fixed (review B #6 and #7). Revision 1's #1, the shared-folder copy, was repaired and its Theme confirmed by review B (86032 / 3772120740).

WAITING ON AIDEN:
- None new (asks 73 session and 74 save stand).

TOTAL: 9 scripts in half B (7 modified, 1 new, plus Rewards modified), 17,276 script lines after (554,769 bytes), plus the 369-line ui/36 chunk; 61 multi_edit edits. Half A's LootHarness was also touched for #2.
READY FOR REVIEW

## Revision 1 (unchanged below)

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, build step 3, half B (client, UI, probes): PREP ONLY, offline, NOT applied
Studio: not called (prepared from the mirror; no Studio MCP tool was used and nothing was written to Studio)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s12-step3-prep-b.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (read whole)
Mode: E cross-cutting (half B of the Slice 12 build, items 10-18), prepared offline as sources and multi_edit lists
Task: complete new sources and multi_edit lists for IconRects, UIKit, HubShowpieces, ChestCutscene, Wardrobe, MetaUI, ui/36, LootProbe and WorldProbe, for luau-reviewer before anything is applied.

Base: the mirror at HEAD b7206a48. HEAD changed only state.json since 67ee5d17, so it is still the 152-script mirror = Studio (readback digest 1169162929). Every orig/ file equals its manifest row's bytes and djb2.
Scratch: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s12-step3\ (orig\, new\, edits\, calc-b\)

Coordinator change, applied: atlas-v7 is uploaded and verified (ask 72). So IconRects sets `ATLAS_V7 = "rbxassetid://74498086087950"`, written the way ATLAS_V6 is. The record is at art/kit/fx/uploaded-fx.json IconAtlasV7; the spec's art/icons/uploaded-fx.json path does not exist.
- FX_CELLS were checked against experience-designer's art/icons/icons-v7.json: all 21 cells match (Cos_Trail_Bubbles 768,704 through Cos_WinFx_Starfall 0,832, 64 x 64). No v6 cell moved, and v7 has no key beyond v6 + FX_CELLS (calc-b\fxcells.mjs).
- The id is in content/assets.json `verified`, so C3 stays clean.
- It is still gated by KIT_ATLAS_ON (Theme.KitArt.Enabled), so live keeps today's chain.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.LootProbe (ModuleScript, 1070 lines). C135's client half, Studio only.
  - It has a `Run` BindableFunction with the readings C135Sheet (mark 10), C135Index (mark 8) and C135Reveal (mark 9).
  - Each reading runs its control first and returns JSON `{ id, ok, control = { failed }, real }`, then resets every override it used.
  - MetaUI.Init loads it under `Config.IsStudio and Theme.KitArt.Enabled` with tools: Rewards, Open, Close, OpenName, IndexPage.
- ui/36-crate-items.luau (execute_luau Edit chunk, not a script; 367 lines; file new\ui-36-crate-items.luau, to be filed as ui/36-crate-items.luau).
  - It builds CrateCard_Wood/Gem.SeeItemsButton, CratesPanel.ItemsSheet{Title, CloseButton, PityLine, Note, List} and Templates.ItemOddsRow{Icon, ItemName, Rarity, Chance, Owned, BuyButton}.
  - Every top element is saved Visible = false. It has the place asserts (GameId 10773531246, PlaceId 102398406188704, IsStudio and not IsRunning), is idempotent (destroys only its own names) and reads itself back.
  - It returns what it made and the HubPanels descendant count.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.IconRects (ModuleScript, 256 -> 301 lines) [5 edits, surgical]
  - Adds ATLAS_V7 (the v7 id), FX_CELLS (21 cells), FX_ATLAS_ON = KIT_ATLAS_ON and ATLAS_V7 ~= "", AtlasV7, and V7Only (FX_CELLS while v7 is the atlas, else {}) merged into Rects.
  - With KitArt off: today's chain.
- StarterPlayer.StarterPlayerScripts.Controllers.UIKit (ModuleScript, 2991 -> 3054 lines) [5 edits, surgical]
  - SetIcon: a `Cos_` key that shows nothing, with KitAssets.Enabled(), gets CosFx.CardImage (Image, RectOffset, RectSize, ImageColor3).
  - KitAssets, then Config and CosFx, are required on first use by FindFirstChild, so it never yields, and a live client or Edit chunk loads what it did before.
  - A tinted label gets its colour back on its next SetIcon.
  - The atlas-failure test also drops V7Only cells, and the failure watcher uses the same card-art fallback.
- StarterPlayer.StarterPlayerScripts.Controllers.HubShowpieces (ModuleScript, 732 -> 733 lines) [2 edits, surgical]
  - `PaidRandom = crate == nil or crate.PaidRandom ~= false or crate.PolicyBlocked == true`, plus the header line.
- StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene (ModuleScript, 2007 -> 2231 lines) [16 edits, plus a whole-Source alternate]
  - The effect reveal (decision 8):
    - `fxSlotOf` runs at LidOpen. It needs FxReveal.Slots, KitAssets on, a CosFx template, and the NoFxReveal break off. CosFx, Wear and Controllers.CosmeticFx are required lazily by FindFirstChild.
    - `startFxReveal` runs at RarityPop, under a skip too. A KillFx plays through `PlayPreview` at `CFrame.new(FxBase.Position)`, a WinFx through `PlayPreview` on the rig, an Aura through `SyncPreview(rig, { Aura })`.
    - A DropTrail rides a `CutsceneTrailWisp` Model with a HumanoidRootPart marker (newMarker: Transparency 1, anchored, no collide, query or touch), kept in s.Temp, with `Wear.AttachTrail` and `SyncPreview(wisp, { DropTrail })`.
    - `updateFxReveal` laps the wisp about ItemRest (Radius 1.4, LapSeconds 1.6). It replays a KillFx or WinFx every ReplaySeconds from the clock it first played, except under reduced motion.
    - Each effect step is pcall-guarded, so an effect failure never stops a paid reveal.
  - Stop calls `CosmeticFx.ClearPreview()` before the Temp and stage teardown when FxSlot is set.
  - `chestKey(crateId)` gives `Rows[id].Model or id`, used by begin and Preload; the warm copies are de-duplicated.
  - `Debug().fx = { slot, id, started, plays, wisp, wispAt, baseAt, itemRest, rigFx, wispFx }`.
  - `_SetBreak("NoFxReveal")` is documented. The dress keys `Aura` and `DropTrail` were confirmed by string in CosmeticFx `wantsOf`.
- StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe (ModuleScript, 2140 -> 2153 lines) [4 edits, surgical]
  - The case state gains `PolicyKnown = attribute ~= nil` and `Now = workspace:GetServerTimeNow()`.
  - onMain: `Workshop` plus Key plays the button sound and fires `Store_Buy(main.Key)`.
  - Header updated.
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (ModuleScript, 2843 -> 3212 lines) [20 edits, plus a whole-Source alternate]
  - Crates:
    - A card hides when `not LootRules.IsOpen`.
    - Pity is `LootRules.PityOf`, and `blocked = LootRules.Blocked(crate, v.PaidRandomAllowed)`.
    - With KitAssets on and the Slice 12 rows: SeeItemsButton shows and the header reads Copy.OddsHeaderMore.
  - ItemsSheet:
    - Rows come from LootRules.Table. They are built once per chest and mode, and owned and price are refreshed each render, held while the wallet is held.
    - Icon3D.BindGrid is used on List.
    - Workshop mode is `PaidRandomAllowed == false`. It uses WorkshopTitle and WorkshopNote. Each row shows Buy plus its price, at the Store price for this week's featured row, else `LootRules.WorkshopOffer(row, false, now)`. Owned rows show "Owned" with no button. Buy fires `Store_Buy(id)`.
    - The sheet closes on any panel change or close.
  - Index:
    - Entries are `LootRules.IndexEntries`. Tabs filter by `IndexListed`. A missing `<Page>Tab` is cloned from DropTrailTab (KitAssets on only), and an unlisted page's tab is hidden and later restored.
    - The page shows "Rewards claimed" when no tier is next and found < total.
  - sourceText returns "Workshop" for a known-restricted player with an offer.
  - The policy attribute change re-renders an open Crates panel (KitAssets on only).
  - `_Test()` gains OpenItems, CloseItems, SheetState, SetSheetBreak("OneDecimal") and WorkshopView (see CONTRACT GAPS).
  - Init spawns LootProbe (Studio and KitArt).
- StarterPlayer.StarterPlayerScripts.Controllers.WorldProbe (ModuleScript, 2699 -> 2741 lines) [5 edits, surgical]
  - C123 Near keeps "the Wood still near" only when the Wood row is not PolicyBlocked.
  - Otherwise the Wood must go back within VAULT_POLICY_OUT, and both must be near again within VAULT_NEAR_IN once the policy comes back.
  - New legs: woodBlocked, policyOffWood, policyOnWood. Header updated.

REMOTES:
- No new remote and no new handler.
- Store_Buy (RemoteEvent, client->server, payload: `offerId: string`, a cosmetic id)
  - Already fired by MetaUI's FeaturedCard. It gains two client callers: MetaUI `buyWorkshop` (ItemsSheet ItemOddsRow_<Id>.BuyButton) and Wardrobe `onMain` (Main.Kind "Workshop").
  - Handled by ServerScriptService.Server.Services.StoreService (half A's Workshop branch). Callers go from 53 to 55 in remote-audit.
  - The MetaUI caller sends only for `PaidRandomAllowed == false`, never under the Studio WorkshopView, with KitAssets on.
- Crate_Open, Index_Claim, Locker_Equip: callers unchanged.
- Index_MarkSeen (RemoteEvent, client->server, payload: `pageId: string`): it is also fired by a cloned page tab.
- Meta_Result (server->client): unchanged reader paths. The "closed" and "funds" notices go through the existing handlers.

INTERFACE CONTRACT:
- Attributes:
  - PaidRandomAllowed (boolean?): set by PolicyGate. Read by MetaUI (Workshop mode, sourceText, re-render), Wardrobe (PolicyKnown, PaidRandomAllowed), HubShowpieces (greets), WorldProbe and LootProbe. Nil means still loading and is never the Workshop.
  - The camera-away attribute (Config.Anim.Polish.CutsceneAttribute) is unchanged; MetaUI is its one writer. It keeps CosmeticFx in Room during the reveal.
- Config keys read (all defined by half A, checked in their new/ files):
  - Meta.Crates.Copy.{OddsHeaderMore, SheetTitle, SheetPity, SheetNote, WorkshopTitle, WorkshopNote, WorkshopButton, Owned, RewardsClaimed}
  - Meta.Crates.Rows.<id>.{PolicyBlocked, Model}, Meta.Index.{Pages, Order, SeasonPagePrefix}
  - Meta.Wardrobe.Copy.Percent
  - Theme.Cutscene.Effects.FxReveal.{Slots, ReplaySeconds, Trail.{Radius, LapSeconds, WispName}}
  - Theme.Fx.Cos.Prefix
- LootRules calls (half A's new\LootRules.luau, signatures as specified): IsOpen(crate, now), Blocked(crate, allowed), PityOf(profile, crate), Table(crateId) -> { Id, Rarity, Chance }, WorkshopOffer(row, false, now) -> { Currency, Price }?, IndexEntries(pageId, fx?), IndexListed(pageId, now).
- Authority: the server owns every roll, price, ownership and grant. The client shows LootRules' answers and sends only an id (Store_Buy) or a page (Index_MarkSeen).

INSTANCES CREATED: (prepared only; ui/36 creates them when run in Edit)
- StarterGui.HubPanels.CratesPanel.Body.CrateCard_Wood.SeeItemsButton (TextButton): the odds-table tap target, hidden
- StarterGui.HubPanels.CratesPanel.Body.CrateCard_Gem.SeeItemsButton (TextButton): the same
- StarterGui.HubPanels.CratesPanel.ItemsSheet (Frame, with Title, CloseButton, PityLine, Note and List ScrollingFrame + UIListLayout): the every-item sheet, hidden
- StarterGui.HubPanels.Templates.ItemOddsRow (Frame: Icon, ItemName, Rarity, Chance, Owned, BuyButton): the row template, hidden
- Run time, Studio only (Slice 12 switches on): Controllers.LootProbe.Run (BindableFunction)
- Run time, Studio only (Slice 12 switches on): Workspace camera stage CutsceneTrailWisp (Model + 1 marker Part, in s.Temp), only while a trail reveal plays

ASSETS USED:
- rbxassetid://74498086087950: atlas-v7 (art/icons/atlas-v7.png), IconRects.ATLAS_V7. Already in content/assets.json `verified` (Game Master, ask 72). No other new id.

SCHEMA MODULE: N/A (no saved-data change in half B; StatsService untouched, schema v3)

FIXES APPLIED: - N/A

VERIFICATION: (offline proofs only. NOTHING WAS APPLIED: no Studio MCP call, no write to Studio, no repo source changed except this report.)
- [x] Every list rebuilds new\ byte for byte.
  - Independent Node replay (calc-b\replay_b.mjs, output in calc-b\replay-b.txt): `REPLAY OK: every half-B list rebuilds new/ byte for byte`.
  - Each old_string is unique at its turn. ChestCutscene.whole.json and MetaUI.whole.json also replay equal.
  - --!strict is on line 1 of all 9 files, LF only (no CR byte), and every last line is correct.
- [x] orig\ equals the HEAD mirror manifest (bytes and djb2) for all 7 modified scripts, and LootProbe is absent from it.
- [x] Remote cross-reference (R1)
  - Mirror-gate on a copy of the HEAD mirror plus my 8 scripts (calc-b\gate_copy_b.mjs b, output in calc-b\gate-b.txt): PASS. remote-audit 0 (handlers 28, callers 55), exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0, 153 scripts.
  - With both halves (half A's current new\ files, read as found; calc-b\gate-ab.txt): PASS, 155 scripts, all gates 0.
- [x] Purchase-finished handlers are UI-only (R2): no purchase path touched. ProcessReceipt assignments: 1, unchanged (ReceiptService).
- [x] Every handler has RateLimiter, typeof, range, existence and state checks (E5, R3): no handler in half B. Store_Buy's server validation is half A's (StoreService).
- [x] DataStore writes (E4): none in half B. SCHEMA_VERSION = 3, untouched.
- [x] No magic numbers outside config; no loadstring (E3); no permission flag set false (E2).
  - New tunables come from Theme or MetaConfig.
  - Probe tolerances are test-code constants, named as in FxProbe. UI chunk geometry is ui/36's, as in other chunks.
- [x] StyLua --check: exit 0 on the 9 files with the voxelwars stylua.toml (calc-b\stylua-check.txt). The files were written as StyLua formats them.
- [x] Selene: 0 errors, 0 warnings, 0 parse errors on the 9 files with the voxelwars selene.toml (calc-b\selene.txt). The read-back chunk is clean too.
- [x] Cross-checked my calls against half A's new\ files: LootRules API, MetaConfig Crates.Copy keys, Wood.PolicyBlocked, CrateRow.Model, Index.SeasonPagePrefix, Theme FxReveal types, and WardrobeRules CaseState PolicyKnown/Now with Main { Kind = "Workshop", Key = row.Id }.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not run: offline prep, no Studio. ui/36 reads itself back when run.
- [ ] get_console_output clean
  Not run: offline prep, no Studio.

APPLY TABLE (half B; before -> after bytes / djb2 / lines; source calc-b\apply-b.json):
| # | File | Target | Before | After | Edits |
|---|---|---|---|---|---|
| 10 | IconRects | game.ReplicatedStorage.Shared.IconRects | 9323 / 3977026944 / 256 | 11743 / 1679581285 / 301 | 5 |
| 11 | UIKit | game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit | 89433 / 1699255379 / 2991 | 92022 / 463750265 / 3054 | 5 |
| 12 | HubShowpieces | ...Controllers.HubShowpieces | 21541 / 2102689453 / 732 | 21751 / 3665831514 / 733 | 2 |
| 13 | ChestCutscene | ...Controllers.ChestCutscene | 64969 / 79070710 / 2007 | 73616 / 957499909 / 2231 | 16 (+ whole) |
| 14 | Wardrobe | ...Controllers.Wardrobe | 63377 / 3269679286 / 2140 | 64418 / 2778892181 / 2153 | 4 |
| 15 | MetaUI | ...Controllers.MetaUI | 94617 / 317919905 / 2843 | 109821 / 2862248279 / 3212 | 20 (+ whole) |
| 16 | ui/36-crate-items | execute_luau Edit, the whole file | none | 12296 / 2574713669 / 367 | chunk (no list) |
| 17 | LootProbe | ...Controllers.LootProbe (create; parent game.StarterPlayer.StarterPlayerScripts.Controllers, className ModuleScript) | none | 38041 / 2674465517 / 1070 | 1 (create) |
| 18 | WorldProbe | ...Controllers.WorldProbe | 89454 / 3222612816 / 2699 | 91180 / 1739782054 / 2741 | 5 |

The lists are edits\<Name>.json for the 8 scripts, with edits\ChestCutscene.whole.json and edits\MetaUI.whole.json as alternates. ui/36 is applied by running new\ui-36-crate-items.luau with execute_luau (Edit).

Read-back: calc-b\readback-hash-b.luau is read-only Edit. It reports each of my targets as before, after, OTHER or absent, plus the ui/36 instances. I wrote no summary.json and no digest chain; the Game Master assembles that after both halves.

Every source is under 200,000 characters (MetaUI is the largest at 109,821).

Hard edges (prefix safety):
- Every prefix 1..k of the apply order with k >= 10 is publish-safe, because half A's 1-9 come first.
- With the switches off each of my changes is today's path:
  - IconRects: FX_ATLAS_ON is false, so today's chain.
  - UIKit card art, ChestCutscene FxReveal, the MetaUI sheet and Workshop, cloned tabs and "Rewards claimed": all need KitAssets.Enabled() or the gated rows.
  - LootRules over live rows: today's answers (half A's C135 #12 LiveParity).
  - Probes: Studio only.
- Files that need half A applied first:
  - 15 MetaUI needs 3 LootRules. It is a WaitForChild require: without it MetaUI hangs at load and the hub UI dies, live too.
  - 13 ChestCutscene needs 1 Theme (Effects.FxReveal is read at module load). Without it the require errors and takes Rewards and MetaUI down with it, live too.
- Files that need my earlier files:
  - 11 UIKit needs 10 IconRects (V7Only is read in showIcon). Without it every atlas icon errors, live too.
- Soft edges:
  - 14 Wardrobe works without 9 (the new CaseState fields are harmless; Workshop shows only with 9).
  - 15 tolerates a missing 16 (no sheet instances means nothing to show) and a missing 17 (a WaitForChild with a timeout, then skipped).
  - 17 runs only when 15 loads it, and needs 3, 13 and 15.
  - 12, 16 and 18 depend on nothing new.
- After 10 is applied with KitArt on (Studio), the client uses atlas-v7. It is uploaded and verified, and is v6 plus the 21 cells.

CONTRACT GAPS:
1. Percent: Crates.Copy has no `Percent` (decision 9 says `Copy.Percent`). The sheet uses `Meta.Wardrobe.Copy.Percent` ("%.2f%%"), the row WardrobeRules' action bar already uses, so the sheet and the room read alike. No half A change is needed.
2. "Workshop" source word: there is no copy key for the word sourceText returns, so MetaUI uses a local `WORKSHOP_SOURCE = "Workshop"`. If the Game Master wants it in config, half A adds `Crates.Copy.WorkshopSource` and MetaUI reads it (one line).
3. MetaUI._Test() adds a fifth entry beyond the spec's four: `WorkshopView(on?)`. It is Studio only. It shows the cards (BlockedNote, OpenButton hidden) and the sheet in Workshop mode with no server change, and its Buy buttons fire nothing. C135Sheet uses it for mark 10's Workshop half while the player is allowed (walkthrough step 5). The real Workshop path stays walkthrough step 8's clicks under t135Policy false. LootHarness does not call it.
4. C135Sheet precondition: it requires `PaidRandomAllowed == true` and otherwise answers `ok = false` with a why. It matches walkthrough step 5.
5. Evidence `real` shapes, for LootHarness's `clientEvidence` judging (ok and control.failed are as specified):
   - C135Sheet real: { crates = { [crateId] = { rows, ids (sheet order), chances = { [id] = number } } }, workshop = { [crateId] = { [id] = { currency, price } | false } }, fails, state }
   - C135Index real: { entries = { [pageId] = { ids } }, counts, listed, tabs = { [pageId] = { shown, count } }, rewards, rewardsClaimed = { pageIds }, claimed = IndexClaimed, fails }
   - C135Reveal real: { cases = { [id] = { fx, kill | onRig | trail, card, live, replays, after } }, stand, fails, atlas }
   - Controls: C135Sheet `{ failed, differs }`, C135Index `{ failed, killFx }` (a fixture List with KillFx_Poof moved to Aura through the real LootRules.IndexEntries), C135Reveal `{ failed, made }` (NoFxReveal).
   - The probe also holds C135Index against its own APPROVED_ENTRIES (8/15/5/6/4/5/10/12/6/5/5/81). That table changes with Aiden's picks, together with half A's APPROVED_* and INDEX_ALL_TOTAL.
6. ChestCutscene.Debug().fx: the key is lowercase `fx` as the spec writes it, and its fields are a superset of { slot, plays, wisp } (listed above).
7. Replay timing: a KillFx or WinFx replays ReplaySeconds after it first played (the clock at RarityPop, or End after a skip), not at a fixed RarityPop + n. In normal play that is about +2.5 s and +3.5 s from RarityPop, as C135 #9 expects.
8. Client clock: MetaUI and Wardrobe pass `workspace:GetServerTimeNow()` (a float) where the server passes `os.time()`. At a season boundary the client display can differ from the server's answer for under a second. It is display only, and the server decides.
9. Upload record path: the spec names art/icons/uploaded-fx.json, but the real record is art/kit/fx/uploaded-fx.json (IconAtlasV7). The IconRects comment cites the real path.

ISSUES:
#1 [MEDIUM]: I overwrote half A's working copy of Theme in the shared scratch folder (repaired)
Location: scratchpad\s12-step3\new\ (shared with half A)
Expected: half B writes only its own files.   Actual: at 08:26:38 my seeding command `cp orig/*.luau new/` copied every orig\ file into new\, including half A's nine originals. new\Theme.luau (86032 bytes, with FxReveal) was reverted to the mirror copy.
Impact:
- No Studio or repo impact.
- I restored new\Theme.luau at 08:27 byte for byte from half A's own lint copy (lint-a\Theme.luau, 86032 bytes).
- Half A rewrote new\MetaConfig.luau after my copy (08:26:46). Its other seven files were then byte-equal to orig\ and are now half A's finished versions (08:51).
- Half A's final files all differ from orig\ as expected, and the both-halves gate passes.
Fix: luau-scripter (half A) / Game Master — confirm with half A that new\Theme.luau (86032 bytes, djb2 3772120740) is their accepted Theme and that no MetaConfig edit from before 08:26:46 was lost. From that point I wrote only my nine files by name.
#2 [LOW]: SeeItemsButton overlaps the top of the card's PityLine
Location: ui/36, CrateCard_<Id>.SeeItemsButton
Expected: the spec's (0.36, 0.03) / (0.62, 0.64).   Actual: ui/10 restyled the OddsTable to height 0.55 and the PityLine to y 0.60, so the button's last 0.07 covers the PityLine's right side.
Impact: a tap on that strip of the pity line opens the sheet (harmless).
Fix: ui-designer (step 4b) — may trim the button to the OddsTable's 0.55, visual only.
#3 [LOW]: found Index cells force white over card art
Location: MetaUI renderers.IndexPanel (unchanged line `icon.ImageColor3 = if have then white else silhouette`)
Expected: card art keeps its tint.   Actual: a found entry's CardImage shows untinted.
Impact: none while atlas-v7 is the atlas (the effect keys use atlas cells). It matters only under the ATLAS_V7 = "" rollback.
Fix: none needed now. Note it for the rollback.

WAITING ON AIDEN:
- None new from half B. The atlas-v7 upload (ask 72) is answered. The session (ask 73) and save (ask 74) asks stand as filed in the spec.

TOTAL: 8 scripts (7 modified, 1 new) + 1 UI chunk; 15,495 script lines after (502,592 bytes), plus 367 chunk lines; 58 multi_edit edits.
READY FOR REVIEW
