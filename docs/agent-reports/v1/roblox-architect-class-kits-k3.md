# VOXELWARS CLASS KITS — K3 Architecture Document
Cycle: VoxelWars Release 2 "Wardrobe", Class Kits K3 spec, 2026-11-12 | Studio: not provided (I made no Studio calls. The code truth is T-Interactive/games/voxelwars/src-mirror, 144 scripts, which the A5 Game Master check showed equal to Studio) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-class-kits-k3.md
Architecture: reports/v1/roblox-architect-class-kits.md + game-master-class-kits-amendments.md (A1-A4) + roblox-architect-class-kits-a5.md (A5). These are the files under "Read first". The prompt had no separate Architecture line, so I took these as the feature's architecture. None of them changes here. | Task: TYPE C feature spec for build step K3, the last Class Kits step (Aiden: "Start K3")
Task type: C-SYSTEMIC | Genre: VoxelWars (the existing six-minigame voxel hub; not a new game)
Feature: Class Kits K3, in two parts. K3a (now): a Studio-only switch that puts the bundle on sale for one tester, C150's state-aware Shelf mark, the new C151 bundle check and Aiden's Studio test purchase, with every row still off. K3b (at the Release 2 flip): the nine rows go on sale.
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: carried from hub v3 (architecture-town.md, 2026-11-06), through the Class Kits spec and A5. K3 changes no loop, no store metadata and no place structure. The game-level RISK against Easy.gg BedWars is still Aiden's call. When Release 2's store text is written, keep the word "kit" out of the title, the description and the keywords.
CONTENT LABEL TARGET: 16+ declared (the live label is Mild: Violence Repeated/Mild; paid random items Yes, with ArePaidRandomItemsRestricted respected. K3 adds no descriptor: the bundle has fixed contents, Kits are Gems only, and there is no trading and no free text)
KITS USED: none (carried: petsim does not fit; "Class Kits" is a product name in this game)
PART BUDGET: 0 new parts (hard limit 5000; actual before this cycle: 2,012 Workspace parts, roblox-playtester-k2.md). Also 0 new GuiObjects and 0 new scripts.

What I read:
- luau-notes.
- The Class Kits spec in full (Build Order :554-581, C150 :592-603, sections 3-7).
- A1-A4 and A5.
- state.json: asks 42-51, next_planned R2-S10, R2-C52 and R2-K2, contentRating.
- buglist: R2-K3-C150HIDDEN, R2-C52, R2-K2-ASPECT, R2-KIT-TOASTTIME, R2-CLASSCARD-TILEBG.
- computer-player-a5.md and luau-scripter-k2-play.md.
- In the mirror:
  - KitHarness (all of it);
  - ClassKitService, StoreService, ReceiptService (all of each);
  - MetaConfig: types, isOnSale/isGemOnSale, Packs :796-1082, the ByProductId loop :2061;
  - ClassKits (all of it);
  - MetaUI :1-60, :388-412, :1068-1670, :2590-2790;
  - KitProbe :1-720;
  - Wardrobe flags :208, :789, :1330;
  - WardrobeRules lockedCase;
  - Rewards onBought;
  - Progression;
  - ClassService UnlockBlocker;
  - RewardService MatchHasMeta;
  - MetaHarness metaGrant and clientEvidence;
  - ui/99's ChampionBundleRow block (:1483-1486).

## Overview

K3 cannot be one step. Two facts decide it:
- Aiden publishes whatever state the Studio session is in.
- The nine rows going on sale is exactly what would sell unfinished art.

So K3 splits:
- **K3a (now).** Nothing goes on sale in the place. It adds:
  - one Studio-only runtime switch, `DevBundleSale`, the bundle's twin of `DevKitSale`;
  - C150's Hidden mark rebuilt as a state-aware Shelf mark, so C150 passes before and after the flip (KitMarks stays 8);
  - the GemPath fix the flip would otherwise break;
  - a new check C151 for the Champion Bundle: prompt, live price, A2 eligibility, Aiden's real Studio test purchase, and the receipt counted once.
  
  K3a proves the on-sale client state now, through the two switches.
- **K3b (later).** The nine row values flip in the same reviewed change as the Release 2 Theme switches:
  - `GemEnabled` true on the 8 Kits;
  - `Enabled` true on Bundle_Champion.
  
  This happens once Slice 10's models and icons have landed, and it is the last code change before the Release 2 proof chain.

No price, questionnaire or spending question opens. Pricing is settled (A4).

## Decisions

**D1. Order: split K3; K3b flips the rows as part of the Release 2 flip, never before Slice 10.**

Why:
- **Aiden publishes on sight.** He has published mid-build, mid-preflight and before boards (VoxelWars v447 went out 43 s after a commit, before its board). So every state of the session must be safe to publish. Rows on in the session means rows on sale at the next Alt+P.
- **Rows on today would sell:**
  - stand-in outfits, hat and cape (R2-S10);
  - blank chip icons, and blank ChampionBundleRow Icon2/Icon3 (R2-C52);
  - Roblox's default product icon (88963008124478) in the purchase window.
- **Worse on live.** Theme.KitArt and Theme.Wardrobe are `IS_STUDIO` (Theme.luau:25, :28), and 8a made wearables kit-only. So a buyer's outfit, Champion Hat and Champion Cape would have no model to draw. The dressing room, where A1 shows the outfits, would not exist; Try on falls back to the Shop card. The bundle takes Robux, and the game cannot refund.
- **Most of K3 needs no art and can be proven now:**
  - the bundle's prompt and receipt (ask 45);
  - the price fetch;
  - A2;
  - C150 in the on-sale state.
  
  Doing that now takes it off the release's critical path. It also means the flip is a 9-value change whose result has already been seen through the switches.
- **Rejected alternatives:**
  - All of K3 now: it sells stand-ins.
  - Rows `= IS_STUDIO`, the Theme pattern: every Studio session would sell Kits from now on. C150's rows-off reading (the proof that a rows-off publish shows nothing) could no longer run. The A5 walkthrough and the Shop-layout regressions would break before Slice 10. And the seam tested would differ from the real flip.
  - All of K3 after Slice 10: ask 45 and the C150 fix move onto the release's critical path, and the on-state is seen for the first time at release.

**D2. C150 with rows on: Hidden becomes Shelf, a state-aware mark in the same slot. KitMarks stays 8. Three server marks get state-proof fixes.**
- Hidden proves "rows off shows nothing", which is true only while the rows are off.
- Shelf proves "the client shows exactly the Kit and bundle surfaces on offer to this player, and none came up by itself". That holds:
  - with the rows off;
  - with the rows on;
  - with either Studio switch on.
  
  A mixed state (some rows on, some off) fails.
- Shelf judges each reading the moment it is sent, against an oracle written from the raw row fields and the profile. The oracle never calls Shared.ClassKits.
- **Found here, not in A5's note: GemPath's live part also breaks at the flip.** Its "disabled without DevKitSale" case would buy the Medic Kit for real once GemEnabled is true (KitHarness :934-935). It moves to a stand-in row. Filed as R2-K3-GEMPATH, MEDIUM.
- Rows gains a "one sale state for all nine rows" check. Live gains the prompted-id assertion and both switch states.
- **Rejected alternatives:**
  - A rows-off override inside kitBegin. It needs a Studio seam inside the live sale gate, plus a second seam to reach the client's copy of MetaConfig, and it proves a state the release does not ship.
  - Hidden scoped to K2. That leaves the on-sale client unproven, and C150 would sit at 7 of 8 after the flip.

**D3. The test purchase uses a Studio-only runtime switch, DevBundleSale. Flipping only the bundle row is not safe.**
- Flipping the row puts the R$199 bundle on sale at the next publish, with everything D1 lists. The bundle is the only item here that takes real Robux directly.
- `DevBundleSale` is a player attribute that KitHarness writes during a play session:
  - It exists only on that session's Player, never in the Edit DataModel. No save or publish can carry it.
  - A live server never reads it: every read is under `Config.IsStudio` or sits in a Studio-only module.
  - It is narrower than DevKitSale: Bundle Kind only, real ProductId only.
  - Kits stay "disabled" on the Robux path, because PackRefusal's Kind guard comes first.
