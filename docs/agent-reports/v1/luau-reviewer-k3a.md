<!-- Filed by the Game Master from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-12. Verbatim in substance. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3a, review round 7, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704). No Studio call; reviewed the repo mirror (equal to the fresh dump GMk3a1794514661), with every file's hash computed locally.
Architecture: reports/v1/roblox-architect-class-kits-k3.md (K3a: D1-D5, sections 2-4, Script Modifications, the C150 and C151 tables, Build Order K3a, Risk Areas) + the "K3 corrections" in game-master-class-kits-amendments.md
Task: review K3a: the Studio-only DevBundleSale switch, the MetaUI price hold, the KitProbe rewrite and the KitHarness additions. Full rigour on the live purchase path. Verdict.
Scope: MEDIUM.
- Read in full:
  - StoreService (196 lines, the live server path);
  - the diffs of MetaConfig (+14), ClassKits (+17), MetaUI (+50), Wardrobe (+5) and WardrobeProbe (+5);
  - KitHarness's focus-list parts: the oracle and pin (395-585), rowProblems/rowsMark (765-913), liveMark (999-1122), class/gemPath (1126-1336), the judges and kitJudge (1636-1960), forget/kitBegin/kitEnd (2146-2295), bundlePromptMark (2331-2407), bundleBegin…bundleEnd (2599-2810);
  - KitProbe's writes, restore and Init (430-450, 420-425, 930-950).
- 12 integration points:
  - metaGrant snapshot/restore;
  - the C46/C47 PackRefusal/_TestPrompt callers and their stand-in rows;
  - the KitHarness Ledger 3-argument callers;
  - isOnSale (MetaConfig:153-156) and the ByProductId fill (MetaConfig:2070);
  - RewardService level rewards (only at match end, :189-190);
  - every promptBundle caller;
  - the MetaUI Studio Init block (2762-2797) and MetaUI._Test;
  - every DevBundleSale site;
  - every `ProcessReceipt =` and purchase-finished connect;
  - the copy grep.
- Out of scope: the KitProbe Shelf/Bundle reading bodies (Studio-only, read-only; checked only for writes, remote fires and button presses); shelfPure, eligiblePure and roomSource bodies beyond their ClassKits calls.
Completeness: every live-path change and every focus-list site read. All 8 mirror hashes equal the table (MetaConfig 113696/1910526095, ClassKits 4540/1569207499, StoreService 6501/1796087618, MetaUI 94617/317919905, Wardrobe 56002/1704242837, WardrobeProbe 49186/1101680677, KitProbe 33203/2939199446, KitHarness 102420/2339749719), each `--!strict` first and `return <Module>` last. Unchanged: StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, Theme 74025/1713140608.

FOREMAN FINDINGS: 0 received (MIRROR GATE PASSED, reports/v1/gate-k3a.json: 144 files, blocking 0)
- remote-audit is live (handlers 28, callers 53, testRootSkipped 1). No new remote; Store_PromptProduct's callers and handler pair.
- schema-guard v3 = previous (StatsService byte-identical). Selene and StyLua clean.
- exploit-lint clean; the one KitHarness store write (forget, :2173) is a pcall'd UpdateAsync with retry.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

THE FOCUS LIST:
1. On a live server OnSale equals IsOnSale; the switch is Bundle-only with a real id; Kits stay refused.
   - StoreService.OnSale (106-115) returns true when `PRODUCTS.IsOnSale(pack)`, else `Config.IsStudio and pack.Kind == KITS.BundleKind and type(pack.ProductId) == "number" and pack.ProductId > 0 and player:GetAttribute(...) == true`. With IsStudio false that is false, so OnSale ≡ IsOnSale for every row and the attribute is never read.
   - PackRefusal (119-140) keeps notloaded → Kind ClassKit "disabled" (128-130) → OwnershipRefusal → on sale. With any switch on, a Kit is refused before the on-sale test.
   - promptFrom (142-164) only passes OnSale: Guard (gap 2 s, loaded) → IsId → row exists → PackRefusal → `promptProduct(player, pack.ProductId)`. The ProductId is a real number on both branches, and nothing is granted here.
