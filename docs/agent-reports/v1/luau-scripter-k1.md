=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", build step K1 (Class Kits, server half)
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k1.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits.md + T-Interactive/games/voxelwars/reports/v1/game-master-class-kits-amendments.md (A1-A4; A4 applied where they disagree)
Mode: E cross-cutting
Task: K1, the server half of the Class Kits (Gems only, A4): MetaConfig rows and types, ClassKit_Buy, GrantOps flag, Kit refusal on the Robux path, ClassKitService and its Main wiring, and KitHarness's six server marks.

SCRIPTS CREATED:
- ServerScriptService.Server.Services.ClassKitService (ModuleScript, 272 lines). The Kit system: the ClassKit_Buy Gem path (META GUARD, IsId, Kit row, GemRefusal, one StatsService.Apply); pure GemRefusal / GemOps / MissingOps / ReconcileOps; Reconcile at every "load"; the Offers view field; a boot warn for an Owns id with no Cosmetics row; the Studio hooks _TestBuy and _TestReconcile.
- ServerStorage.VoxelTest.KitHarness (ModuleScript, 1341 lines). C150's server marks Rows, Ledger, Live, Class, GemPath and Reconcile, each running its control inside the mark. Commands kitBegin, kitGems, kitGemPath, kitReceipts, kitTally and kitEnd, plus check C150 and the KitMarks attribute. KitHarness.PureMarks() is the Edit-mode entry point. Hidden and RoomSource are reserved for K2 and reported as "not built (K2)", so C150 cannot pass before K2.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2819 -> 3232 lines) [rewrite: one Source assignment built from 13 plain-find insertions; existing lines byte-identical]
  - Type fields: CosmeticRow gains Source and ClassId. PackRow gains Kind, ClassId, OwnsClasses, NeedsClass, GemPrice, GemEnabled and Reconcile.
  - isGemOnSale beside isOnSale, exposed as Products.IsGemOnSale.
  - 8 Kit rows ClassKit_Brawler ... ClassKit_Tank (Kind "ClassKit", GemPrice 220, GemEnabled false, Enabled false, no ProductId / PreviewRobux / DuplicateGems, Reconcile true). Tank has NeedsClass "Tank". Brawler has neither OwnsClasses nor NeedsClass. The other six have OwnsClasses { ClassId }, so Forager skips its Level 10 gate.
  - Bundle_Champion: ProductId 3730470072, Gems 250, PreviewRobux 199, Owns hat and cape, OwnedFlag Bundle_Champion, Enabled false, Reconcile true.
  - Products.ClassKitOrder, ClassKitByClass (filled in a loop after ByProductId) and BundleKey.
  - Meta.ClassKits { Kind, BundleKind, DevSaleAttribute = "DevKitSale", Copy } and Meta.Offers { ChampionMinLevel = 10, ChampionAfterPurchase = true }.
  - Remote.Gaps.ClassKit_Buy = 1.
  - 18 cosmetic rows, all Epic, Crates NONE, InIndex false, ProductOnly true, with Source set:
    - Head_ChampionHat (after the Head rows) and Cape_Champion (after Cape_Starter), both #2E4A9E;
    - 8 Kit titles after Title_Starter (Scrapper, Site Boss, Lamplighter, Trailblazer, Squire, Hedgewalker, Lifeline, Bulwark);
    - 8 Outfit_<Class>_<Name> rows carrying product fields only (Slot "Outfit", ClassId). "Outfit" is not added to Meta.Slots, so normalize writes no Equipped.Outfit.
  - One PRICING header line.
- ReplicatedStorage.Shared.Net (ModuleScript, 144 -> 146 lines). Adds "ClassKit_Buy" to the base NAMES and a header line. [surgical, 2 insertions]
- ServerScriptService.Server.Services.ReceiptService (ModuleScript, 78 -> 86 lines). PackGrant gains OwnedFlag. GrantOps(pack) adds `Own Cosmetics OwnedFlag` only when the flag is set and not already in Owns. There is no class branch and no duplicate branch, and the signature stays GrantOps(pack). The header gains 3 lines. grant(), Process and the single ProcessReceipt assignment are unchanged. [rewrite; diff against the mirror = exactly those lines]
- ServerScriptService.Server.Services.StoreService (ModuleScript, 149 -> 169 lines).
  - New pure OwnershipRefusal(pack, profile): "owned" (flag) or "classfirst" (NeedsClass not owned).
  - PackRefusal order is now notloaded -> Kind == Meta.ClassKits.Kind gives "disabled" -> OwnershipRefusal -> IsOnSale gives "disabled".
  - There is no "busy" refusal. The Starter, Gem packs and C47 stand-ins behave exactly as before.
  - [rewrite; diff = header, KIT_KIND, OwnershipRefusal, PackRefusal body]