- `ReceiptService` is unchanged. `ByProductId` has held 3730470072 since K1 and finds the row whether it is on or off (spec rule 5). So Aiden's real Studio receipt goes through the one ProcessReceipt and is proven on the code that will ship.

**D4. C150 Live already runs ReceiptService.Process with ProductId 3730470072.** It has since K1 (A5 run 4: granted=1 replayed=1 changedOnReplay=0). The spec's "ids go into the rows" is already done: under A4 the bundle is the only product, and its id is in its row. K3a adds two things:
- the stand-in prompt must receive exactly 3730470072, and `ByProductId[3730470072]` must be the Bundle_Champion row;
- the refusal is checked with the switch off and with it on.

C151 Purchase then proves a real Studio receipt through that same Process, and C151 Once replays its real PurchaseId.

**D5. Before anything sells, the checklist in Feature Design section 5 must be green.**
- K3a proves: the price fetch, A2, the copy, the prompt, the receipt, kid safety.
- The rest are preconditions of K3b: models, icons, the product icon, the Theme pairing.

## Feature Scope

- **Flavour:** C-SYSTEMIC. World changes: no. New UI: none.
- **Agents:**
  - luau-scripter: K3a code and harness; later the K3b flip.
  - luau-reviewer.
  - roblox-playtester.
  - computer-player: walkthrough Part 1.
  - Game Master: drives Part 2 with Aiden, because a subagent cannot wait for his click. Every Part 2 step is a harness call, a probe reading or a read.
  - Aiden: the test purchase, the save, the icon OK, the publish.
- **Not needed:**
  - world-builder.
  - ui-designer: no visual change, and ui/99 already measures `ChampionBundleRow.BuyButton` at :1483-1486.
- **Current actuals:**
  - 144 scripts.
  - Workspace 2,012 parts.
  - Schema v3, ac396a5502ad4479 at stage v447.
  - StatsService 40407 bytes / djb2 1721791440.
  - MetaConfig 3940595823, MetaUI 1170984840, KitProbe 4254766813 (A5 GM verification).
  - Live v488, private.
  - Rows as shipped:
    - the 8 Kits have `GemEnabled = false`, `Enabled = false` and no ProductId;
    - Bundle_Champion has `Enabled = false` and `ProductId = 3730470072`.
  - The product: R$199, managed pricing, for sale, default icon.

## Feature Design

### 1. What is safe in the place, point by point

| Point | Sale state in the session | A publish would sell | Save allowed |
|---|---|---|---|
| P0 now (A5 saved) | rows off; no bundle switch exists | nothing new | yes (saved 2026-11-12) |
| P1 K3a edits in progress | rows off; new code half-written | nothing new, but unreviewed live-path code could ship | no. Write each script whole and read it back; save only after P2 |
| P2 K3a reviewed and proven | rows off; switch branches are dead on live (IsStudio false) | nothing new (sales identical to v488) | yes (ask below) |
| P3 a C150 or C151 play session | switches exist only on the play-session Player. The Edit DataModel holds only DevPlayLock. Profile changes go to the Studio DataStore | nothing new | never while play runs or the lock is set |
| P4 Slice 10 and the other Release 2 slices | rows off | nothing new | yes (their own saves) |
| P5 K3b flip in the session | all nine on, Theme.KitArt/Wardrobe true | Release 2, as intended | this is the Release 2 save. From here the session is the release candidate: proofs, board, one-chunk clean-up, preflight, Alt+P |

### 2. The bundle sale switch (DevBundleSale)

**Server (StoreService), the only server reader.** This is load-bearing:
```lua
-- On sale to this player: the row, or in Studio only the bundle switch for the Bundle row with a real id.
function StoreService.OnSale(player: Player, pack: any): boolean
	if PRODUCTS.IsOnSale(pack) then
		return true
	end
	return Config.IsStudio
		and pack.Kind == KITS.BundleKind
		and type(pack.ProductId) == "number"
		and pack.ProductId > 0
		and player:GetAttribute(KITS.DevBundleSaleAttribute) == true
end
-- PackRefusal(pack, profile, loaded, onSale: boolean?): notloaded -> Kind ClassKit "disabled" -> OwnershipRefusal ->
-- if not (if onSale == nil then PRODUCTS.IsOnSale(pack) else onSale) then "disabled"
```

**Client.** Shared.ClassKits and its callers:
- `ClassKits.Flags` gains `DevBundleSale`.
- In `OfferAvailable`, the bundle branch becomes `(PRODUCTS.IsOnSale(pack) or devBundle) and ClassKits.ChampionEligible(view)`, where `devBundle = flags.DevBundleSale == true and ProductId > 0`.
- MetaUI, Wardrobe, WardrobeProbe and KitProbe fill the flag under `Config.IsStudio`.

The switch never skips A2 (eligibility) or ownership.

**What it does not touch:** the Gem path (ClassKitService), ReceiptService, StatsService, PolicyGate, the Starter Pack, the Gem packs, the passes.

### 3. C150 once the rows are on: the Shelf mark

**The oracle** lives in KitHarness, is written from raw row fields, and never calls Shared.ClassKits. Every term below comes from the rows, the profile and the switches:
```
eligible   = Level(Xp) >= Offers.ChampionMinLevel or owned(Starter.OwnedFlag)
             or (Offers.ChampionAfterPurchase and Receipts not empty)
kitOn(k)   = GemPrice > 0 and (k.GemEnabled == true or DevKitSale)
bundleOn   = ProductId > 0 and (bundle.Enabled == true or DevBundleSale)
offer(k)   = not owned(k.OwnedFlag) and kitOn(k)
offer(b)   = not owned(b.OwnedFlag) and bundleOn and eligible
KitCard_<C> and ClassCard_<C>.ClassKitButton shown = owned(flag) or offer(kit)
KitsTitle, KitGrid shown = any KitCard shown
ChampionBundleRow shown = offer(b) and the probe's own price fetch returned a number;
                          its BuyButton label's digits equal that number
room: a product-only row shows = owned(id) or (row.Source and offer(Packs[row.Source]));
      locked = not owned(id); Kit titles have no Source, so they show only when owned
unprompted = 0
mode = "off" (no Kit and no bundle on, on any path) | "on" (all 8 Kits and the bundle on) | "mixed" (anything else; fails)
```

**Client readings.** KitProbe `Run:Invoke("Shelf", <id>)` drives the Shop, the Classes hall and the room itself, then closes them. The walkthrough takes two readings:

| Reading | When | K3a mode | K3b mode |
|---|---|---|---|
| `C150ShelfShipped` | before kitBegin, no switch | off | on |
| `C150ShelfSale` | after kitBegin, both switches on, eligibility pinned | on | on |

Each reading is judged at once by `kitJudge { id }`, because the profile changes later in the run.