2. Every DevBundleSale read is under Config.IsStudio or in a Studio-only module; only KitHarness writes it.

   | Site | Guard |
   |---|---|
   | StoreService:114 | inside `return Config.IsStudio and …` |
   | MetaUI:1156-1157 (kitFlags) | `Config.IsStudio and` |
   | MetaUI:2645 | inside `if Config.IsStudio then` (2640) |
   | Wardrobe:211-212 | `Config.IsStudio and` |
   | Wardrobe:1335 | inside `if Config.IsStudio then` |
   | KitProbe:182 | `Config.IsStudio and`; module asserts IsStudio (:930) |
   | WardrobeProbe:277 | Studio-only module |

   - ClassKits holds only the `flags.DevBundleSale` field (:87), filled by callers under IsStudio; MetaUI's bundleOnSale (:1166) reads it through kitFlags.
   - The writes are all in KitHarness (:1016/:1019, :2219, :2289, :2352/:2357/:2390, :2618, :2803), which lives under ServerStorage.VoxelTest and loads only under Main's `if Config.IsStudio`.
3. pricesHeld can be set only through Studio paths: it is assigned only in holdPrices (:1950-1955), which asserts IsStudio first. holdPrices is reachable only through `MetaUI._Test().HoldPrices` (`_Test` asserts IsStudio, :2803) and KitProbe's dep, passed in the Studio Init block (2762-2797). On live, robuxPrice's new first line is never taken.
4. promptBundle fires only from button handlers, and only Store_PromptProduct("Bundle_Champion").
   - Its callers are `onActivated(PriceRow.RobuxButton, …)` (MetaUI:1675-1680, Bundle source only) and `onActivated(ChampionBundleRow.BuyButton, promptBundle)` (:2087).
   - KitProbe's deps do not include it; KitProbe only reads labels (359, 634).
   - The body still has the single FireServer, now guarded by `not bundleOnSale(pack)`, which equals `not IsOnSale` on live.
   - No `PromptProductPurchaseFinished:Connect` exists; the only purchase-finished connect is PassService:294 (pre-existing, server-side, re-checks ownership).
5. The oracle never calls ClassKits: oracleEligible, oracleKitOn, oracleBundleOn, oracleOffer, oracleShows, oracleMode and oracleShelf (428-527) read only PRODUCTS rows, COSMETICS.List, OFFERS, Progression.LevelFor and the record. ClassKits is called only where it is the system under test (shelfPure 1524-1573, roomSourcePure 1975-1993, eligiblePure/eligibleLive 2516-2567).
6. GemPath's stand-in rows never write the shared Packs table.
   - gemPathLive (1264-1271) builds `standRows = table.clone(PRODUCTS.Packs)` and `standRow = table.clone(row)`, sets only `standRow.GemEnabled = false`, then `standRows[FUNDS_KIT] = standRow`.
   - The same holds for Rows controls B/C (882-899) and bundlePrompt's no-id and wrong-id rows (2363-2366, 2383-2386).
7. The Xp pin is restored.
   - pinEligible (571-580) adds Xp through `StatsService._Test.Grant`, only when no A2 rule holds, and only up to `firstXpOf(ChampionMinLevel)`.
   - kitBegin (2210) and bundleBegin (2610) take `metaGrant { snapshot = true }` before the pin and fail closed if it fails.
   - kitEnd (2288-2290) and bundleEnd (2803-2804) clear the switches, then restore the whole kept profile to the Studio store and the session.
   - An Xp Add pays no level reward; those are computed only at match end.
8. No harness ProcessReceipt assignment: the only `ProcessReceipt =` is ReceiptService:82. KitHarness mentions it only in a comment (:108) and reaches grants only through `ReceiptService.Process(receipt)`.
9. Honest copy clean: Meta.ClassKits.Copy (17 strings) has no "% off", value, deal, save, bonus, limited, timer, ends, today, now or last-chance wording (the only "only" hits are two "Studio only" comments). The bundle row reads "Champion Bundle" / "250 Gems, the Champion Hat and the Champion Cape. One per account." (a stated limit). No timer anywhere.

ALSO CHECKED:
- 3-argument PackRefusal callers behave as before: with `onSale == nil`, `selling = PRODUCTS.IsOnSale(pack)` (:135) in the same order.
  - KitHarness Ledger: 958-983.
  - C46: `refuse(pack, fresh, true)` at MetaHarness:2513-2521 and `_TestPrompt("Starter")`.
  - C47's stand-in rows carry no Kind, so OnSale is IsOnSale even with the switch on.
