<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; hashes and evidence verbatim. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3a build, 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704); Edit throughout; DevPlayLock nil before and after; no play session
Architecture: reports/v1/roblox-architect-class-kits-k3.md (its K3a governs: sections 2-4, Script Modifications, Config, the C150 and C151 tables, Build Order K3a step 1)
Mode: B/E (feature build). No K3b change: every GemEnabled and the bundle's Enabled stay false; Theme untouched.

RESULT: all eight scripts written, read back and gate-clean. The rows stay off for players. PureMarks from a fresh clone passes all 8 pure halves with every control failing first. The scratch mirror-gate passes (remote-audit 0, S2 clean). One spec error found (#1).

SCRIPTS MODIFIED (pre → post bytes/djb2/lines; every pre-hash checked in Studio before writing):

| Script | Pre | Post | Kind |
|---|---|---|---|
| ReplicatedStorage.Shared.MetaConfig | 113297/3940595823/3359 | 113696/1910526095/3365 | anchored |
| ReplicatedStorage.Shared.ClassKits | 4103/120114624/109 | 4540/1569207499/116 | anchored |
| ServerScriptService.Server.Services.StoreService | 5439/4154324176/168 | 6501/1796087618/196 | anchored |
| StarterPlayer.StarterPlayerScripts.Controllers.MetaUI | 93104/1170984840/2804 | 94617/317919905/2842 | anchored |
| Controllers.Wardrobe | 55787/2332456655/1993 | 56002/1704242837/1998 | anchored |
| Controllers.WardrobeProbe | 49096/2891624987/1509 | 49186/1101680677/1512 | anchored |
| Controllers.KitProbe | 25736/4254766813/750 | 33203/2939199446/949 | whole Source, 2 pieces |
| ServerStorage.VoxelTest.KitHarness | 55856/1972860636/1671 | 102420/2339749719/2945 | whole Source, 5 pieces |

- **MetaConfig:** `Meta.ClassKits.DevBundleSaleAttribute = "DevBundleSale"` with the spec's comment; three comments say "until K3b (the Release 2 flip, with Theme.KitArt and Theme.Wardrobe)"; "switch" becomes "switches". No value changes.
- **ClassKits:** `Flags = { DevSale: boolean?, DevBundleSale: boolean?, Rule: string? }`. The bundle branch is `(PRODUCTS.IsOnSale(pack) or devBundle) and ClassKits.ChampionEligible(view)`, where devBundle needs `flags.DevBundleSale == true` and ProductId > 0. Header lines. Ownership is still checked first; the Kit branch is unchanged.
- **StoreService:**
  - `StoreService.OnSale(player, pack)` is exactly section 2: `PRODUCTS.IsOnSale` first, then `Config.IsStudio and` Bundle Kind, a real ProductId and the attribute. On a live server it equals IsOnSale for every row.
  - `PackRefusal(pack, profile, loaded, onSale: boolean?)`: nil means IsOnSale; notloaded, the Kit guard and the ownership refusals still come first.
  - `promptFrom` passes OnSale. Header doc; `KITS` local.
- **MetaUI:**
  - (a) kitFlags adds `DevBundleSale = Config.IsStudio and …`; (b) `bundleOnSale(pack)`;
  - (c) kitView's bundle price: PreviewRobux in ShopPreview, else `robuxPrice(ProductId)` when bundleOnSale, else nil (offerRobux unchanged for the Starter Pack and the passes);
  - (d) promptBundle uses `not bundleOnSale(pack)`;
  - (e) `pricesHeld` (robuxPrice returns nil first while held) and `holdPrices(on)`, which asserts IsStudio, then runs renderAll and refreshOffer; exposed as `_Test().HoldPrices` and as KitProbe's `HoldPrices` dep;
  - (f) the DevBundleSale change connects to renderAll in the Init `if Config.IsStudio then` block; (g) a header line.
- **Wardrobe:** flags() adds DevBundleSale under Config.IsStudio, and the IsStudio block connects it to render. **WardrobeProbe:** flags() parity.
- **KitProbe:**
  - devBundleSaleOn, kitFlags (both switches; champion() uses it) and saleState() = { devSale, devBundleSale, kitsGemOnSale, bundleOnSale, bundleOn, preview, mode };
  - "Hidden" removed (now "unknown reading"); new "Shelf" reading (the spec's real and control shape) and "Bundle" reading (C151Price/C151Owned);
  - the Deps type gains HoldPrices; waitPrice waits up to PRICE_WAIT 4 s while the bundle is on sale on some path (the wait decides nothing);
  - `restoring()` always puts back ShopPreview, the Source rule and the price hold, then closes everything;
  - the evidence-id rule and the prompt-trigger input stamp are unchanged. Read-only: no remote.
- **KitHarness**, spec items 1-12:
  - MARK_NAMES Hidden→Shelf; new evidence constants; BundleMarks;
  - the oracle (oracleEligible/Offer/Shows/Mode/Shelf), built from row fields, Progression.LevelFor and the ledger, never calling ClassKits;
  - shelfPure (6 records × 4 switch states, three controls) and shelfClient;
  - kitJudge, with judged[id] kept for the session; it checks the client's sale state against the server's;
  - Rows: one sale state, plus control C (the Tank Kit's GemEnabled flipped);
  - GemPath "disabled" through `_TestBuy(p, FUNDS_KIT, standRows)`: a table.clone of Packs with a cloned Medic row; the shared Packs table is never written;
  - Live: OnSale, switch off and on, promptedId, the ByProductId[3730470072] check, prompts n of expected;
  - kitBegin: DevBundleSale and the Xp pin via `Op "Add", Path "Xp"`; it refuses while C151 is active. kitEnd clears DevBundleSale before the restore;
  - C151: bundleBegin, bundlePrompt, bundleArm, bundleRead, bundleEnd and check C151; BundleMarks 0-5;
  - `BotHarness.Extend { checkIds = { "C150", "C151" } }`; PureMarks gains Shelf and Eligible; header rewritten;
  - no ProcessReceipt assignment; the only store writes are the existing pcall'd UpdateAsync in forget and metaGrant.
- **How it was written:**
  - Anchored scripts: hash-guarded anchor chunks (pre-hash, unique anchors, post-hash, then Source, with a loadstring compile).
  - Whole-Source scripts: staged in `_G` pieces (pure data, no yield); the commit checked the pre-hash, the assembled bytes and djb2, and compiled before setting Source; the buffer was cleared after.
- **Read-back:** `--!strict` first and `return <Module>` last; the first and last 10 lines of all 8 match the local builds.
- **Unchanged:** BotHarness (96049/77876618) and MetaHarness (134744/1393927827) needed no change. BotHarness.Extend registers any id in checkIds, and its dispatcher writes Check_C151.

REMOTES: none new. Store_PromptProduct is reused, with its on-sale test now StoreService.OnSale. 144 scripts.

INTERFACE CONTRACT:
- DevBundleSale (Player, boolean, Studio only):
  - written only by KitHarness: kitBegin, kitEnd, Live's one-call clear and restore, bundlePrompt, bundleBegin, bundleEnd;
  - read by StoreService.OnSale, MetaUI kitFlags plus the Init IsStudio connect, Wardrobe flags plus the IsStudio connect, WardrobeProbe, KitProbe and KitHarness.
- Config: `Meta.ClassKits.DevBundleSaleAttribute = "DevBundleSale"`.
- Authority: StoreService.OnSale and PackRefusal decide every prompt; grants only in ReceiptService.Process. The switch never skips A2 or ownership, and Kits stay "disabled" on the Robux path.

GREP PROOFS (Edit, after the writes):
- DevBundleSale (comments stripped; script_grep hit its cap, so this was computed in Studio):

  | Script | Reads | Writes | Where |
  |---|---|---|---|
  | StoreService | 1 | 0 | :114, inside `return Config.IsStudio and …` from :110 |
  | MetaUI | 2 | 0 | :1157 under `Config.IsStudio and`; :2645 in the `if Config.IsStudio then` block from :2640 |
  | Wardrobe | 2 | 0 | :212 `Config.IsStudio and`; :1335 in the IsStudio block from :1332 |
  | WardrobeProbe | 1 | 0 | :277 (Studio-only module) |
  | KitProbe | 1 | 0 | :182, also `Config.IsStudio and` |
  | KitHarness | 5 | 9 | the only writer |

  The definition is MetaConfig:1061; ClassKits holds only the `flags.DevBundleSale` field.
- `PromptProductPurchaseFinished`: 1 match, the comment in ReceiptService:12 (unchanged file; 0 code uses).
- `ProcessReceipt%s*=`: exactly 1, ReceiptService:82.
- Rows as shipped (MetaConfig Source text): `GemEnabled = false` ×8, `= true` ×0; Bundle_Champion `Enabled = false` with `ProductId = 3730470072`; 0 Kit blocks with `Enabled = true` or a ProductId.
- Unchanged hashes: StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, Net 4937/4239559536, RateLimiter 2380/3105307771, PassService 9759/3246889215, CrateService 6123/3303191926, PolicyGate 2278/2682984510, Rewards 50417/3295405079, Theme 74025/1713140608, Main 8414/3011824103; ui/32, ui/33, ui/99 untouched; 144 scripts.

PUREMARKS (KitHarness.PureMarks() on fresh nil-parented clones of Shared, Server and KitHarness from 102420/2339749719; 54 modules repointed at the sandbox; Net's Edit-only wait for Remotes replaced in the clone by a stand-in folder; ok=true in 0.30 s; no Remotes left in Edit):
- `Rows pass=true controlFailed=true | 8 Kits, 0 problems; stand-in outfit in a chest caught=true, stand-in Kit Enabled caught=true, stand-in half flip caught=true; control failed as expected`
- `Ledger pass=true controlFailed=true | bundle granted/already/granted, +250 Gems a receipt; Kits refused disabled 8/8; control failed as expected`
- `Class pass=true controlFailed=true | owning Knight: -220 Gems, Gold +-0; Medic added; ClassKit_Tank classfirst; control failed as expected`
- `GemPath pass=true controlFailed=true | 5 refusals read; control failed as expected`
- `Reconcile pass=true controlFailed=true | stand-in id added, chest id refused, non-owner untouched; control failed as expected`
- `Shelf pass=true controlFailed=true | 6 records x 4 switch states, 720 comparisons, 0 disagree; controls disagree: no eligibility 4, SourceAlways 188, Release1 172; control failed as expected`
- `RoomSource pass=true controlFailed=true | 20 product-only rows, 0 in the Index; Release 1 rule outfits 0; control failed as expected`
- `Eligible pass=true controlFailed=true | fresh not/none, level9last not/none, level10first eligible/offer, starterOnly eligible/offer, ledgerOnly eligible/offer, ownerLevel10 eligible/none; control failed as expected`

SCRATCH MIRROR AND GATE (scratchpad\workk3a):
- Dump K3a1794514470 (144 scripts, 18 pages, 0 bad); write-mirror exit 0; all 8 files byte-equal to the local builds; against the A5 mirror, 136 unchanged and 8 changed.
- MIRROR GATE PASSED, blocking 0: remote-audit 0 (handlers 28, callers 53, testRootSkipped 1); exploit-lint 0; content-lint 0; schema-guard 0 (v3, ac396a5502ad4479, S2 clean); selene 0; stylua 0.
- StyLua and Selene clean on all 8. Selene's shadowing warning caught a real bug before any write: a helper named `control` shadowed judgeShelf's `control` table; it was renamed `applyControl`, and `owned` became `ownsId`.

ISSUES:
#1 [MEDIUM]: the spec says Kit titles have no Source; they do, so the 8 titles show locked on the Title chip while the Kits are on offer.
- Location: roblox-architect-class-kits-k3.md section 3 and walkthrough Part 1 step 8 ("Title none").
- Every Kit title row carries Source = its Kit (K1's Rows validator requires it), and Wardrobe's rowsOf uses ClassKits.ShowsInRoom for every slot.
- The oracle follows the spec's own formula, so with DevKitSale on it expects the 8 titles locked. Expected C150ShelfSale room: Outfit 8 locked, Head 1, Cape 1, Title 8 locked.
- Fix: correct the step 8 expectation; no code change.
#2 [LOW]: Shelf's pure matrix "controls disagree in both row states" is read as each control disagreeing at least once over the 24 cells; the switch dimension supplies both effective sale states. The no-eligibility and Release1 controls can only disagree where something is on sale. Counts: 4, 188, 172.
#3 [LOW]: C151 Once's control puts a second +250 and a second "CHAMPION BUNDLE" banner on Aiden's screen at P8. It runs after Purchase's single-Bought count, so the marks are unaffected, and bundleEnd restores everything. Fix: tell Aiden before P8, or move that control to a stored record.
#4 [LOW]: one suspended Edit thread from the first PureMarks attempt ("Infinite yield possible on 'ReplicatedStorage:WaitForChild("Remotes')" at KitSandbox.Shared.Net:136, 20:11:48Z). It holds only a nil-parented sandbox copy until Studio closes. The rerun's Net patch is the recipe.
#5 [LOW]: `PromptProductPurchaseFinished` = 1 is a comment (ReceiptService:12); grep `PromptProductPurchaseFinished:Connect` instead.
Note: during C151 the switches read "mixed" (DevBundleSale on, DevKitSale off), as expected; only the Shelf judge requires a mode other than mixed.

WAITING ON AIDEN: none new from the build (the spec's four asks are the Game Master's to record); the eight edits sit unsaved in Team Create.
TOTAL: 8 scripts modified, 0 created (144 stay); +1,839 lines, mostly Studio-only test code (KitHarness +1,274, KitProbe +199)
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-12, Edit):
- Live hashes equal the report for all 8 scripts. Unchanged: StatsService 40407/1721791440, ReceiptService 3331/2982299489, ClassKitService 9177/2058063052, Theme 74025/1713140608. 144 scripts; DevPlayLock nil.
- Rows (MetaConfig Source): GemEnabled true 0, false 8; Bundle_Champion Enabled false, ProductId 3730470072.
- script_read StoreService 95-170: OnSale exactly as section 2 (IsOnSale first, then `Config.IsStudio and` Bundle Kind, a real id and the attribute); PackRefusal's optional onSale; promptFrom passes OnSale.
- #1 confirmed in the mirror: Title_Squire has `Source = "ClassKit_Knight"` (MetaConfig:1689-1697). The correction is recorded in game-master-class-kits-amendments.md ("K3 corrections" 1); #3 and #5 there too (2, 3).
- Fresh no-yield dump GMk3a1794514661 → write-mirror exit 0; exactly the 8 scripts and the manifest changed. mirror-gate PASSED, 0 findings (reports/v1/gate-k3a.json).
- Sent to luau-reviewer round 7.