**Controls.** Each control is applicable only when the oracle allows it to differ. Every applicable control must differ, and at least one per reading must apply:
- **preview** (ShopPreview on): differs when a surface the oracle hides becomes visible.
- **sourceAlways** (`_SetSourceRule("SourceAlways")`): differs when an outfit the oracle hides is shown.
- **release1** (the owned-only rule): differs when a not-owned product-only row the oracle shows is hidden.
- **priceHeld** (MetaUI's Studio-only price hold): differs when the Champion row the oracle shows is hidden while prices are held.

Expected applicability:

| Reading | Applicable controls |
|---|---|
| K3a off | preview, sourceAlways |
| K3a on | release1, priceHeld |
| K3b on | release1, plus priceHeld if the profile is eligible, or preview if it is not |

**Pure half.** This replaces hiddenPure. The matrix is 6 views × 4 switch states:
- views: stranger, level 10, Starter owner, purchaser, all-Kits owner, bundle owner;
- switch states: none, DevKitSale, DevBundleSale, both.

In every cell, `ClassKits.OfferAvailable` (9 keys), `ClassKits.ShowsInRoom` (every product-only row) and `ClassKits.ChampionEligible` must equal the oracle. Three controls must each disagree at least once:
- a stand-in OfferAvailable without the Champion eligibility;
- the SourceAlways rule;
- the Release1 rule.

They do so in both row states.

### 4. C151, the Champion Bundle check (new; KitMarks stays 8)

C151 is separate from C150. It needs Aiden's hands, and it runs once for ask 45, so C150 stays a repeatable computer-player run.

- **Commands:** `bundleBegin`, `bundlePrompt`, `bundleArm`, `bundleRead`, `bundleEnd` and `check { id = "C151" }`.
- **Attributes:** `BundleMarks` (0-5) and `Check_C151` on ServerStorage.VoxelTest.
- **Marks:** Prompt, Price, Eligible, Purchase, Once. Each mark's control is in the C151 table below.
- **Snapshot window:** C151 runs inside its own metaGrant snapshot window, so Aiden's Studio profile ends exactly as it began.

### 5. Sale-readiness checklist (before anything sells)

| Item | Proven by | When |
|---|---|---|
| The live price fetch for 3730470072; the button stays hidden until it loads (never 0, never stale, never PreviewRobux outside ShopPreview) | C151 Price (price-hold control) and C150 Shelf C150ShelfSale (priceHeld) | K3a, and every C150 run after |
| Same name and text in the Roblox window and the Shop: GetProductInfo Name/Description = row Name/Desc ("250 Gems, the Champion Hat and the Champion Cape. One per account.") | C151 Price | K3a |
| A2 eligibility on stored v3 records and on the live view (Level 9 no, Level 10 yes, Starter yes, any receipt yes, owner never offered) | C151 Eligible, Shelf's pure matrix | K3a |
| The prompt carries 3730470072; the 8 Kits never prompt Robux | C151 Prompt, C150 Live | K3a, K3b |
| One real receipt grants exactly +250 Gems, the hat, the cape and the flag once; its replay changes nothing; the row hides | C151 Purchase and Once | K3a (Aiden) |
| Honest copy: no "% off", value, limited, timer or urgency strings in Meta.ClassKits.Copy, the bundle row or the product; "One per account" is a stated limit; the Kit sheet's same-stats line (A5) | the reviewer greps; A5 run 4 | K3a review |
| Kid safety (spec section 6): fixed contents, no roll, no trading, no free text, PolicyGate untouched (the Gem Chest's own block covers the bundle's Gems where paid random items are restricted), no unprompted offer, one ProcessReceipt, nothing on PromptProductPurchaseFinished | Unprompted, Shelf, the reviewer, remote-audit R2 | K3a, K3b |
| The real outfits, hat and cape models | R2-S10 | K3b precondition |
| Every product-only icon draws: C52 reports 0 of the 18 ids, so the sheet chips and Icon2/Icon3 are filled | R2-C52 | K3b precondition |
| The product icon is not Roblox's default, or Aiden waives it | ask below | K3b precondition |
| The rows are on only together with Theme.KitArt and Theme.Wardrobe on | the preflight grep (Build Order) | K3b |
| Schema v3 unchanged (StatsService byte-identical) | mirror-gate S2 | every gate |

## Script Modifications

Locate every edit by string, never by line number. Line numbers below are mirror Source lines. Re-read each Source in Studio before editing. MetaConfig edits are serialized with Slice 10's.

**MetaConfig (ModuleScript) — ReplicatedStorage.Shared.MetaConfig**
- **CURRENTLY:** Meta.ClassKits has DevSaleAttribute "DevKitSale". The Packs comments say "GemEnabled stays false until K3" (:852) and "Off until K3" (:984-985).
- **CHANGE (K3a):**
  - Add `DevBundleSaleAttribute = "DevBundleSale",` after DevSaleAttribute, with the comment "Studio only: this player attribute (KitHarness writes it) puts the Champion Bundle's Robux prompt on sale for that player".
  - Comments: "until K3" becomes "until K3b (the Release 2 flip, with Theme.KitArt and Theme.Wardrobe)".
  - **No value changes.**
- **CHANGE (K3b, later):**
  - The 8 Kit rows: `GemEnabled = false` → `GemEnabled = true`.
  - Bundle_Champion: `Enabled = false` → `Enabled = true`.
  - Update the comments.
  - Kits keep `Enabled = false` and no ProductId (A4); C150 Rows catches a wrong flip.
- **READS:** none new.
- **EDGE CASES:** never clear 3730470072. A half flip fails C150 Rows and the preflight.
- **INTERACTION:** every Products/ClassKits reader. The Edit-mode require cache means checking edits by `.Source` text or in a fresh play session.

**ClassKits (ModuleScript) — ReplicatedStorage.Shared.ClassKits**
- **CURRENTLY:** `Flags = { DevSale, Rule }`. The bundle is on offer when `IsOnSale and ChampionEligible`.
- **CHANGE:**
  - `export type Flags = { DevSale: boolean?, DevBundleSale: boolean?, Rule: string? }`.
  - OfferAvailable's bundle branch as in section 2.
  - A header line: flags.DevBundleSale is Studio only, and the caller reads it under Config.IsStudio.
- **READS:** Products rows only.
- **EDGE CASES:** the switch with no ProductId is not on offer. ChampionEligible and ownership still apply. The Kit branch is unchanged.
- **INTERACTION:** MetaUI, Wardrobe, WardrobeRules (ChipShown), KitProbe, WardrobeProbe, KitHarness, WardrobeHarness (its explicit flags omit the new field, so they behave as today).

**StoreService (ModuleScript) — ServerScriptService.Server.Services.StoreService**
- **CURRENTLY:** `PackRefusal(pack, profile, loaded)`; the on-sale test is `PRODUCTS.IsOnSale`.
- **CHANGE:**
  - New `StoreService.OnSale(player, pack)` (section 2).
  - `PackRefusal(pack, profile, loaded, onSale: boolean?)`: nil means today's IsOnSale. Notloaded, the Kit Kind guard and OwnershipRefusal still come first.
  - `promptFrom` passes `StoreService.OnSale(player, pack)`.
  - Header doc.
- **READS:** the Meta.ClassKits.DevBundleSaleAttribute player attribute, Studio only.
- **EDGE CASES:**
  - C46, C47 and KitHarness Ledger call PackRefusal with three arguments and behave as today.
  - On a live server OnSale is the same as IsOnSale for every row.
  - Kits answer "disabled" with any switch on.
- **INTERACTION:** ReceiptService unchanged. No new remote.

**MetaUI (ModuleScript) — StarterPlayer.StarterPlayerScripts.Controllers.MetaUI**
- **CURRENTLY:**
  - `kitFlags()` → `{ DevSale }` (:1147).
  - kitView takes the bundle price through `offerRobux`, which requires IsOnSale (:1218, :1078).
  - promptBundle requires IsOnSale (:1407).
  - robuxPrice has no hold (:392).
- **CHANGE:**
  - (a) `kitFlags()` adds `DevBundleSale = Config.IsStudio and player:GetAttribute(KITS.DevBundleSaleAttribute) == true`.
  - (b) A new local `bundleOnSale(pack)`: `META.Products.IsOnSale(pack)`, or `kitFlags().DevBundleSale` with a real ProductId.
  - (c) kitView's bundle price becomes PreviewRobux in ShopPreview, else `robuxPrice(pack.ProductId, Enum.InfoType.Product)` when bundleOnSale, else nil. It is still never 0. offerRobux is unchanged for the Starter Pack and the passes.
  - (d) promptBundle uses `not bundleOnSale(pack)` instead of `not META.Products.IsOnSale(pack)`. It still fires only `Store_PromptProduct("Bundle_Champion")` from a button handler.
  - (e) Studio-only price hold:
    - add a module local `pricesHeld = false`;
    - robuxPrice returns nil first thing while it is held (no fetch);
    - `MetaUI._Test()` gains `HoldPrices(on)`, which sets it, then runs renderAll and refreshOffer;
    - KitProbe's Init deps gain the same `HoldPrices`.
  - (f) In the Init IsStudio block (:2606), the DevBundleSale attribute change connects to renderAll.
  - (g) A header line.
- **READS:** the new attribute under IsStudio; GetProductInfo, as today.
- **EDGE CASES:**
  - On live, pricesHeld can never be set: `_Test` asserts IsStudio, and the KitProbe Init block is Studio-only.
  - A late price re-renders the open Shop (unchanged).
  - Nothing runs on any purchase-finished signal.
- **INTERACTION:** ui/32's rows; Rewards; KitProbe.

**Wardrobe (ModuleScript) — StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe**
- **CURRENTLY:** `flags()` → `{ DevSale, Rule }` (:208); the IsStudio block listens to DevKitSale (:1330).
- **CHANGE:**
  - `flags()` adds `DevBundleSale = Config.IsStudio and player:GetAttribute(META.ClassKits.DevBundleSaleAttribute) == true`.
  - Under IsStudio, connect the DevBundleSale attribute change to render.
  - Nothing else.
- **EDGE CASES:** this is Theme.Wardrobe-gated (Studio until Release 2). Without the flag, the room would hide the Champion items while the Shop showed the bundle (an A1 mismatch).

**WardrobeProbe (Studio only) — StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe**
- **CHANGE:** `flags()` (:275) adds DevBundleSale, for parity with the room. C133 never sets it, so C133 is unchanged.

**KitProbe (Studio only) — StarterPlayer.StarterPlayerScripts.Controllers.KitProbe**
- **CHANGE:**
  - Add `devBundleSaleOn()`.
  - `rowsAsShipped()` becomes `saleState()`: `{ devSale, devBundleSale, kitsGemOnSale = n of 8, bundleOnSale, mode }`.
  - The "Hidden" reading is removed (it now answers "unknown reading").
  - The new "Shelf" reading returns:
    - `{ id, ok, mode, state, probePrice, real = { kitsTitle, kitGrid, cards = { [kitKey] = bool }, cardsFound, champion, championLabel, classButtons = { [classId] = bool }, classButtonsFound, roomOpen, room = { Outfit|Head|Cape|Title = { shown = {ids}, locked = {ids} } }, unprompted } }`;
    - `control = { preview = {...}, sourceAlways = { outfits = {ids} }, release1 = { shown = {ids} }, priceHeld = { champion } }`.
    
    `ok` means "completed with every control run". The judgment is kitJudge's.
  - The new "Bundle" reading (C151Price / C151Owned) returns:
    - the Champion row: shown, Title, Description, the BuyButton label;
    - the Icon, Icon2 and Icon3 images;
    - the probe's own `pcall(MarketplaceService.GetProductInfo, …, 3730470072, Enum.InfoType.Product)`: PriceInRobux, Name, Description, IconImageAssetId;
    - the room's Head and Cape Champion cards (shown, locked);
    - the control: the row while prices are held, then again after release.
  - `champion()` (RoomHead/RoomCape) builds its flags with DevBundleSale too.
  - The Deps type gains `HoldPrices`.
  - When the bundle is on sale on some path, a reading waits up to 4 s for the price. The wait decides nothing.
  - Every reading restores ShopPreview, the Source rule and the price hold, then closes everything.
  - Read-only: it never fires a remote.

**KitHarness (Studio only) — ServerStorage.VoxelTest.KitHarness**
- **CHANGE:**
  1. MARK_NAMES: "Hidden" becomes "Shelf". The evidence constants become C150ShelfShipped, C150ShelfSale and C150Unprompted (kept); C150HiddenClasses is retired. New: C151Price, C151Owned.
  2. **Oracle (section 3):** `oracleEligible`, `oracleShelf(profile, switches, probePrice)`. Built from row fields, Progression.FromXp and the ledger. No ClassKits call.
  3. **shelfPure()** replaces hiddenPure (section 3's matrix and its three controls).
  4. **kitJudge { id }:**
     - judges a stored Shelf or Bundle evidence against the profile, the player's switch attributes and Config now;
     - stores `judged[id]`, kept for the session (kitBegin does not clear it);
     - returns `{ ok, id, pass, mode, controlFailed, evidence }`;
     - checks that the client's saleState equals the server's.
  5. **Rows:** inside `rowProblems`, from `input.packs`, all 8 Kits' `GemEnabled == true` and the bundle's `Enabled == true` must share one value, else "mixed sale state". New control C: a stand-in packs table with only the Tank Kit's GemEnabled flipped must be caught.
  6. **GemPath live:** the "disabled" case becomes `ClassKitService._TestBuy(p, FUNDS_KIT, standRows)` with DevKitSale nil. `standRows` is `table.clone(PRODUCTS.Packs)` with a clone of the Medic Kit row set to `GemEnabled = false`. The shared Packs table is never written.
  7. **Live:**
     - Use `StoreService.OnSale`.
     - First, with DevBundleSale cleared for one call: refusal "disabled" with 0 prompts while the row is off (K3a), or "none" with 1 prompt while it is on (K3b).
     - Then, with the switch restored: "none". The stand-in `(player, productId)` must receive exactly 3730470072, and `ByProductId[3730470072] == bundle row`.
     - The 8 Kit keys: "disabled", no prompt.
     - The rest as today.
     - Expected prompts: (row on and 1 or 0) + 1.
     - Evidence adds `promptedId=3730470072` and `prompts=<n> of <expected>`.
  8. **kitBegin:**
     - also sets DevBundleSale true;
     - pins eligibility: if no A2 rule holds, add Xp (Op "Add", Path "Xp", as RewardService does) up to the first Xp of Offers.ChampionMinLevel;
     - returns `{ ok, gems, devBundleSale, eligibleBy = "level"|"starter"|"purchase", pinned }`.
     
     A harness match pays no meta (RewardService.MatchHasMeta), so no level reward lands. kitEnd's restore puts Xp back.
  9. **kitEnd:** clears DevBundleSale before the restore.
  10. **C151:**
      - `bundleBegin`:
        - refuses while a C150 run or a snapshot is active;
        - takes a metaGrant snapshot;
        - forgets Bundle_Champion, Head_ChampionHat and Cape_Champion in memory and in the Studio store (`forget`);
        - pins eligibility as kitBegin does;
        - sets DevBundleSale true and leaves DevKitSale nil.
      - `bundlePrompt`: the Prompt mark.
      - `bundleArm`: deep copy of the profile, plus the log positions; requires the bundle not owned.
      - `bundleRead`: waits up to 15 s for exactly one new Receipts key, then computes Purchase and the server half of Once.
      - `bundleEnd`: clears DevBundleSale, restores, tallies.
      - `check C151`: computes Eligible, joins Price (`judged.C151Price`) and Once (`judged.C151Owned`), writes BundleMarks.
      - `BotHarness.Extend` takes `checkIds = { "C150", "C151" }`.
  11. **PureMarks():** Hidden becomes Shelf (the pure half), plus Eligible's records part.
  12. **Header doc** rewritten for Shelf and C151.
- **EDGE CASES:**
  - Never assign MarketplaceService.ProcessReceipt.
  - Every store write is pcall'd UpdateAsync (E4), as in forget and metaGrant.
  - C151 restores the Studio profile, which drops the real Studio receipt from the Studio ledger. That is Studio only: Roblox does not redeliver a granted test receipt.

**Not changed:** StatsService (byte-identical), ReceiptService, ClassKitService, Net, RateLimiter, PassService, CrateService, PolicyGate, Rewards, Theme (until K3b), Main, ui/32, ui/33, ui/99.
- The bundle toast is already Rewards' pack branch: "CHAMPION BUNDLE" with "+250 Gems, Champion Hat, Champion Cape".
- PassService.Publish already writes Pass_Bundle_Champion.

## Data Flow (changed or exercised rows only)

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Store_PromptProduct (reused; on-sale check extended for Studio) | RemoteEvent | C→S | `packKey: string` | Guard (gap 2 s, profile loaded); IsId; `Packs[packKey]` exists; PackRefusal in order: notloaded; Kind ClassKit "disabled"; owned / classfirst; on sale = `StoreService.OnSale(player, pack)` (IsOnSale, or in Studio only DevBundleSale for the Bundle row with a real ProductId), else "disabled" | `PromptProductPurchase(player, 3730470072)` only; grants nothing |
| ProcessReceipt (callback, unchanged) | MarketplaceService callback | Roblox→S | receipt (PlayerId, ProductId, PurchaseId) | player in the server; profile loaded; `ByProductId[3730470072]` = Bundle_Champion, found whether the row is on or off; PurchaseId ledger | CommitReceipt: +250 Gems, Own Head_ChampionHat, Cape_Champion, Bundle_Champion; `Bought { pack, gems, key, owns }` |
| ClassKit_Buy (unchanged) | RemoteEvent | C→S | `kitKey: string` | as built (K1) | as built |

Server → client pushes:
- unchanged, plus the player attribute `DevBundleSale` (Studio only; KitHarness writes it);
- `Pass_Bundle_Champion` (PassService) after the grant;
- `Profile_Sync` with the owned ids, which hides the Champion row.

## Config (new rows only)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Meta.ClassKits.DevBundleSaleAttribute | string | "DevBundleSale" | StoreService, MetaUI, Wardrobe (under Config.IsStudio); KitProbe, WardrobeProbe, KitHarness (Studio-only modules) | the bundle's Studio test sale, one switch name |

K3b value changes, which are not new rows:
- `Products.Packs.ClassKit_<Class>.GemEnabled` false → true (8 rows);
- `Products.Packs.Bundle_Champion.Enabled` false → true (1 row).

Nothing else changes: no Kit `Enabled`, no ProductId, no price.

## Existing System Interactions

- **ReceiptService:** unchanged. Aiden's real receipt and the harness receipts both go through `Process`. Rule 5 is proven on a real receipt in K3a: the row is off, and the grant still lands.
- **StatsService:** unchanged. The Xp pin and the snapshot use existing `_Test` and metaGrant paths. `StatsService.View` feeds Eligible's live part.
- **PassService:** `Pass_Bundle_Champion` after the grant, as today.
- **Rewards:** the bundle toast is the pack branch. R2-KIT-TOASTTIME (2.2 s) applies to it and is not a K3 blocker.
- **CrateService / PolicyGate:** untouched. The bundle's Gems can buy a Gem Chest only where CrateService allows paid random items.
- **ClassService:** the Level pin makes the Forager's Level 10 unlock button active and may light the Classes badge. Nothing unlocks by itself (UnlockBlocker :86). The snapshot restores it.
- **MetaHarness C31, C46, C47:** PackRefusal's 4th argument is optional, so these are unchanged. Rerun them as regression.
- **WardrobeHarness C133:** its pure flags are explicit and unchanged. Its client probe flags gain DevBundleSale (parity).
- **The room (2a):** WardrobeRules.lockedCase already shows "Champion Bundle ›" for a bundle-sourced row. With the switch on and the player eligible, the hat and cape cards show locked. Their sheet's RobuxButton calls promptBundle.
- **ui/99:** already measures `ChampionBundleRow.BuyButton` (:1483-1486). No change.
- **R2-K2-ASPECT:** MetaUI setKitPhone reads `layout:FindFirstChildOfClass("UIAspectRatioConstraint")` (:1621). The constraint sits under KitGrid's UIGridLayout, not under KitGrid. The K3a playtester confirms with `inspect_instance` on `…KitGrid.UIGridLayout`, and then the item closes.
- **R2-CLASSCARD-TILEBG and R2-KIT-TOASTTIME:** optional LOW items. Not K3 blockers.

## Check C150 (K3a changes; 8 marks; each control must fail first)

| Mark | K3 change | Proves | Control that must fail first |
|---|---|---|---|
| Rows | + one sale state | as built, plus: all 8 Kits' GemEnabled and the bundle's Enabled are one value (all off before K3b, all on after); Kits never Enabled and never with a ProductId | A (outfit in a chest) and B (Kit Enabled), as built, + C: a stand-in with only the Tank Kit's GemEnabled flipped is caught "mixed sale state" |
| Ledger | none | as built (PackRefusal 3-argument form) | as built |
| Live | switch + id | switch off: "disabled"/0 prompts (row off) or "none"/1 (row on). Switch on: "none", the stand-in prompt receives exactly 3730470072, `ByProductId[3730470072]` is the bundle row. 8 Kits "disabled". Process with 3730470072 granted once; replay unchanged; "owned" after | as built: a "retry" with a fresh PurchaseId counts as a second grant |
| Class | none | as built | as built |
| GemPath | stand-in "disabled" | "disabled" on a stand-in clone (GemEnabled false, no DevKitSale), so it holds with the real rows on; the rest as built | as built (no funds check: a 100-Gem wallet would own the Kit) |
| Reconcile | none | as built | as built |
| Shelf (replaces Hidden) | new | pure: Shared.ClassKits equals the oracle over 6 views × 4 switch states. Client: C150ShelfShipped and C150ShelfSale each show exactly the oracle's Shop cards, title, grid, Champion row (with its live price), class buttons and room cards; mode never "mixed"; 0 unprompted | pure: no-eligibility OfferAvailable, SourceAlways and Release1 each disagree somewhere. Client: every applicable control (preview, sourceAlways, release1, priceHeld) differs, at least one per reading |
| RoomSource | flags | as built; RoomHead/RoomCape judge shownOk with DevBundleSale in the flags | as built (Release1) |

## Check C151 (new; BundleMarks 5; Check_C151)

| Mark | Proves | Control that must fail first |
|---|---|---|
| Prompt | `bundlePrompt` on the live player with a stand-in prompt: switch off "disabled", 0 prompts (row off; K3b: "none", 1). Switch on "none", exactly one prompt to 3730470072. A stand-in bundle row with no ProductId plus the switch: "disabled". The 8 Kits "disabled" with both switches | the same call through stand-in rows whose bundle carries ProductId 1 must be caught by the id assertion |
| Price | C151Price, judged at once: the row shows. Its BuyButton label's digits equal the probe's own `GetProductInfo(3730470072).PriceInRobux` (> 0). Title/Description equal the row's Name/Desc, and GetProductInfo's Name/Description equal them too. ShopPreview off. Reported, not judged in K3a: Icon2/Icon3 images (R2-C52) and IconImageAssetId (default until the ask) | MetaUI price hold: the row is hidden while held, and shows again after release |
| Eligible | stored v3 records (fresh; last Xp of Level 9; first Xp of Level 10; Starter flag only; one ledger entry only; a bundle owner at Level 10) → ChampionEligible and `OfferAvailable(Bundle, view, { DevBundleSale = true })` equal the oracle. Live: `StatsService.View(p)` Level = FromXp(Xp), Offers.Purchased = (ledger not empty), ChampionEligible(view) = oracle(profile) | a stand-in eligibility without the Level threshold disagrees on the fresh record |
| Purchase | Aiden's real Studio test purchase, read by `bundleRead` against `bundleArm`'s copy: exactly one new Receipts key (not "TEST-K-"); Gems exactly +250; Owned.Cosmetics gains exactly Head_ChampionHat, Cape_Champion, Bundle_Champion; every other field deep-equal; Pass_Bundle_Champion true; exactly one Bought (key Bundle_Champion, pack 3730470072); no Error. K3a evidence "row Enabled=false at grant" | the same check over a stand-in after with a second +250 and a second receipt must reject it |
| Once | refusal "owned" with 0 prompts (switch on); the real PurchaseId replayed through ReceiptService.Process → PurchaseGranted, profile deep-equal, 0 Bought; client C151Owned: the Champion row hidden, and the room's hat and cape cards shown with no Lock | a fresh PurchaseId through Process changes the profile (+250) |

## Build Order

**K3a (now)**
1. **luau-scripter, Edit.** Write each script whole and read back its first and last 10 lines.
   - Order: MetaConfig → ClassKits → StoreService → MetaUI → Wardrobe → WardrobeProbe → KitProbe → KitHarness.
   - Verify:
     - StatsService is 40407/1721791440;
     - ReceiptService, ClassKitService and Net hashes are unchanged;
     - `script_grep "DevBundleSale"`: reads only in StoreService.OnSale, MetaUI (kitFlags and the Init IsStudio block), Wardrobe (flags and the IsStudio block), WardrobeProbe, KitProbe; writes only in KitHarness; the definition in MetaConfig;
     - `PromptProductPurchaseFinished`: 0 hits;
     - `ProcessReceipt`: one assignment;
     - in Edit, the rows are as shipped;
     - `KitHarness.PureMarks()` from a fresh clone: every pure half passes and its control failed;
     - Selene and StyLua are clean.
2. **Game Master:** Studio hashes; mirror (144 scripts); `foreman.mjs mirror-gate T-Interactive/games/voxelwars` with remote-audit 0 findings and S2 clean.
3. **luau-reviewer, focus list:**
   - (1) OnSale equals IsOnSale on a live server, and the switch is Bundle-only with a real id.
   - (2) Every DevBundleSale read is under IsStudio or in a Studio-only module.
   - (3) pricesHeld can only be set through Studio paths.
   - (4) promptBundle fires only from button handlers.
   - (5) The oracle does not call ClassKits.
   - (6) GemPath's stand-in rows never write the shared Packs table.
   - (7) The Xp pin is restored.
   - (8) No harness ProcessReceipt.
   - (9) The honest-copy grep.
   - Loop until PASS.
4. **roblox-playtester, Tests 1-8.** Manifest deltas:
   - 144 scripts, no new remote;
   - Meta.ClassKits.DevBundleSaleAttribute referenced by the six readers;
   - rows as shipped in Edit;
   - 2,012 parts and 0 GuiObject change;
   - 0 TextBox;
   - R2-K2-ASPECT confirmed under the UIGridLayout;
   - the server boots clean.
5. **luau-scripter play run** (frame-free where possible):
   - C150 (amended), C31, C46, C47, C130, C133.
   - The K3b rehearsal: after a metaGrant snapshot, set both switches in a Server chunk, then run every check whose probe opens ShopPanel, ClassesPanel or LockerPanel. At least: C53 (shop half), C94, C97, C100, C130, C133. Grep CutsceneProbe, WardrobeProbe and KitProbe for those panel names to complete the list.
   - Then clear both switches and restore.
   - Findings that come only from the extra visible surfaces are test fixes now, or buglist items that block K3b.
6. **computer-player:** walkthrough Part 1, on Aiden's session (ask below).
7. **Game Master with Aiden:** walkthrough Part 2 (C151, ask 45).
8. **Aiden saves the place** (ask). The Game Master records:
   - ask 45 resolved;
   - R2-K3-C150HIDDEN and R2-K3-GEMPATH fixed;
   - R2-K2-ASPECT closed.

**K3b (the rows' half of the Release 2 flip)**

Preconditions, all required:
- R2-S10 filed and saved.
- R2-C52 closed: C52 reports 0 of the 18 product-only ids.
- The product icon is set, or Aiden waives it.
- Every other Release 2 slice is complete, reviewed and saved.
- The K3a rehearsal is green.

Steps:
1. **luau-scripter:** one change.
   - MetaConfig's 9 values and their comments.
   - In the same change: Theme `local KIT_ART_ENABLED = true` and `local WARDROBE_ENABLED = true` (the 8a/2a Release 2 lines). Never the rows before those two lines.
   - Also refresh the ClassKitService and StoreService header comments.
2. **Game Master:**
   - The mirror diff shows exactly those lines plus comments.
   - mirror-gate.
   - Preflight text assertion on the mirror:
     - MetaConfig: `GemEnabled = true` ×8 and `GemEnabled = false` ×0;
     - the Bundle_Champion block: `Enabled = true` and `ProductId = 3730470072`;
     - no Kit block with `Enabled = true` or a ProductId;
     - Theme: both lines `= true`.
     
     Any other combination: STOP. A publish read before K3b expects the opposite set: 8 false, the bundle false, both Theme lines `= IS_STUDIO`.
3. **luau-reviewer:** a diff-only review.
4. **C150 in play:** Part 1 with its K3b expectations, plus the rehearsal list on the real rows. C151 is not required; an optional second purchase on the real row with no switch is allowed.
5. **The 2e chain:**
   - playtester Tests 1-8;
   - the Release 2 computer-player walkthrough;
   - the board;
   - the one-chunk clean-up;
   - the preflight;
   - Aiden presses Publish;
   - then published-versions with chunk sizes, and `schema-snapshot` (v3, hash unchanged).
   
   Never write a "passed" line before the preflight is done.

## Part Budget impact

- Parts: 0.
- GuiObjects: 0.
- Scripts: 0 new; 144 stay.
- Images: none new.
- Only Studio-only test code grows (KitHarness, KitProbe).

## PLAY-TEST WALKTHROUGH

Goal:
- **Part 1 (computer-player):**
  - With no switch on, prove that the client shows exactly the shipped offers (none in K3a).
  - With both Studio switches on, prove the same on-sale state the K3b flip will ship.
  - Keep A5's real-input room, Builder buy, Tank and Medic steps.
  - Prove the bundle's prompt id and its single receipt.
- **Part 2 (Game Master with Aiden):** Aiden's one Studio test purchase of the Champion Bundle grants exactly 250 Gems, the hat and the cape once, and the row then hides.

Proof:
- **Part 1:** ServerStorage.VoxelTest `KitMarks` 8 and `Check_C150` true, within 10 s of step 17. Read with: `local t = game:GetService("ServerStorage").VoxelTest; return tostring(t:GetAttribute("KitMarks")) .. " " .. tostring(t:GetAttribute("Check_C150"))`. Expect "8 true".
- **Part 2:** `BundleMarks` 5 and `Check_C151` true, within 10 s of step P12. Read with: `local t = game:GetService("ServerStorage").VoxelTest; return tostring(t:GetAttribute("BundleMarks")) .. " " .. tostring(t:GetAttribute("Check_C151"))`. Expect "5 true".
- Both are read with execute_luau, datamodel "Server". KitHarness's tallies and BotHarness's check write them.

Controls:
- E on a station's StationPrompt (the HubStation part, Station "Shop" or "Classes"), by user_keyboard_input.
- Q or Backspace closes a panel.
- Left click by user_mouse_input, `instance_path` "LocalPlayer.PlayerGui.HubPanels…".
- The mouse wheel over `…ShopPanel.Body.Scroll`. Setting CanvasPosition in a Client chunk is a transport; report it as one.
- Part 2 only: Aiden's own mouse on `ShopPanel.Body.Scroll.ChampionBundleRow.BuyButton`, then Buy in the Roblox test-purchase window.
- No Studio shortcuts.

Hazards per zone:
- **Workspace.Map (the hub town):** none. Falling off the island respawns you at the terrace; dying here is not expected.
- **The dressing room:** CameraType Scriptable while it is open is expected. No chunk may span a room open or close.
- **Step 15 (kitGemPath):** a harness Duels match with one idle bot. Leaving and returning is expected. Send no input during the call.

Preconditions (A5's, plus K3a's):
- Aiden's PC has no game in front, unless he says "Run it anyway".
- Client RenderStepped > 0.
- DevPlayLock nil. Claim it as "c150-player <os.time()>" (Part 1) or "c151-purchase <os.time()>" (Part 2), and clear it in Edit after stopping.
- K3a is built, reviewed and gate-clean.
- Rows as shipped in K3a (8 Kits GemEnabled false, Bundle_Champion Enabled false with 3730470072).
- The profile owns the Builder (as A5).
- No TestCall, AgentHelpers or WardrobeClone.

Rules for every step (A5's, plus one):
- Harness call (Server): `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<command>", <args or {}>))`.
- Probe reading (Client): `return game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.KitProbe.Run:Invoke("<reading>", "<evidence id>")`.
- Evidence (Server): `call:Invoke("clientEvidence", { id = "<id>", json = [==[<the answer>]==] })`. Paste the answer whole.
- **New:** for every Shelf or Bundle answer, call `call:Invoke("kitJudge", { id = "<id>" })` straight after its clientEvidence and expect pass true.
- Probes drive and close the UI themselves.
- No overlapping chunks.
- Re-read lagging values for up to 5 s.
- Compare button labels case-insensitively.
- kitBegin and bundleBegin run once per session.

**Part 1 steps (C150, computer-player)**
1. **Start play.**
   - `get_studio_state` lists Server and Client; RenderStepped > 0.
   - ProfileLoaded true within 30 s.
   - `Remotes.ClassKit_Buy` is a RemoteEvent.
   - The player attributes DevKitSale and DevBundleSale are nil.
   - The console is clean.
2. **metaPing:** ok, profileLoaded, schema 3.
3. **The Shop with no switch.**
   - character_navigation to the Station "Shop" part; read its run-time position on the Client first. Press E.
   - Expect ShopPanel visible.
   - K3a: KitsTitle, KitGrid and ChampionBundleRow Visible false.
   - Client: `Run:Invoke("Shelf", "C150ShelfShipped")`.
   - Expect, in K3a:
     - ok true, mode "off";
     - state: devSale false, devBundleSale false, kitsGemOnSale 0, bundleOnSale false;
     - every real.cards value and real.champion false;
     - every real.classButtons value false;
     - every room list empty;
     - unprompted 0.
   - Send it, then kitJudge. Expect pass true, mode "off", applicable controls preview and sourceAlways, both differing.
   - K3b: mode "on", kitsGemOnSale 8, bundleOnSale true; kitJudge pass true.
4. **Classes with no switch.**
   - E at the Station "Classes" part.
   - K3a: all 8 `ClassesPanel.Body.ClassCard_<Id>.ClassKitButton` Visible false. K3b: all 8 visible.
   - Press Q.
5. **kitBegin, with every panel closed** (check on the Client first).
   - Expect `{ ok = true, gems = 1000, devBundleSale = true, eligibleBy = <"level"|"starter"|"purchase">, pinned = <bool> }`.
   - Player attributes: DevKitSale true, DevBundleSale true, Gems 1000; AccountLevel ≥ 10 when pinned.
   - Pass_ClassKit_Knight, Pass_ClassKit_Builder, Pass_ClassKit_Scout and Pass_Bundle_Champion not true.
6. **The room by real input (A5 6a-6g), with 6e changed.**
   - Classes E. All 8 ClassKitButtons read "Kit"; Knight BuyButton reads "4,500g".
   - Click `ClassCard_Knight.ClassKitButton`. Expect the sheet with OfferId "ClassKit_Knight" and OpenedFrom "Classes", and Scriptable in a fresh chunk.
   - Sheet:
     - OfferName "Knight Kit";
     - OfferLine "Same stats as earning the Knight";
     - Chip1 "Squire's Gambeson", Chip2 "Title: Squire", Chip3 "Includes the Knight class";
     - GemButton "220 Gems" (do not click it).
   - Click BackButton.
   - **6e:** OutfitChip shows all 8 `ItemCard_Outfit_*` locked. HeadChip shows `ItemCard_Head_ChampionHat` with Icon.Lock visible. CapeChip shows `ItemCard_Cape_Champion` locked. The bundle is on offer through DevBundleSale, with eligibility pinned.
   - Click `StageControls.CloseButton`. Expect ClassesPanel visible and 0 WardrobeClone. In a fresh chunk: Custom.
7. **The room probes.** Press Q.
   - RoomOutfit as A5.
   - RoomHead and RoomCape: ok true with real.onOffer true, real.shown true, shownOk true.
   - Send each. Then camera Custom and no panel visible.
8. **Shelf with the sale on.**
   - Client: `Run:Invoke("Shelf", "C150ShelfSale")`.
   - Expect:
     - ok true, mode "on", devSale true, devBundleSale true;
     - all 8 real.cards true, kitsTitle and kitGrid true;
     - all 8 classButtons true;
     - champion true, with championLabel digits equal to probePrice (a number > 0; Aiden's account may see about 80% of R$199);
     - room: Outfit locked 8; Head locked { Head_ChampionHat }; Cape locked { Cape_Champion }; Title none;
     - unprompted 0.
   - Send it, then kitJudge. Expect pass true, mode "on", applicable controls release1 and priceHeld, both differing.
9. **The Shop with the sale on (A5 step 8).**
   - E at Shop. Expect KitsTitle, KitGrid and 8 KitCards.
   - Also `ChampionBundleRow` Visible, with its BuyButton label equal to step 8's championLabel.
   - **Never click ChampionBundleRow.BuyButton.**
   - Bring `KitCard_Builder` into view (the Champion row sits above the grid).
   - Expect "220 Gems" and Builder ClassLine "You own the Builder".
10. **The real Builder buy with the ToastWatch** (A5 step 9, unchanged): one show "BUILDER KIT"; Gems 780; OWNED.
11. **The Tank** (A5 step 10).
12. **The Medic, short of Gems** (A5 step 11): "120 more Gems needed", Gems 100.
13. **Classes after the buy** (A5 step 12).
14. **Unprompted** (A5 step 13): C150Unprompted, real.count 0, control.counted 1.
15. **kitGemPath.** Expect ok true, pass true, and the evidence "records: 5 refusals read; control failed as expected | live: disabled on a stand-in row; junk quiet 6/6; bought ClassKit_Knight for 220 Gems; control failed as expected". Mode nil after.
16. **kitReceipts.** Expect ok, granted 1, replayed 1, changedOnReplay 0, pass true, and evidence "…promptedId=3730470072 prompts=1 of 1 (K3b: 2 of 2)…; control failed as expected". No Roblox window appears: every prompt here goes to the harness's stand-in.
17. **check { id = "C150" }.** Expect pass true and "KitMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Ledger=pass | Live=pass | Class=pass | GemPath=pass | Reconcile=pass | Shelf=pass | RoomSource=pass". Read the Proof.
18. **kitEnd.**
    - ok, restore ok, marks 8.
    - DevKitSale and DevBundleSale nil.
    - AccountLevel, Gems and Pass_* back at the snapshot.
    - Stop play; Edit. Clear DevPlayLock. No strays.

**Part 2 steps (C151, Game Master with Aiden; K3a)**

- P1. **Start play.** Same checks as Part 1 step 1. Then metaPing.
- P2. **bundleBegin, with every panel closed.**
  - Expect `{ ok = true, devBundleSale = true, eligibleBy, pinned, owned = false }`.
  - Attributes: DevBundleSale true, DevKitSale nil, Pass_Bundle_Champion not true.
- P3. **bundlePrompt.** Expect pass true, with the evidence "switch off: disabled, 0 prompts | switch on: none, 1 prompt to 3730470072 | no-id row disabled | Kits disabled 8/8; control (wrong id) caught". No Roblox window.
- P4. **Price reading.**
  - Client: `Run:Invoke("Bundle", "C151Price")`.
  - Expect:
    - ok true;
    - shown true;
    - title "champion bundle";
    - description "250 gems, the champion hat and the champion cape. one per account.";
    - label digits = probePrice;
    - info.Name and info.Description equal to the row's;
    - control: hidden while held, shown after.
  - Send it, then kitJudge C151Price: pass true. Note Icon2/Icon3 and IconImageAssetId as reported.
- P5. **Open the Shop for Aiden.** Real E at the Shop station; bring ChampionBundleRow into view.
- P6. **bundleArm.** Expect `{ ok = true, armed = true }`. From here, send nothing to Studio until Aiden says "Bought".
- P7. **Tell Aiden "ready". Aiden:**
  1. Clicks the Champion Bundle row's price button (under the Starter Pack, if the Starter row shows).
  2. In the Roblox window, checks that it names Champion Bundle and says this is a test purchase (no Robux charged). If it does not, he clicks Cancel and tells Claude.
  3. Clicks Buy, then OK if a confirmation appears.
  4. Tells Claude "Bought" and the price the window showed.
  
  What he should see within about 5 s:
  - a "CHAMPION BUNDLE" banner reading "+250 Gems, Champion Hat, Champion Cape";
  - his Gems counter up by exactly 250;
  - the Champion Bundle row gone from the Shop;
  - no second banner.
- P8. **bundleRead** (at least 5 s after "Bought"). Expect ok true, plus:
  - purchase: receipts 1, harnessId false, gems +250, owns hat, cape and flag, pass true, bought 1, errors 0, otherChanges 0, rowEnabledAtGrant false;
  - once: refusal "owned", prompts 0, replay PurchaseGranted, replayChanged false, replayBought 0, control changed.
  - Compare the price Aiden read with P4's label: they must be equal.
- P9. **Owned reading.** Client: `Run:Invoke("Bundle", "C151Owned")`. Expect ok true, the row hidden, and the room's Head and Cape Champion cards shown with no Lock. Send it, then kitJudge C151Owned: pass true.
- P10. **No duplicate.** Console: no ReceiptService error and no second ProcessReceipt line. Exactly one "Bought" for Bundle_Champion since P6 (it is in P8's evidence).
- P11. **Leave the Shop:** press Q.
- P12. **check { id = "C151" }.** Expect pass true and "BundleMarks 5 of 5; controls=5/5 failed as expected; Prompt=pass | Price=pass | Eligible=pass | Purchase=pass | Once=pass". Read the Proof.
- P13. **bundleEnd.** ok, restore ok. DevBundleSale nil; Pass_Bundle_Champion false; Gems back at the snapshot. Stop play; Edit. Clear DevPlayLock.

Abort if:
- **Preconditions:** A5's (a foreign DevPlayLock, a game in front without "Run it anyway", RenderStepped 0).
- **Missing structure:** `Remotes.ClassKit_Buy`, `KitGrid`, any `KitCard_<Id>`, any `ClassKitButton` or `ChampionBundleRow`.
- **Step 3 mode:**
  - mode is not "off" in a K3a run. A row is on sale in the session, or a switch leaked. Stop and report it to the Game Master as CRITICAL: the session is not publish-safe.
  - mode is not "on" in a K3b run.
  - mode is "mixed" in any run.
- **Harness start:** kitBegin or bundleBegin returns ok false. Run kitEnd or bundleEnd, stop play, and report "Studio store not cleaned".
- **Prompts:** in Part 1, any Roblox purchase window appears. In Part 2, a window appears before P7, or one without the test-purchase line.
- **Price:** P4's label does not match the probe's own price. Do not ask Aiden to buy.
- **Errors:** the console shows a `[ClassKit]`, StoreService, ReceiptService, MetaUI, KitProbe or KitHarness error, or a second ProcessReceipt.
- **Evidence:** clientEvidence or kitJudge refuses a verbatim answer whose id matches.
- **Camera:** stuck Scriptable in a fresh chunk after a real close.
- **Match:** Mode still set 20 s after step 15.
- **Schema:** S2 in the gate.

Not an abort:
- a lagging read (re-read for up to 5 s);
- a ToastWatch miss (R2-K2-TOAST);
- blank Icon2/Icon3 or the default product icon in K3a (R2-C52 and the icon ask).

## Risk Areas

- **[HIGH if wrong] The Studio switch widens a live sale.** Mitigations:
  - the only server reader is `StoreService.OnSale`, which begins with `Config.IsStudio`;
  - Bundle Kind and a real id only;
  - Kits stay behind PackRefusal's Kind guard;
  - the reviewer greps every read;
  - the attribute lives on a play-session Player only.
- **[HIGH] Rows on before Slice 10 or before the Theme flips.** On live that sells items with no model and no room. Mitigations:
  - the K3b preconditions;
  - the flip shares a change with KIT_ART_ENABLED and WARDROBE_ENABLED;
  - C150 Rows' one-sale-state check;
  - the preflight all-or-none assertion.
- **[MEDIUM] An early Alt+P right after the K3b flip,** before C150 re-proves it on the real rows. Mitigations:
  - the flip is the last change;
  - K3a already proved the same client state (C150ShelfSale) and server paths (Live, C151) through the switches;
  - the flip is 9 values;
  - no pass line before the preflight.
- **[MEDIUM] R2-K3-GEMPATH (found here).** GemPath's live "disabled" case would buy the Medic Kit once GemEnabled is true. Fixed in K3a by the stand-in row.
- **[MEDIUM] Regressions with rows on** (C53 shop half, C94, C97, C100, C130, C133) are untested on a visible KitGrid and Champion row. Mitigation: the K3a rehearsal with both switches.
- **[LOW] A late price counted as unprompted.**
  - If GetProductInfo answers more than 3 s after the player opened the Shop, the probe could count the Champion row appearing.
  - The first fetch happens inside a probe reading, so later real opens draw from the cache.
  - If it is ever seen, fix the probe (the row is inside a panel the player opened). It is not a game defect.
- **[LOW] A2 is display-only on the server.** An exploiter firing `Store_PromptProduct("Bundle_Champion")` below Level 10 gets a real price prompt and only what they pay for. Accepted; no new refusal code.
- **[LOW] C151's restore drops the real Studio receipt from the Studio ledger.** Studio only; Roblox does not redeliver a granted test receipt.
- **[LOW] Aiden's Roblox Plus price.** GetProductInfo shows him about 80% of list. Every check compares to the probe's own fetch, never to 199.
- **[LOW] The Level pin** makes the Forager's Level 10 unlock available and may light the Classes badge. Nothing unlocks by itself, and the snapshot restores it. No walkthrough step reads the Forager.
- **[LOW] The default product icon** in the purchase window until the icon ask is answered.
- **[LOW] R2-K2-ASPECT** is resolved by reading the code (the constraint is under the UIGridLayout). The playtester confirms it.
- **Play-session conditions** (A5's): no game in front, the display awake, Team Create drops (re-list the studio_id and re-check hashes).

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Ask 45 made concrete (keep id 45): one session of about 35 minutes at the PC with Studio in front, the display awake and no game open (or say 'Run it anyway'). First Claude runs the Class Kit check C150 (nothing to click, about 25 minutes). Then Claude opens the Shop at the Champion Bundle row and says 'ready'. You click the row's price button, check that the Roblox window says Champion Bundle and test purchase (no Robux charged), click Buy, and tell Claude 'Bought' and the price it showed. You should see a CHAMPION BUNDLE banner with +250 Gems, Champion Hat, Champion Cape, your Gems up by exactly 250, and the row gone. Claude then proves the receipt counted once and puts your Studio profile back.", "since": "2026-11-11" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place in Studio (File > Save to Roblox) once K3a is reviewed and proven: the Studio-only Champion Bundle test switch in StoreService, ClassKits, MetaUI and Wardrobe, and the new C150/C151 test code. The eight Kits and the bundle stay off for players; saving publishes nothing.", "since": "2026-11-12" }
- { "gate": "studio_ui", "ask": "After Slice 10's Champion Hat and Cape art exists: OK for Claude to upload it as the Champion Bundle developer product's icon in your Chrome (Creator Hub, with your OK on the save; no price, name or description change). Until then Roblox's purchase window shows its default icon; you may also say to ship with the default.", "since": "2026-11-12" }
- { "gate": "live_publish", "ask": "Release 2 publish (Alt+P), only after K3b: it puts the eight Class Kits (220 Gems each) and the Champion Bundle (R$199) on sale with the real outfits and icons. Claude will say when the board, the clean-up and the preflight are done.", "since": "2026-11-12" }

ARCHITECTURE COMPLETE