- The MetaUI bundle price never shows 0 or a stale preview. kitView (1240-1244) returns nil for a Kit; PreviewRobux only in ShopPreview (Studio-guarded); `robuxPrice(pack.ProductId)` only when bundleOnSale; else nil. `robux <= 0 → nil` follows, and the row and the sheet show only with a price. On live this is identical to the old offerRobux path; the price comes from the GetProductInfo session cache, and Roblox's window shows the authoritative price.
- Rows as shipped: 8 × `GemEnabled = false`, 0 × `= true`; Kit blocks carry no ProductId and no `Enabled = true` (the one "ProductId" match inside them is a comment); Bundle_Champion `Enabled = false`, `ProductId = 3730470072`. The MetaConfig diff changes comments and adds one string key only.
- A live player's experience today is unchanged (IsStudio false, rows off):
  - StoreService: OnSale ≡ IsOnSale.
  - ClassKits: devBundle false.
  - MetaUI: kitFlags.DevBundleSale false; bundleOnSale ≡ IsOnSale; pricesHeld false; the new connect is in the Studio block.
  - Wardrobe: the flag is false, the connect is in the Studio block, and Theme.Wardrobe is IS_STUDIO.
  - The probes and KitHarness are never loaded live.
  - So the Shop, the Classes hall and the room render and behave exactly as at HEAD 1cebff32.

KID SAFETY:
- Paid grants only in ProcessReceipt (ReceiptService:82, unchanged, count 1). The switch changes only whether Studio may prompt and grants nothing; ByProductId[3730470072] finds the bundle row whether it is on or off.
- PolicyService not applicable (fixed contents, no roll, no trading; PolicyGate untouched; CrateService still covers spending the bundle's Gems where paid random items are restricted).
- Free text none (no UI instance changed, no TextBox).
- Client-supplied amount/reward/position/outcome none (Store_PromptProduct carries a pack key; the server picks the ProductId from its own row).

VERIFIED CORRECT:
- Security:
  - the live prompt path is equivalent in behaviour;
  - the Studio branch is fenced by IsStudio, Bundle Kind and a real id;
  - a client cannot set the switch for the server (client-written Player attributes do not replicate);
  - A2 stays display pacing on the server, as Risk Areas accepts.
- Data: no schema change; every harness store write is pcall'd UpdateAsync with retry; snapshot and restore cover the whole profile; the Studio store is separate from live.
- Lifecycle:
  - the new connections are one-time and Studio-only (MetaUI:2645; Wardrobe:1335 through `connect`, released with the room's other connections);
  - KitProbe's `restoring()` puts back ShopPreview, the Source rule and the price hold under pcall even when a reading errors, which fixes the error-path gap noted in K2 round 1.
- Cross-system:
  - client and server agree on the switch rule (MetaUI bundleOnSale ↔ StoreService.OnSale);
  - ClassKits.Flags is extended compatibly, and WardrobeHarness's explicit flags omit the new field, so C133 is unchanged;
  - kitJudge compares the client's saleState with the server's.
- Conventions: `--!strict`; the switch name lives in Meta.ClassKits.DevBundleSaleAttribute; the header docs describe the Studio seam; no magic numbers outside test constants.
- Not confirmed (the K3a play run and C151 with Aiden):
  - C150 Shelf on C150ShelfShipped (mode off; preview and sourceAlways apply) and C150ShelfSale (mode on; release1 and priceHeld apply), with the room expectation from correction 1 (Title locked 8). If the probe's own GetProductInfo fails, the oracle expects the Champion row hidden and Shelf passes on preview instead of priceHeld; the live-price proof is C151 Price, which requires `priced`.
  - C151 Prompt, Price, Eligible, Purchase and Once on Aiden's real Studio test purchase (he sees a second CHAMPION BUNDLE banner as Once's control, correction 2).
  - The K3a rehearsal with both switches on (C53 shop half, C94, C97, C100, C130, C133).
  - C31, C46, C47.
  - R2-K2-ASPECT under the UIGridLayout (playtester).

WAITING ON AIDEN:
- None new from this review. The K3 spec's four asks are for the Game Master to record: ask 45 made concrete (the ~35-minute session and the one Studio test purchase); save after K3a is proven; the Champion product icon upload after Slice 10 (or ship the default); the Release 2 Alt+P after K3b (live_publish).

FIX ORDER: n/a

VERDICT: PASS

---
GAME MASTER DECISION (2026-11-12): accepted. K3a passes review. Next: roblox-playtester Tests 1-8, the luau-scripter play run (C150 amended, C31, C46, C47, C130, C133 and the K3b rehearsal with both switches), computer-player walkthrough Part 1, then Part 2 with Aiden (C151, ask 45), then Aiden saves. All need a PC with no game in front.
