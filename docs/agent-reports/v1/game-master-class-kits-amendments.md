# Class Kits: Game Master amendments (2026-11-11)

These amend `reports/v1/roblox-architect-class-kits.md` (commit 854dea50). They settle three questions the dressing-room session raised (its issues #10 and #11, plus the Champion reading) after folding the Kit contract into `reports/v1/experience-designer-wardrobe-board.md`. Where this file and the spec disagree, this file wins. luau-scripter gets both.

## A1. One show rule for product-only items (dressing-room #10)

A product-only item (the 8 class outfits, the 8 Kit titles, the Champion Hat and Champion Cape) shows in the dressing room only when one of these holds:
- the player owns it; or
- its offer is available to this player right now, judged by the same function the Shop uses. That function covers: on sale on some path (Robux `IsOnSale` or Gem `IsGemOnSale`), not owned, and for the bundle the Champion eligibility rule (A2).

Otherwise the card is hidden. There are never "Comes with the <Class> Kit" lines without a way to buy.
- **Why:** this matches the Shop, which hides a Kit card and the whole section when nothing is on sale. It keeps the room from showing eight items nobody can get if the rows ship disabled. The board's principle is no teasing and no scarcity.
- **Rows enabled:** when the rows are on sale (the expected Release 2 case after K3), nothing changes. The cards show locked, with "Comes with the <Class> Kit" and the "<Class> Kit ›" button.
- **One helper:** the client uses a single `ClassKits.OfferAvailable(key, view)` for the Shop cards, the Classes button and the room. The server's `PackRefusal` and Gem refusal stay the source of truth for any purchase.
- **C150 changes:**
  - **Hidden mark:** also asserts that, with the rows as shipped and no DevKitSale, the room shows 0 product-only cards to a non-owner. Its control is the spec's line-without-button behaviour, which must show 8.
  - **RoomSource mark:** runs with DevKitSale on, as the walkthrough already does at step 11.

## A2. The Champion button follows the Shop rule (the Champion reading)

"On sale to this player" includes the Champion eligibility rule: on sale, not owned, and Level >= `Offers.ChampionMinLevel` (10) or the Starter Pack is owned or (`Offers.ChampionAfterPurchase` and any purchase made).
- A player who is not eligible doesn't see the Champion Hat and Cape cards (A1).
- An owner always sees their owned items.

## A3. Where an outfit shows (dressing-room #11; Slice 10 confirms)

This reconciles the plan ("outfits show in full in the hub") with the architect's "a class outfit shows only on its class":
- **Hub:** a worn class outfit shows in full whatever class is equipped. The hub has no class gear to clip with.
- **Matches:** a worn class outfit shows only while the player plays its own class. Its fit was proved only under its own class gear (the round-2 checks: no body showing, no poke-through, no clipping in motion). On any other class the player's own look shows, under that class's gear, as today.
- **Dressing room:** try-on shows the outfit on the player's copy whatever class is equipped. The "In a match as" switch uses the outfit's own class while it's being tried on, as the dressing-room spec already says.
- **Slice 10:** its spec confirms this with its clip checks, and decides `Equipped.Outfit` (v3 or v4, Aiden's schema flag) as the architect noted.
- **Player-facing:** the Locker says so in one line on a worn outfit: "Shows in matches when you play the Knight".

## A4. Class Kits are Gems only (Aiden, 2026-11-11)

Aiden's words, asked whether each Kit also sells for R$149 or for Gems only: "Gems only". Earlier: "220 gems per kit. 199 for champion bundle is fine".

**Prices:**
- Each of the eight Kits: **220 Gems**, with no Robux price.
- Champion Bundle: **R$199**, Robux only, as the spec says.

**What changes in the spec:**
- **Kit rows:**
  - Kits stay `Products.Packs` rows with `Kind = "ClassKit"`. They keep `Owns`, `OwnedFlag`, `OwnsClasses` and `NeedsClass`, plus `GemPrice = 220` and `GemEnabled`.
  - They have **no ProductId**, no `PreviewRobux` and no `DuplicateGems`, and `Enabled` stays false for good. `IsOnSale` is therefore false, so `Store_PromptProduct` refuses every Kit key with "disabled" and never prompts.
  - `ByProductId` never holds a Kit.
- **Grants:**
  - The only way to buy a Kit is `ClassKit_Buy`, which validates on the server and then runs `StatsService.Apply` with GemOps, as in the spec.
  - Spending Gems is not a Robux grant, so the ProcessReceipt rule is untouched.
  - The "busy" refusal (`ReceiptService.IsGranting`) is dropped, since no Robux receipt can race a Kit.
- **GrantOps:**
  - The only change is to add `Own Cosmetics OwnedFlag` when `OwnedFlag` is set and not already in `Owns`. The Champion Bundle needs it for its rowless `Bundle_Champion` flag.
  - There is no `OwnsClasses` branch and no `DuplicateGems` branch. A raced second bundle receipt pays its 250 Gems again, exactly as the Starter Pack does (C46).
  - GrantOps keeps its one-argument signature, `GrantOps(pack)`.
- **UI:**
  - Each Kit card has one buy button showing "220 Gems", plus "Try on". There's no Robux button.
  - The dressing room's `WardrobeOffer` makes the Gems button its main button, in the phone's old jump corner at 196x56.
  - When the player is short of Gems, "Get Gems" opens the Shop's Gem packs. That's a prompted path: nothing is bought automatically, and the sheet reopens after.
  - Owned Kits read OWNED.
- **Products:** one new developer product, the Champion Bundle. That covers ask 44 (one product, created in Aiden's Chrome with his OK on the save) and ask 45 (one Studio test purchase).
- **C150 changes:**
  - **Rows:** no Kit row has a ProductId or PreviewRobux, and no Kit is in `ByProductId`.
  - **Ledger and Live:** these cover the Champion Bundle. Add an assertion that `StoreService._TestPrompt` refuses all eight Kit keys with "disabled" and prompts 0.
  - **Class:** runs on the Gem path. A record that owns Knight pays exactly −220 Gems with HubGold unchanged; one without Medic gets Medic; one without Tank gets "classfirst".
  - **Unchanged:** GemPath, Hidden, RoomSource and Reconcile stay as they are, and KitMarks is still 8.
  - **Walkthrough step 14:** `kitReceipts` expects `{ granted = 1, replayed = 1, changedOnReplay = 0 }`.
- **Show rule (A1):** "available to this player" for a Kit means `IsGemOnSale` and not owned. `NeedsClass` doesn't hide the card. A Tank Kit card still shows to a player without the Tank, reading "Needs the Tank class first" with its buy button disabled, since it can be bought once the Tank is unlocked. The Shop card shows the same line.
- **Ask 42, resolved:** Aiden's "Yes, as proposed" keeps the spec's rules:
  - the Tank Kit needs the Tank class first;
  - the Forager Kit grants the Forager without the Level 10 gate;
  - the eight Kit titles are Scrapper, Site Boss, Lamplighter, Trailblazer, Squire, Hedgewalker, Lifeline and Bulwark.

  No pricing question is left open on the Class Kits.

## A5 (roblox-architect, 2026-11-12)

Amendment A5 is the architect's own document: `roblox-architect-class-kits-a5.md`. ITEM A shows "Same stats as earning the <Class>" on the Kit offer sheet's OfferLine while the Kit would add a class the player lacks, and retires the Desc sentence. ITEM B replaces the spec's PLAY-TEST WALKTHROUGH. Both win over the spec where they differ; A1-A4 are unchanged.

## K3 corrections (Game Master, 2026-11-12; from luau-scripter-k3a.md)

These correct roblox-architect-class-kits-k3.md where it is wrong; the rest of that document stands.
1. **Kit titles do carry a Source.** Every Kit title row (Title_Scrapper … Title_Bulwark) has `Source = "ClassKit_<Class>"` (MetaConfig, e.g. Title_Squire → ClassKit_Knight; K1's Rows validator requires it). So section 3's aside "Kit titles have no Source, so they show only when owned" is wrong. Under the oracle's own formula, while the Kits are on offer the 8 titles show locked on the Title chip. Walkthrough Part 1 step 8's room expectation is therefore: Outfit locked 8; Head locked { Head_ChampionHat }; Cape locked { Cape_Champion }; **Title locked 8** (not "Title none").
2. **C151 Once's control is visible to Aiden.** At P8, after Purchase's single-Bought count is taken, the control sends a fresh PurchaseId through Process, so Aiden sees a second CHAMPION BUNDLE banner and +250 more Gems. The marks are unaffected and bundleEnd restores the profile. The Game Master tells Aiden before P8 that the second banner is the test's control.
3. **The grep for purchase-finished handlers** is `PromptProductPurchaseFinished:Connect` (0). The bare name matches one comment in ReceiptService:12.
4. **During C151 the switches read "mixed"** (DevBundleSale on, DevKitSale off). That is expected there: only the Shelf judge requires a mode other than mixed.
5. **"C53 (shop half)" in Build Order K3a step 5 and the Risk Areas means the panels half** (CutsceneProbe "C53", PANEL_NAMES, under WardrobeProbe RoomOff): that is the half that opens ShopPanel, ClassesPanel and LockerPanel. C53Shop reads the in-match Bed Wars ItemShop, which no switch reaches. check C53 still needs all three halves (C53, C53Hotbar, C53Shop) as in 2a. The rehearsal list also gains C57 (C57Cards), C125 (C125Cards) and C101 (C101Client), whose probes open those panels (luau-scripter-k3a-play.md, rehearsal list and #4).
