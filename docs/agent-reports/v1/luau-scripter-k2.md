<!-- Filed by the Game Master from luau-scripter's returned message (its harness forbids writing report files). 2026-11-12. Condensed; markers, hashes and evidence verbatim in substance. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 "Wardrobe", build step K2 (Class Kits, client half), 2026-11-12
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Architecture: roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A1-A4) + architecture-wardrobe.md (section 4, the section 7 API, section 8) + experience-designer-wardrobe-board.md (v9)
Mode: E cross-cutting
Task: build K2 in Edit: the ui/32 chunk, MetaUI items (a)-(h) adapted to A1-A4 and 2a, Rewards, KitProbe, KitHarness Hidden and RoomSource, the ui/99 Class Kits block, the scratch mirror and the gate.

RESULT: the Edit-mode half is done. No play session was started: Deadlock was the foreground window at every check (about 10:05 to 10:18 EST, PC idle 0 s), so C150's play-only halves and the play regressions are still to run (ISSUES #1).

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.KitProbe (ModuleScript, 737 lines; 24376 bytes, djb2 752794633). C150's client evidence, Studio only; MetaUI loads it under `if Config.IsStudio`, as it loads WardrobeProbe. `Run:Invoke(id)` returns JSON for Hidden, RoomOutfit, RoomHead, RoomCape and Unprompted; each runs its control inside itself. Read-only, fires no remote. Drives panels through MetaUI's own open, close and press functions and the room through `Wardrobe._Act`, `HideOffer` and `_SetSourceRule`; removes every try-on it makes.

