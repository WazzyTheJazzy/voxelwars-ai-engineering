=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, build step 3, half A (shared and server): PREP ONLY, offline, NOT applied
Studio: not called (prepared from the mirror at 67ee5d17: 152 scripts, read-back digest 1169162929; no Studio MCP tool was called and nothing was written to Studio)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s12-step3-prep-a.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (read whole), with Aiden's 2026-11-16 "66-71 Yes" (P table as written, S0, O1, Wood.PolicyBlocked kept)
Mode: E cross-cutting (prep only: sources and multi_edit lists, no write)
Task: prepare the complete new sources and multi_edit lists for half A of Slice 12 build step 3 (items 1-9 and 19) for luau-reviewer, nothing applied.

Scratch root (outside the repo): C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s12-step3\
- orig\<Name>.luau: the mirror sources I started from (9 files; LootRules and LootHarness are new, no orig).
- new\<Name>.luau: the complete new sources (11 files). Also in work-a\ (my private copies; see ISSUES #1).
- edits\<Name>.json: the multi_edit lists (11), plus whole-Source alternates for the three lists with 7+ edits
  (MetaConfig.whole.json, CrateService.whole.json, IndexService.whole.json).
- calc-a\: the proofs (apply-a.json, replay-a.txt, digest-a.txt, stat-a.txt, stylua-check.txt, selene.txt, gate-a.txt,
  readback-hash-a.luau and the scripts that make them). No summary.json was written.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.LootRules (ModuleScript, 458 lines) — Slice 12's one pure rules module: IsOpen, Blocked, PityKey, PityOf, SeasonOf, Pool, PerItem, Table, WorkshopOffer, IndexEntries, IndexListed, Validate, Unsourced, Studio _SetBreak("NoNormalize"). Requires Shared.Config and Shared.Progression only; never yields or throws.
- ServerStorage.VoxelTest.LootHarness (ModuleScript, 2445 lines) — C135, 12 marks each with a control that must fail; LootMarks on ServerStorage.VoxelTest; commands t135Begin, t135Policy, t135Owned, t135End and check C135; frozen APPROVED_POOLS / APPROVED_ODDS / APPROVED_WORKSHOP (from the spec's tables) and LIVE_V620 (today's rows, with the pre-Slice-12 Pool, PerItem and Entries pasted). Studio only; loaded by MetaHarness.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Theme (ModuleScript, 2256 -> 2267 lines) — Cutscene.Effects.FxReveal = { Slots, ReplaySeconds, Trail = { Radius 1.4, LapSeconds 1.6, WispName "CutsceneTrailWisp" } } exactly as the spec; data only; the switch lines 1-40 are byte-identical [surgical, 1 edit]
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3516 -> 3705 lines) — CrateRow gains Season, PityKey, PolicyBlocked, Model; IndexPage gains Season; new WorkshopConfig type; nil-typed literal slots Crates.SeasonPityKey, Crates.Copy, Index.SeasonRewards / SeasonPagePrefix / SeasonPageName and Meta.Workshop (the ClassGear precedent); header PRICING note; one gated SLICE12_LOOT block (Theme.KitArt.Enabled) after the Slice 11 block and before the Rows/List loop: POOLS for the 37 rows (row.Crates = pool, row.InIndex = nil), Wood.PolicyBlocked = true, SeasonPityKey "Season", SEASON_CRATES = {} (S0) with its Rows/Order/PityKey/Season-page loop, Crates.Copy (the spec's 10 strings), Index pages KillFx / Aura / WinFx (10 / 40 Gems) inserted before All, Workshop (Placeholder, CurrencyOrder, Prices, Rows {}), Remote.Gaps.Store_Buy = 1, Wardrobe.Copy.WorkshopLine / WorkshopButton. None of the live rows changes [surgical, 7 edits; whole alternate filed]
- ServerScriptService.Server.Services.PolicyGate (ModuleScript, 76 -> 93 lines) — IsKnown(player) (cache ~= nil; an error answer counts) and Studio _TestClear(player) (cache nil, then publish, as the spec says); Load, CanBuyRandomItem and the attribute unchanged [surgical, 3 edits]
- ServerScriptService.Server.Services.CrateService (ModuleScript, 179 -> 242 lines) — Pool / PickItem take fx? and delegate to LootRules.Pool; open split into openWith(player, id, rows, fx, now, result, roller); after the row checks IsOpen -> "closed", then LootRules.Blocked(crate, CanBuyRandomItem) -> "policy" (replaces the PaidRandom line); pity from LootRules.PityOf, op Path "Pity." .. PityKey; a big roll is announced only for a live result; Studio _TestOpen(player, crateId, fixture?) and _SetBreak(IgnorePity | NoWindow | IgnorePolicyField) [rewrite, 9 edits; whole alternate filed]
- ServerScriptService.Server.Services.StoreService (ModuleScript, 197 -> 289 lines) — buy split into buyWith(player, id, result); featured path first and unchanged; else StoreService.WorkshopOffer(player, id) (Meta.Workshop, PolicyGate.IsKnown, not CanBuyRandomItem unless the WorkshopForAll break, COS.Rows[id], LootRules.WorkshopOffer(row, false, os.time())) -> owned / funds { short, currency } / Apply { Add -Price, Own } "Workshop_Buy" -> Bought { offerId, workshop = true, currency, spend }; else "rotation" as today; Studio _TestBuy(player, offerId) -> (kind, data) and _SetBreak("WorkshopForAll"); new require PolicyGate and LootRules (no cycle) [rewrite, 5 edits]
- ServerScriptService.Server.Services.IndexService (ModuleScript, 159 -> 231 lines) — Entries = LootRules.IndexEntries (cache kept); claim refuses a page that is not LootRules.IndexListed(id, os.time()) ("tier"), markSeen skips it silently; UnseenCount counts the union of every listed page's entries once; claim split into claimWith(player, id, tier, fx, now, result); Studio _TestClaim(player, pageId, tier, fixture?) -> (kind, data) and _SetBreak("AllowEmpty") [rewrite, 9 edits; whole alternate filed]
- ServerScriptService.Server.Services.HubStatusService (ModuleScript, 129 -> 143 lines) — goal(profile, player) skips OpenWoodCrate when LootRules.Blocked(wood, CanBuyRandomItem); Badge_Crates counts a crate only when Enabled, LootRules.IsOpen, not Blocked and affordable [surgical, 4 edits]
- ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 970 -> 970 lines) — Pool and PerItem delegate to LootRules; CaseState gains PolicyKnown: boolean? and Now: number?; lockedCase counts a chest only while LootRules.IsOpen(crate, Now or os.time()) and blocks it with LootRules.Blocked(crate, PaidRandomAllowed); when none is usable, blocked, PolicyKnown and not allowed, LootRules.WorkshopOffer(row, false, now) gives Line Copy.WorkshopLine and Main { Kind "Workshop", Label Copy.WorkshopButton, Key row.Id } (price through PriceText or the default); else ChestBlocked as today [surgical, 6 edits]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4264 -> 4279 lines) — requires IndexService; INDEX_ALL_TOTAL = if Theme.KitArt.Enabled then 81 else 44; C40 counts #IndexService.Entries("All") (its Free-row check kept); one LootHarness load block (the FxHarness pattern: found, pcall, warn on failure); header line [surgical, 5 edits]

