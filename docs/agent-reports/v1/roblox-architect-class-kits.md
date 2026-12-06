# VOXELWARS CLASS KITS — Architecture Document
Cycle: VoxelWars Release 2 "Wardrobe" (TYPE C feature spec) | Studio: not provided (state.json: place "VoxelWars", universe 10773531246, placeId 102398406188704, private, live v488; this run made no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits.md
Architecture: T-Interactive/games/voxelwars/architecture.md plus architecture-hub.md, architecture-gear.md and architecture-vault.md (code truth: T-Interactive/games/voxelwars/src-mirror/, 129 scripts) | Task: TYPE C. Specify the Class Kits for all eight classes, plus the Champion Bundle, as part of Release 2 "Wardrobe" of VoxelWars.
Task type: C-SYSTEMIC | Genre: VoxelWars (existing game: block-building PvP minigames hub: Bed Wars, Sky Wars, Duels, TNT, Spleef, Murder Mystery; classes, chests, Locker)
Feature: Class Kits (all eight classes) and the Champion Bundle
Kits: T-Interactive/kits/README.md (read) | Content label target (prompt): as declared in state.json contentRating
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06). Kits change no loop, store metadata or place structure, so I ran no new check. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands and is Aiden's to keep. Easy.gg BedWars calls its paid ability characters "kits". Ours are outfits, titles and an earnable class, with no new abilities. Keep the word "kit" out of the store page title, description and keywords.
CONTENT LABEL TARGET: 16+ declared (label Mild: Violence Repeated/Mild; paid random items Yes, with ArePaidRandomItemsRestricted respected; this feature adds no descriptor)
KITS USED: none (T-Interactive/kits/README.md read: petsim does not fit a voxel minigame network. "Class Kits" is a product name in this game, not a T-Interactive kit)
PART BUDGET: 0 new parts (hard limit 5000; actual before this cycle: Workspace.Map 2,011 parts in Edit at the last preflight, state.json. The dressing room's ~200 parts belong to slice 2a, not to this spec)

## Overview

This spec replaces Part C slice M6 of `C:/Users/aiden/.claude/plans/typed-imagining-dragon.md` (R$149 or 220 Gems, Deluxe R$249, Knight/Scout/Medic first). It fills section 2f of `published-i-am-testing-rippling-moon.md`.

Aiden's decisions bind it:
- Every class outfit is an Epic Kit outfit, sold only in its Kit and in no chest.
- All eight Kits go on sale in Release 2.
- The Champion Bundle is 250 Gems plus the Champion Hat and Champion Cape, once per player. Those two items have no other source.

The design reuses the paid path that already works:
- `MetaConfig.Products.Packs` rows → `Store_PromptProduct` (prompt only) → `ReceiptService.Process` → `StatsService.CommitReceipt`. That is one UpdateAsync, with the ledger, Add and Own ops only, and no randomness.
- The Gem path is one new server-validated remote, `ClassKit_Buy`, shaped like `Store_Buy` and `Class_Unlock`.

**Schema v3 holds and `StatsService.luau` is not edited at all.** The Kit entitlement is recorded as an id in the existing `Owned.Cosmetics` set. That id is what lets content added later reach owners with no second purchase.

What this spec decides (Aiden approves at the pricing gate):
1. A Release 2 Kit holds the class outfit, a class title, and the class itself if you don't own it. The Tank Kit is the exception: it needs the Tank, so it never undercuts the Tank's 500 Gems.
2. No Deluxe tier, now or later. Later content joins the one Kit, and owners get it free.
3. A raced duplicate Kit receipt pays 220 Gems back, so Robux is never eaten.
4. No unprompted offers in Release 2.

Naming: code uses **ClassKit**, never "Kit". "Kit" is already taken:
- `ServerScriptService.Server.Kit` (mode building blocks);
- `ClassRow.Kit` (start items) and the `ClassCard_<Id>.Kit` frame;
- `ClassGear.KitFolder`;
- the Blender `KitAssets`/`KitArt` program.

Player-facing text says "Knight Kit".

## Feature Scope

- **Flavour:** C-SYSTEMIC: config rows, server services, UI wiring, harness. World changes: **no**.
- **Agents:**
  - luau-scripter: K1 server and K2 client, the `ui/32-class-kits.luau` chunk, KitHarness and KitProbe.
  - ui-designer: polish of the new Shop and Classes elements and the offer sheet's contents.
  - luau-reviewer, roblox-playtester, computer-player.
  - Not needed: world-builder.
- **Depends on other Release 2 slices:**
  - Slice 10: the 8 outfit rows' models and the Champion Hat and Cape.
  - Slice 2a: the dressing room and its reserved `WardrobeOffer` sheet.
  - Slice 8a: `KitAssets.Model` for the previews.
- **Current actuals:**
  - 129 scripts in the mirror.
  - Schema v3, hash `ac396a5502ad4479` at stage v447 (`releases/.schema-snapshot.json`).
  - Live v488, private.
  - Existing products: 4 Gem packs, Starter Pack (dev products, managed pricing), VIP and 2x Gold (passes).
  - `ProcessReceipt` is assigned once, in `ReceiptService.Init`.
  - Client purchase code: `Store_PromptProduct` fires only from button handlers (`MetaUI.luau:1362`, `:1374`). No client file handles `PromptProductPurchaseFinished` (grep), so there is no R2 trap to undo.

## Feature Design

### 1. What a Release 2 Kit holds

| Content | Release 2 | Art | How it is owned |
|---|---|---|---|
| Class outfit (Epic, 5 MeshParts: Torso, ArmL, ArmR, LegL, LegR) | yes | exists (`art/kit/wear/outfits/wear-outfits-manifest.json`, groups `W1_Outfit_<Class>_<Skin>`); filed by Slice 10 | `Owned.Cosmetics["Outfit_<Class>_<Skin>"]` |
| Class title (Epic, text only) | yes | none needed | `Owned.Cosmetics["Title_<Name>"]` |
| The class, if not owned | yes, 6 Kits (Builder, Miner, Scout, Knight, Forager, Medic). Brawler is free for everyone. The Tank Kit needs the Tank | none | `Owned.Classes[ClassId]` (same row, same stats as earning it) |
| Kit entitlement flag | yes, invisible | none | `Owned.Cosmetics["ClassKit_<Class>"]`, an id with no Cosmetics row |
| Class item skins | **no** | none exists; its own art gate later (a WeaponSkin slot plus item boards like I0) | later rows |
| Class VFX (KillFx or Aura per class) | **no** | none exists; its own gate later (F0-style storyboard) | later rows |
| Deluxe tier | **no** | — | — |

**Adding content later without breaking owners.** These rules bind every future edit:
1. New Kit content is a new Cosmetics row with:
   - `ProductOnly = true`, `Crates = NONE`, `InIndex = false`, `Source = "ClassKit_<Class>"`;
   - its id appended to that Kit row's `Owns`.
2. `ClassKitService.Reconcile` runs at every profile load. For each Kit flag the player owns, it applies `Own` ops for every id in that row's current `Owns` they lack. Owners get the new content on their next join, with no receipt and no Gems. New buyers get it in the receipt.
3. Reconcile only ever adds cosmetics. It never adds Gems or classes, and it skips any id whose row is not `ProductOnly`, is in a chest, or is `Free`. A config typo therefore cannot hand out chest items.
4. Never change a Kit's `Key` or `OwnedFlag`. Never remove an id from `Owns`: owners keep it anyway, since Own is a union and `idSet` keeps it.
5. Never clear a sold row's `ProductId`. `ByProductId` must still find it for pending receipts. Turn a row off with `Enabled = false`.
6. No Deluxe tier ever holds what owners were promised. If contents grow, the price for new buyers may rise (pricing gate, never above R$399).

This replaces architecture-gear.md section 11's note that kit ownership needs "a new profile field". The rowless flag in `Owned.Cosmetics` makes that unnecessary.

### 2. Products and prices (proposals for Aiden's pricing gate)

| Product | Kind | Contents | Robux | Gems | Once | Developer product or pass |
|---|---|---|---|---|---|---|
| Brawler Kit … Tank Kit (8) | ClassKit | outfit + title (+ class if not owned; Tank: needs the Tank) | **R$149 each** (PreviewRobux 149) | **220 Gems each** | one per account (flag) | developer product |
| Champion Bundle | Bundle | 250 Gems + Champion Hat + Champion Cape | **R$199** (alternative R$149) | none (a Gem price for a bundle of Gems makes no sense) | one per account (flag `Bundle_Champion`) | developer product |
| Deluxe | — | not offered | — | — | — | — |

**Why developer products, not passes:**
- Both grant inside `ProcessReceipt` through the existing ledger, so there is one path for Robux, for Gems and for later reconcile.
- They show the live managed price through `GetProductInfo`, like the Gem packs.
- They prove out on Studio test purchases with no real purchase.
- A pass would need `UserOwnsGamePassAsync` per pass per join (9 more calls), would put ownership outside the profile, would block the Gem path's single record, and would need a real purchase to test (ask 16 is still open for the existing passes).

**Price reasoning:**
- At pack rates 1 Robux is about 1.2 Gems (Gem Sack 240/R$199, Gem Vault 500/R$399). So R$149 ≈ 180 Gems, and the Gem path at 220 is slightly dearer. That is Part C's ratio: earned Gems stay valuable, and the Robux price is the better deal for payers.
- The price is for the outfit and title. The class is a bonus for players who don't have it yet. So one uniform price is honest, and players who earned the class are not charged for it again.
- Tank is the one class sold for Gems (500). A R$149 or 220-Gem Kit that included it would sell the Tank for less than half its price. So the Tank Kit has `NeedsClass = "Tank"`. That is a row field, so Aiden can flip it.
- Forager's class unlock is Level 10. The Forager Kit skips that gate (progress, not power). That is Aiden's call, listed in the ask.
- The Champion Bundle at R$199 is the Gem Sack's price for 10 more Gems plus two Epic items with no other source. Every price is at or below R$399.

### 3. Grants

**Robux path (unchanged flow):**
1. A button fires `Store_PromptProduct(key)`.
2. `StoreService.promptFrom` runs `PackRefusal`: notloaded / owned / **classfirst** (new) / disabled.
3. `PromptProductPurchase`.
4. Roblox calls `ReceiptService.Process`, which looks up `ByProductId[receipt.ProductId]`.
5. `GrantOps(row, profile)`, then `StatsService.CommitReceipt(player, purchaseId, ops)`: one UpdateAsync writes the grant and `Receipts[purchaseId]` together.
6. `Meta_Result "Bought"`.

The client never grants. Nothing runs on any purchase-finished signal.

**Gem path (new):**
1. `ClassKit_Buy(key)`.
2. `ClassKitService` runs the validation in the Data Flow table.
3. `StatsService.Apply(player, GemOps(row), "ClassKit_Buy")`. GemOps are: `Add Gems −GemPrice`, `Own Cosmetics` for each `Owns` id plus `OwnedFlag`, and `Own Classes` for each `OwnsClasses` id.
4. `Meta_Result "Bought"`.

This is the same in-memory, then save, pattern as `Store_Buy` and `Class_Unlock`.

**GrantOps (ReceiptService, the only change to the grant).** This is load-bearing:
```lua
function ReceiptService.GrantOps(pack: PackGrant, profile: StatsService.Profile?): ({ StatsService.Op }, boolean)
	local flag, dup = pack.OwnedFlag, pack.DuplicateGems
	if profile and flag and type(dup) == "number" and dup > 0 and profile.Owned.Cosmetics[flag] == true then
		return { { Op = "Add", Path = "Gems", Amount = dup } }, true -- a raced second receipt: Robux never eaten
	end
	local ops: { StatsService.Op } = {}
	if pack.Gems > 0 then
		table.insert(ops, { Op = "Add", Path = "Gems", Amount = pack.Gems })
	end
	for _, id in pack.Owns or {} do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	if flag then
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = flag })
	end
	for _, classId in pack.OwnsClasses or {} do
		table.insert(ops, { Op = "Own", Set = "Classes", Id = classId })
	end
	return ops, false
end
```

How it stays safe:
- The duplicate decision reads the in-memory profile. Under the session lock that profile is the record plus its pending ops.
- A Roblox retry of the same PurchaseId hits the ledger (`receiptTransform` returns "already") before any op applies, so replays grant nothing whichever branch was computed.
- The Starter Pack keeps today's behaviour exactly: no `DuplicateGems`, so a raced receipt pays its 100 Gems again (C46).
- `{ Gems = 100 }` (C31) still yields one Add.

**When the player already owns something:**

| Situation | Robux path | Gem path |
|---|---|---|
| Owns the class (earned it) | Prompt allowed. `Own Classes` is a no-op union. Outfit, title and flag granted; HubGold and Gems untouched. The card said "You own the Knight" before the prompt | Charges exactly `GemPrice`, never the class's Gold or Gem unlock |
| Does not own the class (6 Kits) | The class comes with the Kit. HubGold untouched | Same |
| Tank Kit without the Tank | Prompt refused "classfirst" (no prompt). Card: "Needs the Tank class first" | "classfirst" |
| Owns this Kit | Prompt refused "owned". A receipt that raced past the refusal (new PurchaseId) pays `DuplicateGems` 220 | "owned" |
| Roblox replays the same receipt | Ledger "already": nothing | — |
| Owns the outfit already (no other source exists; Studio only) | Union. Title, class and flag still new. The sheet marks the outfit chip "Owned" before paying | Same |
| Bought the Champion Bundle | Prompt refused "owned"; card hidden. A raced receipt pays 250 Gems again (as Starter); items are a union | — |
| Has the Champion Hat or Cape another way (no other source exists; C150 asserts none) | The flag is `Bundle_Champion`, not an item, so the bundle still sells. Its chips say "Owned" before paying; the 250 Gems still land | — |
| Profile not loaded | "notloaded". A receipt answers NotProcessedYet; Roblox retries | "notloaded" |
| A receipt for this Kit is being granted right now | — | "busy" (`ReceiptService.IsGranting`). Stops paying Robux and Gems for one Kit in the second after a prompt closes |
| In a match | Shop, Classes and the room are hub-only | "inmatch" (Guard needsHub) |

### 4. Schema

**v3 holds; no migration; no schema gate.** `StatsService.luau` is not edited. schema-guard hashes the whole file, so even a comment edit trips S2.

Keys used, all existing v3 shapes:
- `Gems`: Add, through `CommitReceipt` or `Apply`.
- `Owned.Classes`: Own.
- `Owned.Cosmetics`: Own, for:
  - the 8 outfit ids and 8 title ids;
  - `Head_ChampionHat` and `Cape_Champion`;
  - the 9 rowless flags `ClassKit_Brawler` … `ClassKit_Tank` and `Bundle_Champion`.
- `Receipts`: the ledger, inside `CommitReceipt`.
- `Equipped.Title`: through the existing `Locker_Equip`.

Why the rowless flags are safe:
- `normalize` → `idSet` keeps every well-formed owned id with or without a Config row. `_Test.SaveRace` proves this with `Retired_Hat`.
- No live code iterates `Owned.Cosmetics`. A grep finds only MetaHarness C33, which filters by row.
- The Locker, Index and chests walk `Cosmetics.List` rows, so flags never show, count or equip. `Locker_Equip` refuses an id with no row.
- A rollback to v488 keeps every new id for the same reason.

Not this spec's, flagged for Slice 10: adding an `Outfit` slot to `Meta.Slots` makes `normalize` write `Equipped.Outfit = ""` into every record. That is a shape change schema-guard cannot see, because StatsService's text does not change. Slice 10's spec must decide whether it counts as v4, which would be Aiden's schema flag. The Kit grant does not depend on how outfits are equipped.

### 5. Entry points and flow

All three entry points lead to one offer sheet: slice 2a's reserved `WardrobeOffer`, inside the dressing room. The Shop card can also buy directly.

1. **Shop (kits last, per Part C).**
   - New "Class Kits" section after the item of the week: `KitsTitle` plus `KitGrid` with `KitCard_<ClassId>` × 8 in `Classes.Order`.
   - Each card: Icon `Class_<Id>`; Title "Knight Kit"; Contents "Squire's Gambeson · Squire title"; ClassLine (see section 8); TryButton "Try on" opens the room offer; BuyButton (live Robux price); GemButton ("220").
   - Owned: BuyButton reads OWNED (inert) and GemButton hides.
   - A card shows only if its Kit is on sale on some path, or owned. The section hides when no card shows.
2. **Classes panel.**
   - Every `ClassCard_<ClassId>` gains `ClassKitButton` beside a narrowed BuyButton.
   - Text: "Kit" (opens the room offer for that Kit), "KIT OWNED" (inert), or hidden when the Kit is not on sale.
   - A locked class card keeps its Gold, Gems or Level button, so the earn path stays first and visible.
3. **Dressing room (2a).**
   - Locked outfit cards show, because the row has a `Source`. Their line reads "Epic · Comes with the Knight Kit".
   - The action bar's main button "Knight Kit ›" opens `WardrobeOffer` (OfferSource "Kit", OfferId "ClassKit_Knight"). The clone keeps the try-on.
   - Champion items read "Comes with the Champion Bundle", with "Champion Bundle ›".
   - When the Kit or bundle is not on sale to this player, the line stays and the button hides (board case).
4. **Champion Bundle placement.**
   - `ChampionBundleRow` in the Shop, directly under `StarterPackRow`, built the same way: three icon wells (Gems, Champion Hat, Champion Cape), Title, Description, BuyButton.
   - Shown when all three hold:
     - on sale;
     - not owned;
     - Level ≥ `Offers.ChampionMinLevel` (10), or the Starter Pack is owned, or (`Offers.ChampionAfterPurchase` and the player has made any purchase). This is Part C's "after the first purchase or Level 10".
   - Also reachable from its locked items in the room. Owned → hidden, like Starter.
5. **Offer pacing.**
   - Release 2 shows **no unprompted offer**: no pop-up, banner or badge advertises a Kit or the bundle.
   - Every surface is inside a panel the player opened, so "nothing before match 1 ends", "never in a match" and "one unprompted per session" hold by construction.
   - C150 asserts that no offer surface opened by itself during the walkthrough.
   - Part C's slice M3 (OfferService) may later add the one unprompted offer under those rules.
6. **After a purchase.**
   - Rewards toast: "Knight Kit", with "Squire's Gambeson, Squire, the Knight class".
   - Cards unlock only when `Profile_Sync` shows the new owned ids.
   - Nothing is worn or equipped by itself, and the class is not auto-equipped.
7. **Phone.**
   - `KitGrid` uses 2 columns on desktop and 1 on a phone (`UIKit.IsPhone()`, a Theme.Phone row). Card buttons are at least 44 px tall; on a phone, TryButton, BuyButton and GemButton share one row of about 105 px each.
   - The `ClassKitButton` row stays at least 44 px tall (99-mobile-check gets a row).
   - `WardrobeOffer` on a phone follows the board: the expanded 210 px sheet, the Robux button 196x56 in the old jump corner, the Gems button in the sheet's bottom row, Back at the top left, Close as visible as on the list.

### 6. Kid safety and policy

- **No combat power for Robux.**
  - Outfits, titles and the Champion items carry no stats.
  - The class a Kit unlocks is the same `Classes.Rows` entry every player earns with Gold or Level. It gives exactly its stats, no more.
  - The Tank, sold for Gems, is not discounted through a Kit.
  - This is Aiden's "progress only" rule: the Kit is earlier access, not extra power.
- **PolicyService does not apply.** Nothing here is random: fixed contents, no roll, no keys. Kits grant no Gold. The bundle's Gems cannot open the Gem Chest where it is restricted, because CrateService blocks it.
- **PolicyGate:** untouched and not called. Kits and the bundle stay on sale everywhere, as the Gem packs and the Starter Pack do today. No new questionnaire descriptor.
- **Honest labels:**
  - Robux prices are the live `GetProductInfo` prices, hidden until they load.
  - No "% off", no "value", no "limited", no timers.
  - "One per account" is a stated purchase limit, worded as the Starter Pack's.
  - The card and sheet say what this player gets, including "You own the Knight" or "Needs the Tank class first", before any prompt.
- No free text and no paid trading.

### 7. Data structures (MetaConfig rows)

**Type additions** (`ReplicatedStorage/Shared/MetaConfig.luau`):
- `PackRow` gains:
  - `Kind: string?` ("ClassKit" | "Bundle"; nil keeps today's Gem packs and Starter);
  - `ClassId: string?`, `OwnsClasses: { string }?`, `NeedsClass: string?`;
  - `GemPrice: number?`, `GemEnabled: boolean?`, `DuplicateGems: number?`, `Reconcile: boolean?`.
- `CosmeticRow` gains:
  - `Source: string?` (the pack key that sells a row which shows while locked);
  - `ClassId: string?` (an outfit's class).

**New pack rows** (in `Products.Packs`; not in `Products.Order`, so the Gem row is unchanged). All ship `Enabled = false`, `ProductId = nil`, `GemEnabled = false`, `Placeholder = true`:
```lua
ClassKit_Knight = {
	Key = "ClassKit_Knight", Kind = "ClassKit", Name = "Knight Kit",
	Desc = "Squire's Gambeson and the Squire title. Unlocks the Knight if you don't have it, same stats as earning it.",
	Gems = 0, Enabled = false, ProductId = nil, Placeholder = true, PreviewRobux = 149,
	ClassId = "Knight", OwnsClasses = { "Knight" },
	Owns = { "Outfit_Knight_SquiresGambeson", "Title_Squire" }, OwnedFlag = "ClassKit_Knight",
	GemPrice = 220, GemEnabled = false, DuplicateGems = 220, Reconcile = true,
},
Bundle_Champion = {
	Key = "Bundle_Champion", Kind = "Bundle", Name = "Champion Bundle",
	Desc = "250 Gems, the Champion Hat and the Champion Cape. One per account.",
	Gems = 250, Enabled = false, ProductId = nil, Placeholder = true, PreviewRobux = 199,
	Owns = { "Head_ChampionHat", "Cape_Champion" }, OwnedFlag = "Bundle_Champion", Reconcile = true,
},
```

| Key (= OwnedFlag) | ClassId | Owns[1] outfit (name) | Owns[2] title id (text) | OwnsClasses | NeedsClass |
|---|---|---|---|---|---|
| ClassKit_Brawler | Brawler | Outfit_Brawler_ScrappersGi (Scrapper's Gi) | Title_Scrapper (Scrapper) | nil (free class) | nil |
| ClassKit_Builder | Builder | Outfit_Builder_SiteOveralls (Site Overalls) | Title_SiteBoss (Site Boss) | { "Builder" } | nil |
| ClassKit_Miner | Miner | Outfit_Miner_LamplightCoveralls (Lamplight Coveralls) | Title_Lamplighter (Lamplighter) | { "Miner" } | nil |
| ClassKit_Scout | Scout | Outfit_Scout_TrailRanger (Trail Ranger) | Title_Trailblazer (Trailblazer) | { "Scout" } | nil |
| ClassKit_Knight | Knight | Outfit_Knight_SquiresGambeson (Squire's Gambeson) | Title_Squire (Squire) | { "Knight" } | nil |
| ClassKit_Forager | Forager | Outfit_Forager_HedgerowSmock (Hedgerow Smock) | Title_Hedgewalker (Hedgewalker) | { "Forager" } | nil |
| ClassKit_Medic | Medic | Outfit_Medic_FieldMedic (Field Medic) | Title_Lifeline (Lifeline) | { "Medic" } | nil |
| ClassKit_Tank | Tank | Outfit_Tank_BulwarkBrigandine (Bulwark Brigandine) | Title_Bulwark (Bulwark) | nil | "Tank" |

Every Kit row:
- `Gems = 0`, `GemPrice = 220`, `DuplicateGems = 220`, `PreviewRobux = 149`, `Reconcile = true`;
- Name "<Class> Kit";
- Desc in the Knight row's form. Brawler: "…title. The Brawler is free for everyone." Tank: "…title. Needs the Tank class."

Id lengths stay within `Remote.IdMaxLength` 32: the longest is `Outfit_Miner_LamplightCoveralls`, at 31.

**Cosmetic rows:**
- **New in this spec, 8 titles:**
  `{ Id = "Title_Squire", Slot = "Title", Name = "Squire", Rarity = "Epic", Crates = NONE, InIndex = false, ProductOnly = true }`
  - No `Source`, so a title stays hidden until owned, like Pioneer (this keeps the Title tab calm).
  - The names are proposals in the pricing ask.
- **A contract for the rows Slice 10 adds.** Slice 10 owns their models, attach and equip fields; these product fields are fixed here:
  - 8 outfits:
    `{ Id = "Outfit_Knight_SquiresGambeson", Slot = "Outfit", Name = "Squire's Gambeson", Rarity = "Epic", Crates = NONE, InIndex = false, ProductOnly = true, Source = "ClassKit_Knight", ClassId = "Knight" }`
    and the same shape for each class.
  - `{ Id = "Head_ChampionHat", Slot = "Head", Name = "Champion Hat", Rarity = "Epic", Crates = NONE, InIndex = false, ProductOnly = true, Source = "Bundle_Champion", Color = hex("#2E4A9E") }`
  - `{ Id = "Cape_Champion", Slot = "Cape", Name = "Champion Cape", Rarity = "Epic", Crates = NONE, InIndex = false, ProductOnly = true, Source = "Bundle_Champion", Color = hex("#2E4A9E") }`
  - Whichever slice lands first adds the rows. C150 asserts one row per id.

**Products additions and derived tables:**
- `ClassKitOrder = { "ClassKit_Brawler", "ClassKit_Builder", "ClassKit_Miner", "ClassKit_Scout", "ClassKit_Knight", "ClassKit_Forager", "ClassKit_Medic", "ClassKit_Tank" }`
- `ClassKitByClass = {}`, filled in the bottom loop beside `ByProductId`.
- `BundleKey = "Bundle_Champion"`
- `IsGemOnSale = isGemOnSale`, where `local function isGemOnSale(row) return row.GemEnabled == true and type(row.GemPrice) == "number" and row.GemPrice > 0 end` sits beside `isOnSale`.

### 8. UI hierarchy (scripter builds, ui-designer polishes; no TextBox anywhere)

New UI chunk `ui/32-class-kits.luau` (run like `22-shop.luau`, using the same helpers: `UIKit.Card`, `priceButton`, `sectionTitle`, `aspect`):

```
StarterGui.HubPanels.ShopPanel.Body.Scroll
  StarterPackRow        LayoutOrder 10 (renumbered from 1)
  ChampionBundleRow     LayoutOrder 11  UIKit.Card like StarterPackRow, aspect 8, Visible false
    Well1..3, Icon ("Gems"), Icon2 ("Cos_Head_ChampionHat"), Icon3 ("Cos_Cape_Champion"),
    Title "Champion Bundle", Description, BuyButton (Robux)
  PassesTitle 20, PassRow 30, GemsTitle 40, GemRow 50, FeaturedTitle 60, FeaturedCard 70 (renumbered x10)
  KitsTitle             LayoutOrder 80  sectionTitle "Class Kits", Visible false
  KitGrid               LayoutOrder 90  Frame, AutomaticSize Y, BackgroundTransparency 1, Visible false
    UIGridLayout        CellPadding 8x8; CellSize UDim2.new(0.5,-4,0,CARD_MAX_PX) desktop,
                        UDim2.new(1,0,0,CARD_MAX_PX) phone (Theme.Phone row), SortOrder LayoutOrder
    KitCard_<ClassId> x8   UIKit.Card, attribute KitKey = "ClassKit_<ClassId>", LayoutOrder = Classes.Order index
      Icon (ImageLabel "Class_<ClassId>", RelativeYY), Title, Contents, ClassLine (TextLabels, SizeTier Small),
      TryButton (TextButton "Try on"), BuyButton (priceButton Robux), GemButton (priceButton Gems)
  Footer                LayoutOrder 100
StarterGui.HubPanels.ClassesPanel ... ClassCard_<ClassId>
  BuyButton             full width 0.92 by default; MetaUI sets UDim2.fromScale(0.56, 0.36) while ClassKitButton shows
  ClassKitButton        P.button, Position UDim2.fromScale(0.64, 0.62), Size UDim2.fromScale(0.32, 0.36), Max 52 px, Visible false
StarterGui.HubPanels.LockerPanel.WardrobeOffer   (2a builds the frame; K2 fills it)
  attributes OfferSource "Kit" | "Bundle", OfferId, Prompted = true
  BackButton, OfferName (17 px), OfferLine, Chips.Chip1..Chip4 (each Icon, Label, State; 44 px tall),
  PriceRow.RobuxButton, PriceRow.GemButton
```

- **Kit chips:** outfit ("Squire's Gambeson", Epic); title ("Title: Squire"); class (ClassLine); Chip4 hidden in Release 2 (reserved for item skins and the class effect).
- **Bundle chips:** "250 Gems", hat, cape; Chip4 hidden.
- **ClassLine and OfferLine copy** (`Meta.ClassKits.Copy`):
  - "You own the Knight";
  - "Includes the Knight class";
  - "Needs the Tank class first";
  - nothing for Brawler.
- **Button states** (`UIKit.SetButtonState`):
  - "Owned" when owned;
  - "Short" when `NeedsClass` is unmet or, for the GemButton, Gems < GemPrice;
  - otherwise "Normal".
- **Buttons always fire and the server decides**, as `Class_Unlock`'s button does today. Short of Gems, the notice reads "120 more Gems needed", and the sheet shows a small "Get Gems" link that opens the Shop at `GemsTitle`. No auto-spend.
- In Studio, `ShopPreview` shows every Kit and the bundle at PreviewRobux, inert (today's rule).

## Script Modifications

**MetaConfig (ModuleScript) — ReplicatedStorage.Shared.MetaConfig**
- CURRENTLY: `Products.Packs` holds 4 Gem packs and the Starter Pack. `isOnSale` is a local. `Cosmetics` rows come from COSMETICS. `Remote.Gaps` has no ClassKit row.
- CHANGE:
  - the type fields in section 7;
  - the 9 pack rows;
  - `ClassKitOrder`, `ClassKitByClass` (filled in the bottom loop), `BundleKey`, `IsGemOnSale`;
  - 8 Title rows;
  - the product fields of the 10 Slice 10 rows;
  - `Meta.ClassKits = { DevSaleAttribute = "DevKitSale", Copy = {...} }` and `Meta.Offers = { ChampionMinLevel = 10, ChampionAfterPurchase = true }`;
  - `Remote.Gaps.ClassKit_Buy = 1`.
- READS: none new.
- EDGE CASES: no `ProductId = 0` is ever written (C1). A row with `Enabled = true` must have `ProductId > 0` (C150 Rows). `PricingPlaceholder` stays as it is.
- INTERACTION: serialized with Slice 10's and 2a's MetaConfig edits. Re-read the Studio source before every edit.

**Net (ModuleScript) — ReplicatedStorage.Shared.Net**
- CURRENTLY: 27 base names, plus the Polish names.
- CHANGE: add `"ClassKit_Buy"` to the base `NAMES` list, and a header line `ClassKit_Buy (kitKey: string) -- Gem path; grants on the server`.
- EDGE CASES: not behind a switch. With every row off, the handler answers "disabled".

**ReceiptService (ModuleScript) — ServerScriptService.Server.Services.ReceiptService**
- CURRENTLY: `GrantOps(pack)` always emits `Add Gems pack.Gems` plus `Own Cosmetics` for `Owns`. `grant` commits and sends `Bought { pack, gems, key, owns }`.
- CHANGE:
  - `PackGrant` gains `OwnedFlag`, `OwnsClasses`, `DuplicateGems`.
  - `GrantOps(pack, profile?)` as in section 3 (returns `ops, duplicate`).
  - `grant` passes `StatsService.Read(player)` and keeps a per-player set of pack keys in flight around `CommitReceipt`.
  - New `ReceiptService.IsGranting(player, key): boolean`.
  - `Bought` gains `classes` and `duplicate`, and `gems` = the Gems actually added.
- READS: Packs rows, the live profile.
- EDGE CASES: on a replay the ledger wins (see section 3). The C31 and C46 calls stay compatible (first return value only). The single `ProcessReceipt` assignment is unchanged.
- INTERACTION: StatsService.CommitReceipt (not modified), ClassKitService (IsGranting).

**StoreService (ModuleScript) — ServerScriptService.Server.Services.StoreService**
- CURRENTLY: `PackRefusal` returns notloaded / owned (OwnedFlag) / disabled.
- CHANGE: new pure `StoreService.OwnershipRefusal(pack, profile)` returns "owned" (OwnedFlag owned), "classfirst" (`NeedsClass` not in `Owned.Classes`) or nil. `PackRefusal` = notloaded → OwnershipRefusal → disabled.
- EDGE CASES: Starter and Gem packs have no `NeedsClass`, so C46 and C47 are unchanged.
- INTERACTION: ClassKitService reuses OwnershipRefusal.

**ClassKitService (ModuleScript, NEW) — ServerScriptService.Server.Services.ClassKitService**
- Purpose: the Kit system. The Gem path, reconcile at load, the `Offers` view field and row validation.
- Key functions:
  - `Rows(): { PackRow }` (in ClassKitOrder).
  - `GemOnSale(player, row): boolean`: `Products.IsGemOnSale(row)`, or in Studio only, the player attribute `DevKitSale == true` and `GemPrice > 0`.
  - Pure `GemRefusal(row, profile, loaded, gemOnSale, busy): string?`. Order: notloaded → OwnershipRefusal → disabled → busy → funds.
  - Pure `GemOps(row)`.
  - Pure `MissingOps(row, profile)`: Own ops for `Owns` ids not owned whose row is ProductOnly, has no crates and is not Free.
  - `Reconcile(player)`: only for rows with `Reconcile` and an owned flag; one `StatsService.Apply(…, "ClassKit_Reconcile")` when anything is missing.
  - `Init()`, and Studio hooks `_TestBuy(player, key, rows?)` and `_TestReconcile(player, rows)` (both `assert(Config.IsStudio)`).
- Handler `buy(player, kitKey: unknown)`:
  1. `RateLimiter.Guard(player, "ClassKit_Buy", true, true)`; `RateLimiter.IsId(kitKey)`.
  2. Row in `Packs` with `Kind == "ClassKit"`, else silent.
  3. `GemRefusal`. On a refusal: `StatsService.Result(player, "Error", { code, classKit = key, short = GemPrice − Gems (funds only), currency = "Gems" })`.
  4. `StatsService.Apply(player, GemOps(row), "ClassKit_Buy")`.
  5. `Result "Bought" { classKit = key, spend = GemPrice, currency = "Gems", owns = row.Owns, classes = row.OwnsClasses }`.
- Init:
  - `Net.Get("ClassKit_Buy").OnServerEvent:Connect(buy)`;
  - `StatsService.OnChanged(function(p, reason) if reason == "load" then ClassKitService.Reconcile(p) end end)`;
  - `StatsService.AddViewField("Offers", function(p) return { Purchased = next(profile.Receipts) ~= nil } end)`;
  - one warn if a row's `Owns` id has no Cosmetics row.
- Depends on: Config, Net, StatsService, StoreService, ReceiptService, RateLimiter.
- `--!strict`. Handlers fail silently on junk.

**Main (Script) — ServerScriptService.Server.Main**
- CHANGE: `local ClassKitService = require(Services:WaitForChild("ClassKitService"))`, and `ClassKitService.Init()` right after `StoreService.Init()` (line 180).

**MetaUI (ModuleScript) — StarterPlayer.StarterPlayerScripts.Controllers.MetaUI**
- CURRENTLY:
  - `sourceText` names a pack through Owns, else chests.
  - The Locker hides ProductOnly rows until owned (`:927`).
  - `renderOffers` handles Starter and the passes.
  - Classes cards fire Unlock or Equip.
- CHANGE:
  - (a) A `kitView(row, v)` helper: owned (`v.Owned.Cosmetics[row.OwnedFlag]`, off in ShopPreview), robux (`offerRobux`), gems (IsGemOnSale or Studio `DevKitSale`), classLine, blocked. Shop, Classes and the sheet all share it.
  - (b) `renderers.ShopPanel` gains `renderChampion` and `renderClassKits`, plus the LayoutOrder-free visibility rules in section 5.
  - (c) `renderers.ClassesPanel` sets `ClassKitButton` and the BuyButton width.
  - (d) `wirePanels` wiring:
    - KitCard BuyButton → `Store_PromptProduct(key)` (on sale, not owned, not ShopPreview, not blocked);
    - GemButton → `ClassKit_Buy(key)`;
    - TryButton and ClassKitButton → `openOffer("Kit", key)`;
    - ChampionBundleRow BuyButton → `Store_PromptProduct("Bundle_Champion")`.
  - (e) `sourceText(id)`: `row.Source` → "Comes with the <pack Name>".
  - (f) The grid filter becomes `not row.ProductOnly or owned or row.Source ~= nil`, wherever 2a renders the grid.
  - (g) `openOffer(source, key)`: 2a's room opens on the Outfit chip (kit) or Hat chip (bundle), tries the item on and shows `WardrobeOffer`. If the room is unavailable, it opens ShopPanel scrolled to the card.
  - (h) `WardrobeOffer` fill (section 8) and its two buttons, which fire the same remotes.
  - (i) Studio-only `Debug().kitSourceControl` (the control for C150 RoomSource), in the style of `refreshStaggers`.
- EDGE CASES: a live price that has not loaded hides the Robux button; it never shows 0. Nothing runs on any purchase-finished signal. ShopPreview stays inert.

**Rewards (ModuleScript) — StarterPlayer.StarterPlayerScripts.Controllers.Rewards**
- CHANGE:
  - `ERROR_TEXT.classfirst = "Unlock that class first"`, `ERROR_TEXT.busy = "One moment, finishing your purchase"`.
  - funds with `short` and currency Gems → `Copy.ShortGems` ("%d more Gems needed").
  - `onBought` branches:
    - `data.classKit` (Gem path: pack Name, contents, Spend GemPrice, BuyGems);
    - Kind ClassKit through `data.key` (pack Name; Subtitle = outfit, title, "+ the <Class> class" when `data.classes`; no Gem gain);
    - `data.duplicate` ("You already had the Knight Kit: +220 Gems", Gain).
  - `packContents` skips "0 Gems".

**KitProbe (ModuleScript, NEW, Studio only) — StarterPlayer.StarterPlayerScripts.Controllers.KitProbe**
- Purpose: C150's client evidence. Loaded only in Studio, the way WorldProbe is. `Run:Invoke(id)` (BindableFunction) returns JSON from PlayerGui.
- Readings:
  - `Hidden`: KitsTitle, KitGrid, each KitCard, ChampionBundleRow and each `ClassKitButton`: Visible.
  - `RoomOutfit`, `RoomHead`, `RoomCape`: each locked product-only card's name and source line; whether the main button is visible; `WardrobeOffer` attributes.
  - `Unprompted`: whether any offer surface became visible without a tap. Counted from the probe's start.
- Read-only. It never fires a remote.

**KitHarness (ModuleScript, NEW, Studio only) — ServerStorage.VoxelTest.KitHarness**
- Purpose: C150 and the commands `kitBegin`, `kitGems`, `kitReceipts`, `kitEnd`, through `BotHarness.Extend`.
- Writes `ServerStorage.VoxelTest` attributes `KitMarks` (0-8) and `Check_C150`.
- `kitBegin`:
  - takes a metaGrant snapshot;
  - forces a fixed start: Knight and Tank not owned; no ClassKit or Bundle flag and no product-only id owned (in memory and in the Studio store);
  - sets Gems to 1000 and the player attribute `DevKitSale = true`.
- `kitEnd` restores the snapshot and removes only what this run added (C46's `forgetStarter` pattern).
- Init from `MetaHarness.Init`, next to GearHarness (MetaHarness gains that one line).

**ui/32-class-kits.luau (UI build chunk, NEW; run through execute_luau Edit)** builds section 8's instances. **ui/99-mobile-check.luau** gains a Class Kits block:
- at W 772 and 844, H 332: every KitCard button and `ClassKitButton` is at least 44 px tall;
- no overlap within a card;
- text measures 14 px or more.

**Not changed:** StatsService, PolicyGate, PassService, ClassService, CosmeticService, CrateService, IndexService, ShopService.
- PassService.Publish already mirrors every pack's OwnedFlag into `Pass_<Key>`. That gives `Pass_ClassKit_<Class>` and `Pass_Bundle_Champion` with no edit.
- ClassService's `UnlockBlocker` already answers "owned" for a class a Kit unlocked.

## Data Flow

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| ClassKit_Buy (NEW) | RemoteEvent | C→S | `kitKey: string` (a key of `Products.Packs`) | 1. Rate limit `Remote.Gaps.ClassKit_Buy` 1 s (RateLimiter.Guard); player present; profile loaded ("notloaded"); not in a match ("inmatch"). 2. Type and range: `RateLimiter.IsId` (string, 1-32). 3. Existence: `Packs[kitKey]` with `Kind == "ClassKit"`, else silent. 4. State: not owned ("owned"); `NeedsClass` owned ("classfirst"); Gem path on sale ("disabled"); no receipt for this key in flight ("busy"); `Gems >= GemPrice` ("funds", with `short`) | `StatsService.Apply`: Add Gems −GemPrice; Own Cosmetics Owns + OwnedFlag; Own Classes OwnsClasses. `Meta_Result Bought { classKit, spend, owns, classes }` |
| Store_PromptProduct (reused; refusal extended) | RemoteEvent | C→S | `packKey: string` | Guard (gap 2 s, loaded); IsId; `Packs[packKey]` exists; PackRefusal: notloaded, owned, **classfirst**, disabled (`IsOnSale`: Enabled and ProductId > 0) | `PromptProductPurchase(row.ProductId)` only; grants nothing |
| ProcessReceipt (callback, not a remote; reused) | MarketplaceService callback | Roblox→S | receipt (PlayerId, ProductId, PurchaseId) | Player in the server; profile loaded (else NotProcessedYet); `ByProductId[ProductId]` (else NotProcessedYet); PurchaseId ledger in the record | `GrantOps(row, profile)` → `CommitReceipt` (one UpdateAsync with the ledger). Kit: Own outfit, title, flag, class. Duplicate: Add Gems 220. Bundle: Add Gems 250 + Own hat, cape, flag. `Bought { … , classes, duplicate }` |
| Locker_Equip (reused, unchanged) | RemoteEvent | C→S | `slot: string, cosmeticId: string or false` | Existing checks: slot in `Meta.Slots`; row exists; `row.Slot == slot`; owned or Free | Wears the Kit title (Title slot). The outfit slot is Slice 10's |
| Class_Unlock (reused, unchanged) | RemoteEvent | C→S | `classId: string` | Existing; a Kit-unlocked class answers "owned" | No spend twice |
| Class_Equip (reused, unchanged) | RemoteEvent | C→S | `classId: string` | Existing: owned | Set `Equipped.Class` |

Server → client pushes:
- `Profile_Sync` (view, now with `Offers = { Purchased }`), after each grant, coalesced.
- `Meta_Result` with `Bought` or `Error { code ∈ funds | owned | classfirst | disabled | notloaded | inmatch | busy }`.
- Player attributes `Pass_ClassKit_<Class>` (8) and `Pass_Bundle_Champion`, written by PassService.Publish when the flag is owned.
- `DevKitSale` (Studio only; KitHarness writes it, ClassKitService and MetaUI read it).

## Config (new rows only)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Products.Packs.ClassKit_<Class> (8) | PackRow | section 7 (Enabled false, ProductId nil, GemEnabled false, GemPrice 220, DuplicateGems 220, PreviewRobux 149) | ReceiptService, StoreService, ClassKitService, MetaUI, PassService | one Kit per class; prices at the pricing gate |
| Products.Packs.Bundle_Champion | PackRow | Gems 250, Owns hat + cape, OwnedFlag Bundle_Champion, PreviewRobux 199, Enabled false | same | the bundle |
| Products.ClassKitOrder | {string} | 8 keys in Classes.Order | ClassKitService, MetaUI, KitHarness | card order |
| Products.ClassKitByClass | {[string]: PackRow} | derived | MetaUI (Classes, room) | class → Kit |
| Products.BundleKey | string | "Bundle_Champion" | MetaUI | one place for the key |
| Products.IsGemOnSale | function | `GemEnabled and GemPrice > 0` | ClassKitService, MetaUI | client and server agree |
| Meta.ClassKits.DevSaleAttribute | string | "DevKitSale" | ClassKitService, MetaUI (Studio only) | walkthrough's live Gem buttons |
| Meta.ClassKits.Copy | {[string]: string} | ComesWith "Comes with the %s"; IncludesClass "Includes the %s class"; OwnsClass "You own the %s"; NeedsClass "Needs the %s class first"; HonestUnlock "Unlocks the %s if you don't have it, same stats as earning it."; KitButton "Kit"; KitOwned "KIT OWNED"; TryOn "Try on"; ShortGems "%d more Gems needed"; Duplicate "You already had the %s: +%d Gems"; SectionTitle "Class Kits" | MetaUI, Rewards | player text in one place |
| Meta.Offers.ChampionMinLevel | number | 10 | MetaUI | Part C's "Level 10" |
| Meta.Offers.ChampionAfterPurchase | boolean | true | MetaUI | Part C's "after the first purchase" |
| Remote.Gaps.ClassKit_Buy | number | 1 | RateLimiter | one Gem buy a second |
| Cosmetics Title_Scrapper … Title_Bulwark (8) | CosmeticRow | Epic, NONE, InIndex false, ProductOnly | CosmeticService, MetaUI | the Kit title |
| Cosmetics product fields of 8 Outfit_* and Head_ChampionHat, Cape_Champion | CosmeticRow | section 7 (Source, ClassId, ProductOnly, NONE, InIndex false) | MetaUI, ClassKitService, Slice 10 | shown locked with their source; reconcile guard |

## Existing System Interactions

- **StatsService** (not edited):
  - `CommitReceipt` takes Add and Own ops for Classes and Cosmetics (FIELDS already allows them) and refuses Set.
  - `Apply` serves the Gem path and reconcile.
  - `AddViewField("Offers")` extends the view without touching the file.
  - Edge: a profile still loading refuses both paths.
- **PassService:** `Publish` writes `Pass_ClassKit_*` and `Pass_Bundle_Champion` on every change. No PolicyGate effect: these are not passes, so `PerkOn` is not involved.
- **PolicyGate:** not consulted (section 6). The Gem Chest's own block still covers the bundle's Gems in restricted regions.
- **ClassService:**
  - A Kit-unlocked class answers "owned" to `Class_Unlock`, so it is never charged twice.
  - Mannequins and plates are unchanged. No in-world price is added.
  - The class is not auto-equipped after a grant.
- **CosmeticService:**
  - The Kit title equips through `Locker_Equip`, and the name tag shows it in the hub and in matches (`AttachNameTag`).
  - A flag id has no row, so `Locker_Equip` refuses it.
- **CrateService:** every Kit and Champion row has `Crates = NONE`, so no pool changes and the odds are untouched.
- **IndexService:**
  - All 18 product-only rows have `InIndex = false`, so the Index and Completionist never need a purchase (board issue #9).
  - A class a Kit unlocks does count on the Classes page, as an earned class does.
  - C40's `INDEX_ALL_TOTAL` 44 is unaffected by Kit rows; Slice 12's C135 owns the new totals.
- **HubBots looks:** must never use a product-only id. C150 Rows asserts this, so bots never advertise paid items.
- **MetaHarness C31, C46, C47:** `GrantOps` and `PackRefusal` stay compatible. Rerun all three as regression.
- **Slice 2a (dressing room):**
  - provides the room, the `Source` line and the reserved `WardrobeOffer`;
  - this spec fills the sheet and supplies `openOffer`;
  - the room closes the sheet on every exit, and a match start closes the room.
- **Slice 10 (wearables):**
  - owns the outfit and Champion models and the outfit equip rule ("a class outfit shows only on its class");
  - try-on in the room must preview an outfit on the clone whatever class is equipped, or the offer cannot show what is sold.
- **Slice 8a:** `KitAssets.Model` resolves the previews and icons. No voxel fallback with Polish on.
- **Slices 11 and 12:** independent. Kits add nothing to pools or particle caps.

## Build Order

1. **K1 server half.** After 8a's code lands; Studio work under the DevPlayLock; art not needed.
   - MetaConfig rows and types;
   - Net;
   - ReceiptService, StoreService;
   - ClassKitService and Main;
   - KitHarness marks Rows, Ledger, Live, Class, GemPath and Reconcile, each failing on its control first.
   - Then: reviewer, mirror, and `foreman.mjs mirror-gate T-Interactive/games/voxelwars`. **S2 must stay clean**: StatsService must be byte-identical.
   - Regression: C31, C46, C47, C33, C29.
2. **Slice 10 rows and models filed.** The Outfit and Champion rows exist with their models (W stills gate, uploads, Import 3D, Studio save: Aiden's).
3. **Slice 2a dressing room**, with the `Source` line and an empty `WardrobeOffer`.
4. **K2 client half:**
   - `ui/32-class-kits.luau`;
   - MetaUI, Rewards, KitProbe;
   - C150 Hidden and RoomSource marks;
   - ui-designer polish and the 99-mobile-check block;
   - reviewer, then the full C150 (KitMarks 8).
5. **K3, Aiden's gates:**
   - prices (can be answered any time before this step);
   - with his OK per save, Claude creates the 9 developer products in his Chrome (managed pricing on);
   - ids go into the rows with `Enabled = true` and `GemEnabled = true` (Studio);
   - Aiden makes one Studio test purchase per product;
   - C150 Live re-runs through `ReceiptService.Process` with the real ids (`ByProductId`).
6. **2e proof chain:** playtester Test 1-8, the computer-player walkthrough below, then board, clean-up and preflight. Aiden presses Publish.
   - After the publish: published-versions plus chunk sizes, and `schema-snapshot`, which stays v3 with an unchanged hash.
   - No real purchase is needed: developer products run `ProcessReceipt` on Studio test purchases.
   - If prices are not decided by publish time, the rows ship disabled. The outfits then read "Comes with the <Class> Kit" with no button, the board's not-on-sale case.

## Part Budget impact

- **0 parts.**
- **UI:** about 100 new GuiObjects: 8 KitCards × ~10, the Champion row, 8 `ClassKitButton`s, and the sheet's contents inside 2a's frame.
- **No new images:**
  - KitCard icons use the existing `Class_<Id>` icons;
  - outfit and Champion icons come with Slice 10's atlas;
  - texture memory adds nothing beyond Slice 10's budget.

## Check C150 (KitHarness; 8 marks; each mark runs its control inside the check and passes only if the control failed and the real path passed)

| Mark | Proves | Control that must fail first |
|---|---|---|
| Rows | 8 Kit rows (one per class), 1 bundle. Every `Owns` id has exactly one Cosmetics row that is ProductOnly, InIndex false, with no Crates, and Source == key (outfits, Champion items); an outfit's `ClassId` equals the Kit's. `OwnedFlag == Key` and has no Cosmetics row. `OwnsClasses` is nil or `{ ClassId }`; `NeedsClass` only where OwnsClasses is nil and the class is not the default. GemPrice > 0, DuplicateGems > 0. `Enabled` implies ProductId > 0. No id in any `CrateService.Pool`, Store.Rotation, Index reward or HubBots look. PreviewRobux ≤ 399 | the same validator on stand-in rows (an outfit with `Crates = W`, a Kit `Enabled` with no ProductId) must reject them |
| Ledger | On stored records (`StatsService._Test.Receipt` on `_Test.Migrate({SchemaVersion=2})`), for all 9 rows: first receipt "granted"; same PurchaseId "already" (record deep-equal); a new PurchaseId pays exactly 220 Gems for a Kit or 250 for the bundle, and nothing else. HubGold unchanged throughout | the Release 1 GrantOps (no flag, class or duplicate branch): the Kit race adds 0 Gems and no class |
| Live | Real `ReceiptService._TestProcess` on the live profile, for each of the 9 rows: granted once (PurchaseGranted, ledger entry, flag, `Pass_<Key>` true, `Bought` logged); the retry with the same id changes nothing; `StoreService._TestPrompt` then answers "owned"; prompts = 0 while rows are disabled. After K3, the same through `Process` with the real ProductId | a "retry" sent with a fresh PurchaseId must be counted as a second grant |
| Class | Record owning Knight: Kit receipt, Gems ±0 and HubGold ±0, Knight still owned. Record without Medic: Medic owned, HubGold ±0. Record without Tank: Tank not owned, outfit owned. Gem path on a profile owning Knight costs exactly −220 Gems | a stand-in GemOps that also adds the class's Unlock cost (HubGold −4,500) |
| GemPath | Gems 100 → "funds", `short = 120`, profile deep-equal. `GemEnabled` false with no DevKitSale → "disabled". Owned → "owned". Tank without the Tank → "classfirst". In a match → "inmatch". Junk (42, false, "NoSuchKey", 200 × "x", "GemPouch", "Bundle_Champion") → no ops, no Bought. One real Gem buy: −220 and granted once | a GemRefusal stand-in without the funds check: a 100-Gem wallet ends owning the 220-Gem Kit |
| Hidden | Client evidence, rows as shipped and no DevKitSale: KitsTitle and KitGrid hidden, 0 KitCards visible, ChampionBundleRow hidden, 8 `ClassKitButton` hidden, 0 unprompted offer surfaces | the same probe with `ShopPreview` on must see the cards |
| RoomSource | In the room: all 8 outfit cards present while locked, each reading "Comes with the <Class> Kit"; Champion Hat and Cape read "Comes with the Champion Bundle"; main buttons visible only with DevKitSale on; `WardrobeOffer` opened from `ClassKitButton` carries OfferSource "Kit" and the right OfferId; the Index total excludes all 18 product-only rows | `Debug().kitSourceControl` (the Release 1 filter `not row.ProductOnly or owned`): the outfit cards are absent |
| Reconcile | `_TestReconcile` with a stand-in row whose Owns gains a stand-in ProductOnly id: a Kit owner gets it at "load" with Gems, HubGold and Classes unchanged and no receipt; a non-owner gets nothing; a stand-in non-ProductOnly id is refused | reconcile skipped: the owner lacks the id |

## PLAY-TEST WALKTHROUGH
Goal: buy a Class Kit with Gems by real clicks, see the server's refusals, see every outfit's Kit in the dressing room, and prove that every Kit and the Champion Bundle grant once through simulated receipts.
Proof: ServerStorage.VoxelTest attribute KitMarks expected 8 (and Check_C150 true) within 10 seconds of step 15, read with execute_luau datamodel "Server": `return game:GetService("ServerStorage").VoxelTest:GetAttribute("KitMarks")`
Controls: E on a station's ProximityPrompt (StationPrompt on the HubStation-tagged part with attribute Station); left click on PlayerGui GuiButton paths (user_mouse_input with instance_path); Q or Backspace closes a panel.
Hazards per zone: Workspace.Map (the hub town): none. The hub has no combat; falling off the island respawns you at the terrace, and dying here is not expected.
Preconditions: no game running on Aiden's PC; Studio drawing (RenderStepped > 0); DevPlayLock claimed; K1 and K2 built; rows as shipped (disabled).
Steps:
1. Start play (`start_stop_play`, is_start true). At the spawn terrace, expect the player attribute `ProfileLoaded` true within 30 s.
2. Server: `ServerStorage.VoxelTest.HarnessCall:Invoke("metaPing")` → ok.
3. Navigate to the HubStation with `Station = "Shop"`; press E. Expect `PlayerGui.HubPanels.ShopPanel.Visible` true. Client: `Controllers.KitProbe.Run:Invoke("Hidden")`. Server: `clientEvidence { id = "C150Hidden", json }`.
4. Press Q. Navigate to the HubStation with `Station = "Classes"`; press E. Probe `Hidden` again → `clientEvidence { id = "C150HiddenClasses", json }`.
5. Press Q. Server: `kitBegin`. Expect `{ ok = true, gems = 1000 }` and the player attribute `DevKitSale` true.
6. Shop station, E. Expect `ShopPanel.Body.Scroll.KitsTitle` visible and `KitGrid.KitCard_Knight.GemButton` showing 220.
7. Click `PlayerGui.HubPanels.ShopPanel.Body.Scroll.KitGrid.KitCard_Knight.GemButton`. Expect within 3 s: `Pass_ClassKit_Knight` true, `Gems` attribute 780, a "Knight Kit" toast.
8. Wait 1.1 s; click the same button. Expect it reads OWNED; Gems stays 780.
9. Click `KitGrid.KitCard_Tank.GemButton`. Expect the notice "Unlock that class first"; Gems 780.
10. Server: `kitGems { gems = 100 }`. Click `KitGrid.KitCard_Medic.GemButton`. Expect the notice "120 more Gems needed", Gems 100, `Pass_ClassKit_Medic` not true.
11. Press Q. Classes station, E. Expect `ClassCard_Knight.BuyButton` reads EQUIP or EQUIPPED and `ClassCard_Knight.ClassKitButton` reads KIT OWNED. Click `ClassCard_Scout.ClassKitButton`. Expect LockerPanel visible, the camera Scriptable, and `WardrobeOffer` visible with OfferId "ClassKit_Scout".
12. Click `WardrobeOffer.BackButton`. Click the Outfit chip (2a's `LockerPanel.Sections.OutfitChip`) and probe `RoomOutfit`. Click the hat chip (2a's name for the Head slot) and probe `RoomHead`. Click the Cape chip and probe `RoomCape`. Send each with `clientEvidence { id = "C150Room…", json }`.
13. Click the room's CloseButton. Expect the camera restored and 0 `WardrobeClone`.
14. Server: `kitReceipts`. Expect `{ ok = true, granted = 9, replayed = 9, changedOnReplay = 0 }`.
15. Server: `check { id = "C150" }`. Expect pass true, evidence `controls=8/8 failed as expected`, and KitMarks 8.
16. Server: `kitEnd` → ok; DevKitSale gone. Stop play; `get_studio_state` shows Edit.

Abort if:
- `ReplicatedStorage.Remotes.ClassKit_Buy` is missing.
- ShopPanel has no KitGrid.
- `kitBegin` returns ok false.
- Any Roblox purchase prompt appears. With the rows disabled none may: a prompt means a disabled row prompted.
- The output shows a `[ClassKit]` error or a second ProcessReceipt.
- schema-guard reports S2.

## Risk Areas

- **Reconcile grants outside ProcessReceipt** (MEDIUM, a reviewer judgement).
  - It only expands an entitlement ProcessReceipt already recorded (the flag) to the Kit's current cosmetics list.
  - It has no client input, no currency, no classes, and is a union; guards stop chest or Free ids.
  - The reviewer must confirm the guard and that it runs only on "load".
- **Rowless flags in Owned.Cosmetics** (LOW). Any future code that walks `Owned.Cosmetics` must tolerate ids without rows; C33 already does. Note it in the StatsService header next time that file has to change for its own reasons, never just for this note.
- **Clearing a sold ProductId strands pending receipts** (HIGH if done). Turn rows off with `Enabled = false` only. C150 Rows checks `Enabled` implies an id; the release preflight checks that no previously-shipped ProductId disappeared.
- **Tank undercut and the Forager level gate** (pricing). Both are row fields (`NeedsClass`, `OwnsClasses`). Aiden picks.
- **The second after a prompt closes** (LOW). Robux and Gems for one Kit is prevented by "busy". The reverse order pays a 220-Gem duplicate refund.
- **"Kit" name collisions** (LOW). Code uses ClassKit everywhere; `ClassCard_<Id>.Kit` (start items) is untouched; the new button is `ClassKitButton`.
- **Easy.gg BedWars metadata** (LOW). Keep "kit" off the store page.
- **Slice 10's Outfit slot** (MEDIUM, routed to Slice 10's spec). `Equipped.Outfit` may be an invisible shape change. Decide v3 or v4 there.
- **Studio-only seam `DevKitSale`** (MEDIUM). It must be read only under `Config.IsStudio` on both sides. The reviewer greps both reads.
- **Class stats for Robux** (policy). Six Kits unlock a class with stat differences. That is the same class others earn and no extra power, so it is allowed under Aiden's "progress only" rule; it is stated on every card.
- **Live price display.** Managed pricing can change the price. The card always reads `GetProductInfo`; a failed fetch hides the button and never shows a stale number.
- **Play-session conditions.** Not while any game runs (Aiden's rule). A Team Create drop can lose the last edits: re-list the studio_id and re-check hashes.

## WAITING ON AIDEN
- { "gate": "pricing", "ask": "Class Kits: OK R$149 or 220 Gems for each of the eight Kits (class outfit + class title, plus the class if you don't own it, same stats; no Deluxe tier ever, later content goes free to owners; a raced duplicate receipt pays 220 Gems back), the Tank Kit needing the Tank first so it never undercuts the Tank's 500 Gems, the Forager Kit skipping the Level 10 gate, and the title names Scrapper, Site Boss, Lamplighter, Trailblazer, Squire, Hedgewalker, Lifeline, Bulwark", "since": "2026-11-11" }
- { "gate": "pricing", "ask": "Champion Bundle: OK R$199 (or R$149) for 250 Gems + Champion Hat + Champion Cape, one per account, Robux only, shown in the Shop under the Starter Pack from Level 10 or after a first purchase", "since": "2026-11-11" }
- { "gate": "pricing", "ask": "After the prices: OK Claude creating nine developer products in your Chrome with your OK per save (Brawler Kit ... Tank Kit, Champion Bundle; managed pricing on like the Gem packs); their ids go into MetaConfig and the rows switch on in Studio only", "since": "2026-11-11" }
- { "gate": "studio_ui", "ask": "One Studio test purchase of each of the nine new products (Play > Shop > a Kit card or the Champion row > buy; no Robux charged in Studio): each grants once and its button then reads OWNED", "since": "2026-11-11" }

ARCHITECTURE COMPLETE