- ServerScriptService.Server.Main (Script, 214 -> 216 lines). Adds the ClassKitService require after StoreService, `ClassKitService.Init()` right after `StoreService.Init()`, and "ClassKit ->" in the boot-order comment. [surgical, 3 insertions]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4179 -> 4189 lines) [surgical, 3 edits]
  - (a) KitHarness.Init next to GearHarness, inside a pcall that only warns, so a KitHarness fault cannot stop MetaHarness.Init halfway.
  - (b) A header line.
  - (c) C33 counts unseen Head ids only where `row.InIndex ~= false`, the Index's own rule (IndexService.UnseenCount). Without it, C33 fails for good once the tester owns the product-only Champion Hat.

REMOTES:
- ClassKit_Buy (RemoteEvent, client->server, payload: kitKey: string, a Products.Packs key). Fired by: no client file yet. K2 ships the callers (MetaUI KitCard_<Class>.GemButton and LockerPanel.WardrobeOffer's Gem button). Handled by ServerScriptService.Server.Services.ClassKitService.
  - Until K2 the only way to reach it is a crafted client, and live it refuses every key with "disabled": GemEnabled is false, and DevKitSale is read only under Config.IsStudio.
  - Validation order: RateLimiter.Guard("ClassKit_Buy", loaded, hub): gap 1 s, player present, "notloaded", "inmatch". Then RateLimiter.IsId (string, 1-32). Then the row exists with Kind "ClassKit" (else silent). Then GemRefusal: owned, classfirst, disabled, funds (+ short, currency).
- Store_PromptProduct (RemoteEvent, client->server, payload: packKey: string). Existing; fired by StarterPlayer.StarterPlayerScripts.Controllers.MetaUI (button handlers only); handled by ServerScriptService.Server.Services.StoreService. Every Kit key now answers "disabled" for good, and no prompt happens.
- Meta_Result (RemoteEvent, server->client, payload: kind, data). Existing. New payloads:
  - `Bought { classKit, spend, currency, owns, classes? }`, where classes lists only classes the buy added;
  - `Error { code, classKit, short?, currency? }`.
  - Fired by ClassKitService through StatsService.Result; handled by Controllers.Meta / Rewards (Rewards' Kit copy is K2).
- Profile_Sync (RemoteEvent, server->client, payload: view). Existing; it gains `Offers = { Purchased: boolean }` (ClassKitService view field). Controllers.Meta caches the view and nothing iterates its keys, so no client change.

INTERFACE CONTRACT:
- Attributes:
  - DevKitSale (boolean, Player): set by KitHarness (kitBegin on, kitEnd off; Studio only). Read by ClassKitService.GemOnSale only under Config.IsStudio, and by MetaUI in K2 under the same guard.
  - Pass_ClassKit_<Class> x8 and Pass_Bundle_Champion (boolean, Player): set by PassService.Publish, with no code change (it mirrors every pack's OwnedFlag). Read by MetaUI in K2. No client reads them today.
  - KitMarks (number, ServerStorage.VoxelTest): set by KitHarness.
  - Check_C150 (boolean, ServerStorage.VoxelTest): set by BotHarness `check`.
- Config keys:
  - Products.Packs.ClassKit_<Class> = 8 rows. Each has Kind "ClassKit", GemPrice 220, GemEnabled false, Enabled false, Placeholder false, Gems 0, Reconcile true, OwnedFlag = Key and Owns = { outfit, title }.
  - Products.Packs.Bundle_Champion = { Kind "Bundle", Gems 250, ProductId 3730470072, PreviewRobux 199, Owns { Head_ChampionHat, Cape_Champion }, OwnedFlag "Bundle_Champion", Enabled false, Placeholder false, Reconcile true }
  - Products.ClassKitOrder = the 8 keys in Classes.Order; Products.ClassKitByClass (derived); Products.BundleKey = "Bundle_Champion"; Products.IsGemOnSale = isGemOnSale
  - Meta.ClassKits.Kind = "ClassKit"; .BundleKind = "Bundle"; .DevSaleAttribute = "DevKitSale"
  - Meta.ClassKits.Copy = ComesWith, IncludesClass, OwnsClass, NeedsClass, HonestUnlock, KitButton, KitOwned, TryOn, GemPrice "%d Gems", ShortGems "%d more Gems needed", GetGems "Get Gems", SectionTitle. The spec's Duplicate is dropped because there are no DuplicateGems under A4.
  - Meta.Offers.ChampionMinLevel = 10; Meta.Offers.ChampionAfterPurchase = true
  - Meta.Remote.Gaps.ClassKit_Buy = 1
- Authority: the server owns:
  - the price (GemPrice row) and the contents (Owns, OwnedFlag, OwnsClasses);
  - every refusal and its order;
  - the Gem charge and the grant, in one in-memory Apply with no yield between the refusal and the grant;
  - the Robux grant, in ProcessReceipt only;
  - Reconcile. Cosmetics only, never Gems or classes, and only ids whose row is ProductOnly, in no chest, not Free and has Source == the row's Key.
  - The client sends only a pack key.
- Decisions taken here (the reviewer may overrule):
  - (1) The Kit titles carry Source = their Kit, per the task line and A1's single show rule; the spec had titles without Source.
  - (2) Placeholder = false on all 9 rows, because Aiden's prices are final.
  - (3) PackRefusal's explicit Kind guard means an owned Kit also answers "disabled" on the Robux path. A4 asks for "disabled" on all eight keys.
  - (4) GemOps owns only classes the player lacks, and Bought.classes lists only those, so the K2 toast never says "+ the Knight class" to an owner.
  - (5) MissingOps adds the Source == Key guard on top of the spec's three.
  - (6) C150's one real Gem buy goes through ClassKitService._TestBuy, which is the real handler minus the remote hop. K2's click exercises the hop.
  - (7) The Live mark uses the real ReceiptService.Process with ProductId 3730470072. The bundle row is in ByProductId while disabled, so the spec's "after K3" variant already runs.

INSTANCES CREATED:
- None. The Edit-mode check used a nil-parented clone tree ("KitSandbox"), destroyed inside the same call. It was never parented to the DataModel, and no ReplicatedStorage.Remotes was created in Edit (checked afterwards).

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged; relative to T-Interactive/games/voxelwars/, as foreman.json's dataSchemaFile)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Method: each file was authored in a scratch copy of the mirror, StyLua-checked (0 dirty) and Selene-checked (0 findings), then written to Studio.
  - Each write chunk first proved the Studio Source still had the mirror's djb2 (abort otherwise), then returned bytes, djb2 and lines. All 8 matched the local file exactly:
    - MetaConfig 109453 / 711004521 / 3232
    - Net 4937 / 4239559536 / 146
    - ReceiptService 3331 / 2982299489 / 86
    - StoreService 5439 / 4154324176 / 169
    - ClassKitService 9177 / 2058063052 / 272
    - Main 7775 / 4149395413 / 216
    - MetaHarness 133529 / 1047393323 / 4189
    - KitHarness 43753 / 4062282467 / 1341 (written in 3 chunks; the hash of the whole proves head and tail)
  - A final pass re-hashed all of them together with StatsService and found all matching, --!strict on line 1 and the expected ClassNames.
  - script_read of the tails of ClassKitService (255-272) and KitHarness (1330-1341) ends in `return ClassKitService` and `return KitHarness`.
- [ ] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - ClassKit_Buy has no client caller until K2, by the task's scope. It is neither SERVER-ONLY nor dead: it refuses everything live, and K2 ships the callers.
  - Store_PromptProduct, Meta_Result and Profile_Sync are unchanged in shape.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (script_grep "ProcessReceipt =" -> ReceiptService line 82 only)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - ClassKit_Buy: Guard -> IsId -> Packs row with Kind "ClassKit" -> GemRefusal. Junk input produces no ops and no result (GemPath records part now; the live part is in the play list below).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3
  - The only new write is KitHarness `pcall(store.UpdateAsync, store, "p_" .. id, ...)` in a Config.Stats.RetryAttempts loop (Studio store only).
  - StatsService.luau is byte-identical: djb2 1721791440 = mirror, and schema-guard reports v3 with hash ac396a5502ad4479 = the snapshot (stage v447).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Prices, gaps, copy and Kind strings are MetaConfig rows; harness constants are named.
- [x] Instances proved with search_game_tree / inspect_instance (done with an execute_luau tree walk: ClassKitService and KitHarness present with ClassName ModuleScript at the stated paths, 131 scripts in the place = 129 + 2, no stray sandbox, no Remotes folder in Edit)
- [x] get_console_output clean (or: <n> lines, listed under ISSUES): nothing from this run. The lines present predate it: an AssistantCommand "BodyHeightScale" and an "Arena0_BedWars" lookup from earlier sessions' chunks, plus an old play session's ready lines.
- Gate (Foreman mirror-gate on a scratch copy of the game folder holding the edited 131-script mirror; the repo's reports were not touched): PASS, 0 findings.
  - remote-audit 0 (handlers 0, callers 30: see ISSUES #1)
  - exploit-lint 0, content-lint 0
  - schema-guard 0 (v3, ac396a5502ad4479 = previous)
  - selene 0, stylua 0 dirty
- Marks run in Edit (KitHarness.PureMarks() on fresh clones of Shared, Server and KitHarness; real config, real pure functions, StatsService._Test stored records):
  - Rows: PASS. 8 Kits, 0 problems. Stand-in outfit in a chest caught=true, stand-in Kit Enabled caught=true; control failed as expected.
  - Ledger: PASS. Bundle granted/already/granted, +250 Gems a receipt. Kits refused disabled 8/8 (owned and unowned records). Control (Release 1 GrantOps) failed as expected.
  - Class: PASS. Owning Knight: -220 Gems, Gold +-0. Medic added. ClassKit_Tank classfirst. Control (GemOps + the 4,500 Gold unlock) failed as expected.
  - GemPath (records part): PASS. funds, disabled, notloaded, classfirst and owned all read right. Control (no funds check) failed as expected.
  - Reconcile (records part): PASS. Stand-in id added, chest id refused, non-owner untouched; the real rows give back exactly Title_Squire. Control failed as expected.
- Regression and "nothing live changes" probe (Edit, same sandbox), all ok:
  - C31: GrantOps { Gems = 100 } is one Add.
  - C46: Starter GrantOps is unchanged (3 ops); refusals nil / owned / notloaded.
  - C47: stand-ins NoId, BadId and Off all "disabled"; ByProductId holds 6 rows (4 Gem packs, Starter, bundle), none a Kit and none with id 0.
  - The Bundle's GrantOps is Add 250 plus hat, cape and flag.
  - Products.Order is unchanged. No Kit is on sale on either path; the bundle is not on sale.
  - All 18 new rows are product-only, InIndex false, in no chest pool. The Index total is still 44 (C40). "Outfit" is not a slot or a Locker tab. The Locker shows 0 new rows to a non-owner.
  - Normalize keeps the rowless flags and an owned Kit title, unequips an unowned Champion Hat and writes no Equipped.Outfit.
  - A record without flags reconciles nothing.
- What I checked for "nothing a live player sees", in the mirror:
  - The Locker: MetaUI:927 hides ProductOnly unless owned, and LockerTabs has no Outfit tab.
  - The Index: MetaUI:1177 and IndexService.Entries/UnseenCount skip InIndex false, so the badge cannot count the new rows.
  - The Shop: it renders Order, Starter and Passes only; no client iterates Packs except MetaUI.packOf (source text for owned ids).
  - Chest pools: CrateService.Pool needs a crate in Crates.
  - The Store rotation, Index rewards, BotLooks/NpcLooks/HubBots.Looks: Rows checks all of them.
  - ChestCutscene's preload finds no template for the new ids, so it adds nothing.
  - Pass_* attributes: new false attributes, which no client iterates.
  - Profile_Sync: Offers is cached, not iterated.
- Needs play, not run (Aiden's rule for this run: no play session). For the Game Master later, with no game on Aiden's PC, Studio drawing and the DevPlayLock claimed:
  1. Start play, then wait for the player attribute ProfileLoaded true.
  2. Server datamodel: `local H = game:GetService("ServerStorage").VoxelTest.HarnessCall`
  3. `return H:Invoke("metaPing")`: expect ok true.
  4. `return H:Invoke("kitBegin")`: expect {"ok":true,"gems":1000} and player attribute DevKitSale true.
  5. `return H:Invoke("kitGemPath")`: expect pass true. It runs funds (short 120, profile unchanged), disabled, classfirst, 6 junk inputs quiet, one real buy (-220, Knight added, Gold unchanged), then owned, and inmatch (starts and stops a harness Duels with 1 idle bot).
  6. `return H:Invoke("kitReceipts")`: expect {"ok":true,"granted":1,"replayed":1,"changedOnReplay":0,"pass":true} and Pass_Bundle_Champion true.
  7. `return H:Invoke("check", { id = "C150" })`: expect pass false only for "KitMarks 6 of 8 ... Hidden=not built (K2) | RoomSource=not built (K2)", with Rows, Ledger, Live, Class, GemPath and Reconcile all "pass". Reconcile's live part also proves the real "load" listener returns Title_Squire.
  8. `return H:Invoke("kitEnd")`: expect ok true (metaGrant restore) and DevKitSale gone.
  9. Regressions: `H:Invoke("check", { id = "C31" })`, then C46 and C47 (any time); C33 and C29 at their usual hub walkthrough steps.
  10. Stop play; get_studio_state shows Edit.
- Output to watch: "[ClassKit] ... has no Cosmetics row" must not appear (the Rows mark already proves every Owns id has a row). "[MetaHarness] KitHarness failed to start" must not appear.
- Nothing saved or published (the MCP cannot). The edits sit in the Team Create session; the next mirror dump picks them up. The hash-matched local copies are under C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work\src-mirror\ and the gate copy under C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\gamecopy\.

ISSUES:
#1 [MEDIUM]: remote-audit cannot see any VoxelWars remote handler
Location: T-Interactive/pipeline/lib/gates/remote-audit.mjs (RE_SERVER_EVENT, RE_CLIENT_FIRE)
Expected: `Net.Get("ClassKit_Buy").OnServerEvent:Connect(...)` counts as a handler for ClassKit_Buy.   Actual: the capture must end in identifier characters, so the `)` before `.OnServerEvent` never matches. The run reports handlers 0 across 131 files, which means R1 and R3 never run on this game (the clean history included).
Impact: a dead or unvalidated handler would pass the gate. Nothing breaks for players today. I did this build's cross-reference and validation by hand (above).
Fix: Game Master (pipeline). Resolve `Net.Get("<Name>")` / `:WaitForChild("<Name>")` refs to the literal as the leaf on both sides, then run tests/gates.test.mjs. Expect a first run to list ClassKit_Buy as R1 until K2.
#2 [MEDIUM]: C52's icon census will report the 18 new cosmetic ids
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe (runC52) judged by ServerStorage.VoxelTest.MetaHarness C52 (`#missing == 0 and #noCell == 0`)
Expected: every Cosmetics row has a Cos_<Id> icon or atlas cell.   Actual: none exist yet for Cos_Title_Scrapper ... Cos_Title_Bulwark, Cos_Outfit_* (8), Cos_Head_ChampionHat and Cos_Cape_Champion. CutsceneProbe's one-case-per-slot list also gains an "Outfit" case, which falls back to the icon card.
Impact: Studio checks only. No live player can see these rows. An owner's Locker card would show no icon until the art lands.
Fix: architect / experience-designer. Slice 10's atlas cells for outfits and Champion items, and title cells (the spec called titles text-only), or an explicit C52 rule for product-only rows. Not touched here: icon lookup is Slice 8a's area.
#3 [LOW]: ClassKit_Buy has no client caller until K2
Location: ServerScriptService.Server.Services.ClassKitService (Init)
Expected: a client fires every handled remote.   Actual: K1 is the server half by scope.
Impact: none live. Every key refuses "disabled" until K3, and DevKitSale is Studio-only.
Fix: luau-scripter in K2. MetaUI KitCard GemButton and WardrobeOffer Gem button fire ClassKit_Buy(key).

WAITING ON AIDEN:
- None new from K1 (prices, the Tank rule, Forager and the title names are all decided, and the bundle's product id is in the row).
- studio_ui: still open from A4 (ask 45). One Studio test purchase of the Champion Bundle after K3 turns its row on; it should grant once and then read OWNED.

TOTAL: 8 scripts (2 created, 6 modified), 9651 lines in the touched scripts (about 2068 added)
READY FOR REVIEW