SCRIPTS MODIFIED (pre bytes / djb2 / lines → post; every write checked the pre-hash first; every read-back matched the local file):
- ReplicatedStorage.Shared.MetaConfig: 113308 / 1759945614 / 3354 → 113701 / 1244387289 / 3359 [+5/-0]. Five Meta.ClassKits.Copy keys: Owned "OWNED", Contents "%s · %s title", TitleChip "Title: %s", ClassLink "%s class ›", ToastClass "the %s class".
- ReplicatedStorage.Shared.Theme: 71056 / 1025973360 / 1972 → 72905 / 3163406311 / 2013 [+41/-0]. Theme.ClassKits (Grid.Desk CellSize (0.5,-4,0,500) Ratio 2.7; Grid.Phone (1,0,0,500) Ratio 6; Grid.Padding 8x8; PerkWithKit (0.26, 0.42)); Theme.Phone.ShopPanel rows for `Body.Scroll.KitGrid.KitCard_*` (Title, Contents, ClassLine, TryButton, GemButton). The 1 s grant landing reuses `Theme.Wardrobe.Times.OfferReturn`.
- StarterPlayer.StarterPlayerScripts.Controllers.MetaUI: 69386 / 3183157612 / 2164 → 92007 / 1135844125 / 2780 [18 hash-checked edits, +616/-0, no existing line changed].
  - (a) `kitView` is the one reading behind the Shop cards, the Classes button and the sheet; whether a Kit or the bundle shows is `ClassKits.OfferAvailable` (owned items and ShopPreview also show).
  - (b) Shop: `renderChampion`, `renderClassKits`. (c) Classes: `renderClassKit` shows "Kit" or "KIT OWNED" (inert) and narrows the Perk while the button shows.
  - (d) TryButton and ClassKitButton call `openOffer`; both Gem buttons call `buyKit`, which holds the only `Net.Get("ClassKit_Buy"):FireServer(key)`; the Champion row's BuyButton and the sheet's RobuxButton call `promptBundle` → `Store_PromptProduct("Bundle_Champion")`.
  - (e) `sourceText` uses `ClassKits.SourceLine` for rows with a Source. (f) not duplicated (2a's `ShowsInRoom` and `ActionCase` do it).
  - (g) `openOffer(source, key, from?)` calls `Wardrobe.OpenOnto`; without the room it opens the Shop and scrolls to the card.
  - (h) `Wardrobe.SetOfferHook({ Fill, Clear })`: OfferName, OfferLine, Chip1-3 (Owned or rarity states), Chip4 hidden; Kit sheet GemButton "220 Gems" (Disabled when the class is missing, Short when short of Gems, else AffordableGems, OWNED once owned); bundle sheet RobuxButton at the live price only (hidden until it loads, never 0); AltLink "Tank class ›" (`LeaveTo` Classes) or "Get Gems" (wipe to the Shop at GemsTitle; the sheet comes back when a Gem pack lands or the Shop closes); grant landing on Profile_Sync reads Owned, plays the Wear sound, returns to the list after `OfferReturn`.
  - (i) not built: 2a's `Wardrobe._SetSourceRule("Release1")` is the RoomSource control.
  - Studio-only re-render on DevKitSale and ShopPreview changes. Nothing opens an offer by itself; nothing runs on a purchase-finished signal.
- StarterPlayer.StarterPlayerScripts.Controllers.Rewards: 48611 / 1251392857 / 1702 → 50417 / 3295405079 / 1752 [+55/-5]. `ERROR_TEXT.classfirst` "Unlock that class first"; funds with `short` and Gems shows "%d more Gems needed"; a `data.classKit` toast (pack Name; outfit, title and "the <Class> class" per class added; Spend); `packContents` skips "0 Gems". No busy text, no duplicate branch.
- ServerStorage.VoxelTest.KitHarness: 43859 / 754944267 / 1343 → 55856 / 1972860636 / 1671 [+335/-7]. Hidden = `hiddenPure` (Config) + `hiddenClient` (C150Hidden, plus C150HiddenClasses and C150Unprompted); RoomSource = `roomSourcePure` + `roomSourceClient` (C150RoomOutfit, C150RoomHead, C150RoomCape); each mark passes only when its control failed; both added to `c150()` and `PureMarks()`; `CLIENT_MARKS` and "not built (K2)" gone; stores `deps.Evidence`.
- Unchanged: StatsService (40407 / 1721791440, SCHEMA_VERSION 3), ReceiptService, StoreService, ClassKitService, CosmeticService, PolicyGate, Wardrobe and every 2a file (base dump vs post-write dump: only the six files above changed).

REMOTES:
- ClassKit_Buy (RemoteEvent, client→server, kitKey string): fired by MetaUI `buyKit`, the single literal FireServer (MetaUI:1375), from KitCard_<Id>.GemButton and WardrobeOffer.PriceRow.GemButton; handled by ClassKitService.
- Store_PromptProduct (client→server, "Bundle_Champion"): MetaUI `promptBundle` (ChampionBundleRow.BuyButton, WardrobeOffer RobuxButton), only when on sale, not owned, not a preview; StoreService; grants only in ProcessReceipt.
- Meta_Result and Profile_Sync (server→client): existing; K2 reads Bought{classKit} and Error{code, short, currency}, and lands the grant on Profile_Sync.
- No new remote.

INTERFACE CONTRACT:
- DevKitSale (boolean, Player; KitHarness sets it): read by MetaUI `kitFlags`, KitProbe `devSaleOn`, ClassKitService and 2a's Wardrobe, each under `Config.IsStudio and`; ShopPreview (Studio) read by MetaUI, set and restored client-side by KitProbe for the Hidden control; KitKey (string) on KitCard_<Id> from ui/32.
- Authority: the server owns price, contents, every refusal and grant; the client sends a pack key only; cards and the sheet change only on Profile_Sync.
- Deviation: ClassKitButton sits at the right of the Perk row (56x50 at 772) instead of narrowing the card's BuyButton (the bottom row has no room for a second 44 px button); the Perk narrows while it shows. ui/99 confirms no overlap, targets ≥ 44 px, text ≥ 14 px.

INSTANCES CREATED (ui/32 chunk, repo T-Interactive/games/voxelwars/ui/32-class-kits.luau, 12915 bytes, djb2 2554819726, run once in Edit, all saved hidden):
- StarterGui.HubPanels.ShopPanel.Body.Scroll.ChampionBundleRow (43 descendants), KitsTitle, KitGrid (322 descendants: UIGridLayout + UIAspectRatioConstraint, 8 KitCard_<Id>, 16 card buttons); 8 × ClassesPanel.Body.ClassCard_<Id>.ClassKitButton (88 instances).
- Shop LayoutOrders: StarterPackRow 10, ChampionBundleRow 11, PassesTitle 20 … FeaturedCard 70, KitsTitle 80, KitGrid 90, Footer 100. TextBoxes in the place: 0.

VERIFICATION (scripter):
- Each write returned bytes, djb2, line 1 `--!strict` and the last line `return …`, equal to the local file; all six pass the Luau compiler (compile only), Selene 0, StyLua clean.
- C150 in Edit (KitHarness.PureMarks on nil-parented clones, service lookups pointed at a sandbox): all 7 Edit-runnable marks pass with controls failed. Rows 8 Kits 0 problems; Ledger bundle granted/already/granted, Kits refused disabled 8/8; Class -220 Gems, Gold unchanged, Medic added, Tank classfirst; GemPath 5 refusals; Reconcile pass; Hidden (Config half) 0 product-only rows shown, line rule 8 of 8 outfits; RoomSource (Config half) 20 product-only rows, 0 in the Index, Release 1 rule 0 outfits. Live and the client halves of Hidden and RoomSource need play.
- Regressions in Edit: C31 pure (GrantOps{Gems=100} 1 op), C46 pure (Starter 3 ops; ledger granted/already/granted; Gems 100 then 200; flag set), C47 pure (stand-ins NoId, BadId, Off all "disabled"; ByProductId 6 rows), C133 PureMarks (Rows, Shots, Sources pass, controls failed). In play: not run.
- ui/99: 48280 / 2122873033 → 60076 / 1434522035 (+ header comment and the kits() block). PASS (run as two chunks; the transport refused the 48 KB chunk twice). Existing runs unchanged (crowding and TrainingHud PASS; the room block PASS with its control flagged; ShopPanel 15/24 and ItemShop 44 issues are the known out-of-scope 2a ISSUES #10). Class Kits block: kits PASS, control flagged, text floor 14 px; Phone772 8 KitCards 669x112, TryButton 107x56, GemButton 107x56, bundle BuyButton 157x50, ClassKitButtons 56x50, issues 0; Phone844 734x122, 117x61, 117x61, 172x55, 61x50, issues 0; Desk 433x160, 130x48 and 134x48, 205x66, 73x52, issues 0.
- Scratch mirror (Studio dump K2d1794496543, 144 files) byte-identical to the prepared files; mirror-gate on a game copy: MIRROR GATE PASSED, 0 findings.

ISSUES:
#1 [MEDIUM]: play-session proofs not run (Deadlock in front at three checks). C150 proven in Edit only (KitMarks 8 of 8 needs play); C133 13/13 and the play runs of C46, C47, C31 not re-proved. Run sheet: claim DevPlayLock "k2 <os.time()>", start play, wait for ProfileLoaded; Server: session-only ReplicatedStorage.TestCall (clientEvidence); Client: KitProbe Hidden and Unprompted → C150Hidden, C150Unprompted; Server: kitBegin; Client: RoomOutfit, RoomHead, RoomCape → C150RoomOutfit/RoomHead/RoomCape; Server: kitGemPath, kitReceipts, check C150 (KitMarks 8, controls=8/8), check C31, C46, C47, kitEnd; then C133 (t133Begin … t133End, 13/13); destroy TestCall, stop, clear the lock; after a chunk-driven room close set the camera in a task.delay.
#2 [MEDIUM]: offer sheet chips on phones run under the Gems/Robux button (StarterGui.HubPanels.LockerPanel.WardrobeOffer.Chips is full width (1,-16); Chip3's State label lands under the 196x56 button; ui/99 "Chips runs to y 380"). Only once Kits are on sale. Fix: ui-designer / experience-designer, a Collapsed/Expanded Elements row for "WardrobeOffer.Chips" (e.g. Size UDim2.new(1,-228,0,144)) judged in the room() block.
#3 [LOW]: remote-audit cannot see `Net.Get("X")` callers or handlers (T-Interactive/pipeline/lib/gates/remote-audit.mjs RE_CLIENT_FIRE and RE_SERVER_EVENT; K1 #1 still open), so R1 and R3 never run on VoxelWars. Fix: Game Master (pipeline).
#4 [LOW]: WardrobeProbe:275 (2a) reads DevKitSale without a literal `Config.IsStudio and` (the module is Studio-only: its Init asserts IsStudio and MetaUI requires it under IsStudio). Fix: one-line guard if the reviewer wants the literal rule.
#5 [LOW]: walkthrough step 9 cannot happen as written under A4 (roblox-architect-class-kits.md PLAY-TEST WALKTHROUGH): the Tank GemButton is Disabled and fires nothing; a tap shows "Needs the Tank class first" locally; the server's classfirst refusal is proven by `kitGemPath`. Fix: Game Master, update step 9.
#6 [LOW]: no icons yet for the 18 product-only items (Cos_Title_*, Cos_Outfit_*, Cos_Head_ChampionHat, Cos_Cape_Champion; ChampionBundleRow Icon2 and Icon3; K1 #2). Fix: art / Slice 10 atlas.
#7 [LOW]: Studio tool notes: two threads from the first sandbox attempt wait forever on a nil-parented clone's "Remotes" until Studio restarts (they touch nothing in the DataModel); chunks that yield while Studio sits behind a game fail with "Target is not reachable", so the mirror dump ran without task.wait.

WAITING ON AIDEN:
- studio_ui: ask 45 is still open (one Studio test purchase of the Champion Bundle once K3 turns its row on). Nothing new from K2.
- The edits sit unsaved in the Team Create session; the MCP cannot save or publish.

TOTAL: 6 scripts (1 created, 5 modified), about 1789 lines added, plus ui/32-class-kits.luau (new) and ui/99-mobile-check.luau (updated)
READY FOR REVIEW

---
GAME MASTER VERIFICATION AND DECISIONS (2026-11-12, Edit):
- list_roblox_studios: same studio_id; get_studio_state Edit. Live hashes: MetaConfig 113701/1244387289, Theme 72905/3163406311, MetaUI 92007/1135844125, Rewards 50417/3295405079, KitProbe 24376/752794633, KitHarness 55856/1972860636; StatsService 40407/1721791440 (byte-identical); Wardrobe, WardrobeStage, WardrobeProbe, ViewModel, CutsceneProbe, KitAssets, ClassKitService, ReceiptService, StoreService, CosmeticService, PolicyGate unchanged. Every file starts `--!strict`. 144 scripts; 0 TextBox; DevPlayLock nil; no TestCall / _ScripterProbeBridge / AgentHelpers / KitSandbox in the DataModel.
- script_grep: `Net.Get("ClassKit_Buy"):FireServer(key)` once (MetaUI:1375, inside `buyKit`, after the Preview/Owned/OnSale/Blocked returns); `ProcessReceipt =` only ReceiptService:82; no TODO; no bare wait(. MetaUI:1147 `kitFlags` reads the DevKitSale attribute (through KITS.DevSaleAttribute) as `Config.IsStudio and …`. MetaUI ends `return MetaUI` (2780).
- Tree: Shop Scroll order StarterPackRow 10, ChampionBundleRow 11, PassesTitle 20 … KitsTitle 80, KitGrid 90, Footer 100; ChampionBundleRow, KitsTitle and KitGrid Visible false; 8 KitCards (KitKey ClassKit_Brawler … ClassKit_Tank), 0 visible; KitGrid 322 descendants; 8 ClassKitButtons, 0 visible. Repo ui/32-class-kits.luau 12915/2554819726 and ui/99-mobile-check.luau 60076/1434522035 match the report.
- Mirror: my own dump chunk failed ("Target is not reachable", the yields while Studio is in the background; it printed only the manifest and two pages). Instead I compared a live path|class|bytes|djb2|enabled list of all 144 scripts with the scripter's Studio dump K2d1794496543: 144 of 144 identical. write-mirror from that dump into src-mirror (exit 0; changed exactly MetaConfig, Theme, KitHarness, MetaUI, Rewards and the new KitProbe). mirror-gate: MIRROR GATE PASSED, 0 findings (remote-audit 0 with handlers 0 / callers 30, i.e. #3 still blind; schema v3 ac396a5502ad4479 = previous); saved as reports/v1/gate-k2.json.
- DECISION: accepted for review. #1 stays open (the play half of C150 and the regressions run after review, with no game in front and the display awake). #2 goes to ui-designer in step 4b. #3, #4, #6, #7 to the buglist as LOW. #5: walkthrough step 9 is read under A4 (disabled button, local class line, no remote); the computer-player brief says so.