REMOTES:
- Crate_Open (RemoteEvent, client->server, payload: crateId: string, existing; changed: new answer Error "closed", "policy" now also covers the Wood row with KitArt on and a pending policy) fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (existing caller, unchanged), handled by ServerScriptService.Server.Services.CrateService
- Store_Buy (RemoteEvent, client->server, payload: offerId: string, existing; changed: the Workshop branch, Bought gains workshop / currency / spend, funds gains short / currency on the Workshop path) fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (existing; half B adds the sheet's BuyButton) and Controllers.Wardrobe (half B, Main.Kind "Workshop"), handled by ServerScriptService.Server.Services.StoreService
- Index_Claim (RemoteEvent, client->server, payload: pageId: string, tier: number, existing; changed: the listed guard) fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (existing), handled by ServerScriptService.Server.Services.IndexService
- Index_MarkSeen (RemoteEvent, client->server, payload: pageId: string, existing; changed: the listed guard, silent) fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (existing), handled by ServerScriptService.Server.Services.IndexService
- No new remote, no new handler.

INTERFACE CONTRACT:
- Attributes: PaidRandomAllowed (boolean) set by PolicyGate (its one writer; nil until the first answer, false while _TestClear'd), read by MetaUI, Wardrobe, HubShowpieces, WorldProbe (half B); LootMarks (number) set by LootHarness on ServerStorage.VoxelTest, read by the walkthrough; GoalText / Badge_Crates set by HubStatusService, read by the HUD.
- Config keys (all inside SLICE12_LOOT, Theme.KitArt.Enabled; nil or absent with it off):
  - Cosmetics rows' Crates for the 37 ids = the P table (W / G / WG), InIndex = nil for each.
  - Crates.Rows.Wood.PolicyBlocked = true; Crates.SeasonPityKey = "Season"; SEASON_CRATES = {} (S0).
  - Crates.Copy = { OddsHeaderMore = "Chance per open · tap for every item", SheetTitle = "%s: every item's chance per open", SheetPity = "%s or better within %d opens · duplicates refund %s", SheetNote = "At the pity open only items of that rarity or better can come", WorkshopTitle = "Workshop: buy any %s item", WorkshopNote = "Chests are closed in your region: buy items directly", WorkshopButton = "Buy %s", Owned = "Owned", Closed = "This chest opens in its season", RewardsClaimed = "Rewards claimed" }.
  - Index.Order = Classes, Head, NameColor, Title, Frame, KillMessage, DropTrail, Cape, KillFx, Aura, WinFx, All (12); Index.Pages.KillFx "Kill Effect", Aura "Aura", WinFx "Win Effect", each Rewards { [1] = { Gems = 10 }, [2] = { Gems = 40 } }; Index.SeasonRewards = the same; SeasonPagePrefix = "Season"; SeasonPageName = "Season %d".
  - Workshop = { Placeholder = true, CurrencyOrder = { "HubGold", "Gems" }, Prices = { HubGold = { Common 500, Uncommon 900, Rare 1500, Epic 3000 }, Gems = { Uncommon 100, Rare 150, Epic 300, Legendary 400, Mythic 500 } }, Rows = {} }.
  - Remote.Gaps.Store_Buy = 1; Wardrobe.Copy.WorkshopLine = "Workshop: %s", WorkshopButton = "Buy %s".
  - Theme.Cutscene.Effects.FxReveal = { Slots = { DropTrail, KillFx, Aura, WinFx = true }, ReplaySeconds = { KillFx = 2.5, WinFx = 3.5 }, Trail = { Radius = 1.4, LapSeconds = 1.6, WispName = "CutsceneTrailWisp" } } (always present; data only).
- LootRules API (signatures exactly as the spec): IsOpen(crate, now), Blocked(crate, paidRandomAllowed?), PityKey(crate), PityOf(profile, crate), SeasonOf(row, fx?), Pool(crateId, rarity, fx?), PerItem(id, crateId, fx?), Table(crateId, fx?) -> { { Id, Rarity, Chance } } rarity order then List order, WorkshopOffer(row, paidRandomAllowed?, now, fx?) -> { Currency, Price }?, IndexEntries(pageId, fx?), IndexListed(pageId, now, fx?), Validate(fx?), Unsourced(fx?), _SetBreak("NoNormalize", on?). Types Chance, Offer, Fixture exported.
- Authority: the server owns every roll (rarity, item, pity), every price (Workshop rows, featured offer), every claim and every refusal; the client sends a crate id, an offer id or a page id and tier, never an amount, a price or an item it chose. PerItem / Table on the client are the same pure function the server rolls from, so the sheet cannot disagree with the roll.

INSTANCES CREATED:
- None (prep only; the two new ModuleScripts are listed above as scripts, and nothing was created in Studio)

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (voxelwars foreman.json dataSchemaFile; untouched, SCHEMA_VERSION 3; schema-guard on the overlay: same hash ac396a5502ad4479, 0 findings)

FIXES APPLIED:
- N/A

APPLY TABLE (half A; bytes / djb2 / lines, lines = newlines + 1 as the manifest counts; djb2 over the file bytes):
| Step | Script | Before | After | Edits |
|---|---|---|---|---|
| 1 | ReplicatedStorage.Shared.Theme | 85134 / 3205997491 / 2256 | 86032 / 3772120740 / 2267 | 1 |
| 2 | ReplicatedStorage.Shared.MetaConfig | 121602 / 3513523754 / 3516 | 129475 / 3602917062 / 3705 | 7 (+ whole) |
| 3 | ReplicatedStorage.Shared.LootRules (new) | absent | 15686 / 1416893466 / 458 | 1 create |
| 4 | ServerScriptService.Server.Services.PolicyGate | 2278 / 2682984510 / 76 | 3111 / 1733114409 / 93 | 3 |
| 5 | ServerScriptService.Server.Services.CrateService | 6123 / 3303191926 / 179 | 8829 / 1849249489 / 242 | 9 (+ whole) |
| 6 | ServerScriptService.Server.Services.StoreService | 6501 / 1796087618 / 197 | 10054 / 1614461467 / 289 | 5 |
| 7 | ServerScriptService.Server.Services.IndexService | 4541 / 879746631 / 159 | 7499 / 2151399418 / 231 | 9 (+ whole) |
| 8 | ServerScriptService.Server.Services.HubStatusService | 4147 / 3019816406 / 129 | 4718 / 3876349024 / 143 | 4 |
| 9 | ReplicatedStorage.Shared.WardrobeRules | 34632 / 3275315554 / 970 | 35453 / 1251450485 / 970 | 6 |
| 19 | ServerStorage.VoxelTest.LootHarness (new) | absent | 77190 / 4034641138 / 2445 | 1 create |
| 19 | ServerStorage.VoxelTest.MetaHarness | 136255 / 4112799438 / 4264 | 137172 / 3381560006 / 4279 | 5 |

Each payload: { target (= multi_edit's file_path), datamodel_type "Edit", edits }; a create adds className "ModuleScript" and parent (game.ReplicatedStorage.Shared, game.ServerStorage.VoxelTest) and has one edit with an empty old_string. The before rows equal the mirror manifest at 67ee5d17 (digest-a.mjs checks orig/ against it and throws on any difference).

Read-back digest (calc-a/readback-hash-a.luau, the Slice 11 chunk with half A's targets; read-only): base scripts=152 digest=1169162929; after 1 Theme 152 / 1668747743; 2 MetaConfig 152 / 250404237; 3 LootRules 153 / 828031086; 4 PolicyGate 153 / 3696043605; 5 CrateService 153 / 2085200633; 6 StoreService 153 / 821492986; 7 IndexService 153 / 2293719473; 8 HubStatusService 153 / 2377808157; 9 WardrobeRules 153 / 1092693306. Steps 1-9 are a true prefix of the apply order. Step 19's digests depend on half B's steps 10-18, so I give them only as "A only" in calc-a/digest-a.txt; the Game Master's assembled chain is the real one.

PUBLISH SAFETY BY PREFIX (hard edges):
- Every prefix is publish-safe: with Theme.KitArt off (live) the SLICE12_LOOT block never runs, Meta.Workshop is nil, no row is PolicyBlocked or seasonal, and every new path answers what today's code answers (Blocked = PaidRandom and not allowed; IsOpen = Enabled; PityOf = Pity[Id]; PerItem bit for bit odds / #pool because both chests' weights sum to 100; IndexEntries All 44; UnseenCount equal; featured Store_Buy unchanged). The switch lines (Theme 1-40, KIT_ART_ENABLED and WARDROBE_ENABLED) do not change.
- HARD EDGE 1 (real): step 3 LootRules must be in Studio before steps 5, 6, 7, 8 and 9 (and half B's MetaUI, step 15). Each requires Shared:WaitForChild("LootRules"); without it the require yields forever, Main's boot stalls and a published place would not start its services. The order already puts 3 first; the Game Master must read back LootRules (153 scripts, digest 828031086) before applying step 5, and never apply 5-9 if step 3 failed.
- Hard edge 2 (Studio only): step 4 PolicyGate before step 6 StoreService. StoreService calls PolicyGate.IsKnown only when Meta.Workshop exists (KitArt on), so a reversed order could throw in a Studio Store_Buy for a non-featured id; live never reaches it.
- Hard edge 3 (Studio checks only): from step 2 until step 19, C40 in Studio counts 81 against the old INDEX_ALL_TOTAL 44 and fails; and from step 2 until step 5 the old CrateService ignores Wood.PolicyBlocked, so a restricted Studio player can still open the Wood Chest. Neither touches a live server.
- Step 19 needs steps 5-7 (LootHarness calls _TestOpen, _TestBuy, _TestClaim) and step 4 (_TestClear); MetaHarness alone with no LootHarness only skips it (FindFirstChild).

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was applied: this is an offline prep. In place of a Studio read-back: calc-a/replay-a.mjs (Node, independent of the Python builder) applies every list to orig/ (or "" for a create), with each old_string occurring exactly once at its turn, and rebuilds new/ byte for byte for all 11 lists and the 3 whole alternates: "REPLAY OK"; every file has --!strict on line 1, LF only (no CR), its last line is "return <Module>", and each matches apply-a.json's bytes and djb2.
- [x] Remote cross-reference: no new remote or handler; Crate_Open, Store_Buy, Index_Claim and Index_MarkSeen keep their payloads and their existing MetaUI callers (R1); Foreman remote-audit on the overlay: 0 findings
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (ReceiptService, untouched; no paid grant added, the Workshop sells for Gold or Gems only)
- [x] Every handler: RateLimiter.Guard first (META GUARD), IsId, tier integer 1..2 and not NaN, existence and state checks; the Workshop offer, price and currency are derived on the server from the row (R3, E5); exploit-lint on the overlay: 0 findings
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): no new DataStore call anywhere in half A (LootHarness snapshots through MetaHarness's metaGrant); SCHEMA_VERSION = 3, unchanged
- [x] No magic numbers outside Config (prices, rewards, gaps and copy are MetaConfig rows; the harness's numbers are named test constants); no loadstring (E3); no permission flag false (E2); no id 0 (C1)
- [ ] Instances proved with search_game_tree / inspect_instance
  Not applicable offline: no Studio call was allowed. The Game Master proves them after the apply with readback-hash-a.luau.
- [ ] get_console_output clean
  Not run (no Studio). Static stand-ins: Selene 0.29.0 with the voxelwars selene.toml (std roblox) on the 11 new files: 0 errors, 0 warnings, 0 parse errors (calc-a/selene.txt); StyLua --check with the voxelwars stylua.toml: exit 0, no diff (calc-a/stylua-check.txt).
- [x] Foreman mirror-gate on a scratch copy of the mirror (calc-a/gate/, not the repo) with my 11 files overlaid: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (same hash), selene 0, stylua 0; 154 scripts; MIRROR GATE PASSED (calc-a/gate-a.txt). Half B's files are not in that overlay.
- [x] The pools: calc-a/pools-check.mjs rebuilds every row's chests from new/MetaConfig.luau (live rows, the SLICE10_WEAR and SLICE11_FX rows, the POOLS block) and compares them with the spec's two chest tables: equal; Wood 12 / 13 / 13 / 5 = 43, Gem 5 / 13 / 13 / 13 / 9 = 53; switch off Wood 21 (7 / 6 / 6 / 2), Gem 25 (2 / 6 / 6 / 7 / 4); Index Head 15, NameColor 5, Title 6, Frame 4, KillMessage 5, DropTrail 10, Cape 12, KillFx 6, Aura 5, WinFx 5, All 81; switch off All 44.
- [x] LootHarness's frozen data: calc-a/frozen.mjs builds APPROVED_POOLS (73), APPROVED_ODDS (96 = 43 + 53, 4 decimals as printed), APPROVED_WORKSHOP (73, by the spec's price rule, which it checks against the spec's price table) from the spec and LIVE_V620 (36) from orig/MetaConfig; "check" mode confirms new/LootHarness.luau holds exactly those rows.
- [x] Base: orig/ equals the manifest at 67ee5d17 for all 9 modified scripts; the base digest recomputes to 1169162929.
- [x] Contract with half B, read-only: half B's drafts in new/ call LootRules.Blocked, IndexEntries, IndexListed, IsOpen, PityKey, PityOf, Table and WorkshopOffer with the spec's argument shapes (all exported); MetaUI reads (META.Crates :: any).Copy with the 10 keys above; ChestCutscene reads FxReveal.Slots and Crates.Rows[id].Model; LootProbe's C135Index evidence carries real.counts, which LootHarness compares with IndexService.Entries.
- Nothing was applied, saved or published. No Studio MCP tool was called. No repo file was written except this report.

ISSUES:
#1 [MEDIUM]: Half B's run overwrote my first drafts in the shared new\ folder
Location: s12-step3\new\ (Theme.luau, PolicyGate.luau, at 08:26:38; every orig file was copied over new\)
Expected: each half writes only its own names in new\   Actual: half B seeded new\ with all 16 orig files, mine included
Impact: none now (I rebuilt in work-a\ and copied into new\ at 08:51:53; all 11 of my files in new\ equal work-a\ and the replay passes), but if half B copies again, new\ would hold orig text for my files and the edits\ lists would no longer rebuild them.
Fix: Game Master — before assembling, check my 11 new\ files against the APPLY TABLE's after bytes and djb2 (calc-a\replay-a.mjs does it in one run; work-a\ holds my copies).
#2 [LOW]: C27 (a rerun) needs the Studio player's policy allowed with KitArt on
Location: ServerStorage.VoxelTest.MetaHarness C27 (five Wood opens)
Expected: the Wood opens   Actual: with Wood.PolicyBlocked, a player whose Studio PolicyService answer is restricted or pending gets "policy"
Impact: C27 would fail in that Studio state for a reason that is by design.
Fix: Game Master — run metaPolicy { paidRandom = true } (or t135Policy { allowed = true }) before C27's opens, as C29 already does for the Gem Chest.
#3 [LOW]: The spec says "46 live rows" and "today's 46 pooled rows"; the mirror has 36 pooled live rows
Location: roblox-architect-slice12-loot.md (Decisions 1, MetaConfig EDGE CASES, LootHarness Frozen data)
Expected: 46   Actual: 36 pooled (the spec's own count "73 distinct = 36 live + 37 new" agrees), 57 non-look live rows
Impact: none: LIVE_V620 freezes the 36 real pooled rows; no live row changes.
Fix: architect — read 46 as 36 in the spec when it is next touched.

CONTRACT GAPS:
1. LootRules.Fixture.Order: the spec names the field but no rule needs it. I read it as the Index page order (fx.Order, else Meta.Index.Order); only Validate uses it ("Index.Order names X, which has no page"). The chests have no order field in a fixture; Table and Pool need none.
2. PolicyGate._TestClear: done literally as the spec says (cache nil, then publish, so the attribute reads false). The live pending state is actually nil (the attribute is never set before the first answer). So under t135Policy { allowed = "pending" } a client reads PaidRandomAllowed == false and shows Workshop mode, while the server refuses a Workshop buy ("rotation", fail closed). Mark 6 is server-only, so C135 is unaffected; half B's probes should not use "pending" for client Workshop mode. If the Game Master prefers the attribute nil there, it is a one-line change in _TestClear (SetAttribute nil plus StatsService.Touch).
3. LootHarness reads client evidence as { id, ok, control = { failed }, real }: a client mark passes on ok == true and its control on control.failed == true. Mark 8 also compares real.counts ({ [pageId]: number }, half B's LootProbe sends it) with IndexService.Entries when present; a missing real.counts is not a failure. Marks 9 and 10 read only ok and control.failed (real is echoed into the evidence).
4. WardrobeRules' Workshop case runs when state.PolicyKnown == true and state.PaidRandomAllowed ~= true (a known "no"), and only in the branch where a chest holds the row but every holding chest is closed. The spec says "state.PolicyKnown"; adding "not allowed" changes no reachable answer (an allowed player has an open chest first), and it never offers the Workshop on a policy still loading.
5. New result fields: Crate_Open answers Error { code = "closed", crateId }; Store_Buy's Workshop path answers Error { code = "owned" | "funds", offerId, short?, currency? } and Bought { offerId, workshop = true, currency, spend }; the featured path's answers are unchanged (no short, no workshop).
6. Studio test hooks as I defined them (only LootHarness calls them): CrateService._TestOpen(player, crateId, fixture?) with fixture { Crates, List, Now, Rng, Result }: a Result function receives the answer and no big roll is announced; StoreService._TestBuy(player, offerId) -> (kind?, data?); IndexService._TestClaim(player, pageId, tier, fixture?) with { Pages, List, Crates, Order, Now } -> (kind?, data?). They skip the remote guard, so the 1-second Store_Buy gap does not pace the harness. IndexService's AllowEmpty skips the whole listed test (emptiness and season start).
7. Seasonal rows (S0: none): each SEASON_CRATES row takes PityKey = Crates.SeasonPityKey, and PolicyBlocked defaults to the Wood row's (the approved reading: every chest closes where restricted), unless the row sets it. Season<n> pages are created once per season and placed before All.
8. MetaConfig's Slice 12 fields that half B reads are declared in the literals as nil-typed slots (Crates.Copy { [string]: string }?, Crates.SeasonPityKey, Index.SeasonRewards / SeasonPagePrefix / SeasonPageName, Meta.Workshop WorkshopConfig?, CrateRow.Model), so typed reads work and all are nil with KitArt off.
9. Meta.Workshop.Placeholder stays true as the spec writes it, although Aiden approved the prices on 2026-11-16; the header says the flag stays until the R2 pricing pass.
10. check C135 runs once per t135Begin session: its marks make real buys and claims (Workshop buys, the Kill Effect claim, the Season page claim, the empty-page control). A second check in the same session finds them made and fails; run t135End and t135Begin again first. The walkthrough's own buys are accepted: if step 8 bought Head_PrismHalo, mark 7 takes that Bought from the session's Meta_Result log and checks the "owned" refusal; step 10's t135Owned owns KillFx_Poof, so mark 7 checks KillFx_Poof's "owned" refusal and its approved offer and makes the real Gold sale with Title_Untouchable (3,000) or the next unowned Gold row. The featured-offer case passes on the Store price only while the featured row is unowned (else it notes "owned already").
11. Seasonal fixture rows in marks 4 and 5 use fixture ids (T135_S_A_Common1 and so on) that no Config row has; owning them is safe (no code iterates Owned.Cosmetics; rowless ids such as ClassKit OwnedFlags already live there), and t135End's restore removes them.

WAITING ON AIDEN:
- None (nothing new: the Slice 12 asks, the Studio session and the save, are already filed)

TOTAL: 11 scripts (2 new, 9 modified), 15122 lines after (2903 in the two new modules)
READY FOR REVIEW
