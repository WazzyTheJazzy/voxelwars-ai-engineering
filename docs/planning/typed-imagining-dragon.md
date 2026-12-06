# VoxelWars: bots fix, Blender items and cosmetics, 16+ monetization

## Context

Aiden (2026-11-09) asked for four things:
1. **Bots.** "When playing games the bots don't spawn in."
2. **Blender art.** Swap the voxel loot and gear for Blender-modelled assets; he liked the class gear.
3. **Cosmetics and loot.** Add outfits, capes, hats, VFX, trails and more loot to unbox.
4. **Monetization.** Work out how to monetize and optimize purchases.

**Aiden's answers (they bind this plan):**

| Topic | Answer |
|---|---|
| Monetization | Everything allowed at 16+, but power boosts are **progress only** (Gold/XP, never combat stats) |
| Price ceiling | **Keep about $5 (R$399) as the most expensive single item** |
| Regions that ban paid random items | "We give % rates for everything. We are following guidelines" |
| Outfits | 3D sets like the class gear |
| Blender scope | Items, armor (now visible), cutscene chests, hats, capes. Placeable blocks stay textured cubes |
| Bots fix | Ships first, with a publish Aiden presses |

**Restricted regions, as I read "following guidelines":**
- Every chest and pool shows its % odds everywhere.
- Where PolicyService says paid random items are restricted (or doesn't answer), **chest opens are blocked**: both chests, because Gold can be boosted with Robux.
- A **Workshop** sells the same items directly at fixed prices there.
- Passes, boosts, the season pass and kits stay on sale everywhere.
- Aiden can correct this reading at approval.

**What exploration found:**
- **Bots, Studio.** Every queued match in Studio has no bots. `Config.Bots.FillInStudio = false` and `StudioQueueBots = 0`, and Studio's minimum is 1 player, so a statue join launches with you alone.
- **Bots, live (v53).** The countdown can launch a match before bots arrive. `QueueService.update` starts a 10 s countdown when real players reach the minimum, but bots join only after `FillAfterSeconds = 15`. Two real players in Bed Wars therefore get a 2-player match with no bots.
- **A wrong line of mine.** Buglist S67-8 says the statue match "started with bots". Its scoreboard showed only "Red (you)", so that line gets corrected.
- **Paid passes not live.** VIP and 2x Gold are on sale on Creator Hub, but live v53 has no pass code. The place is private, so exposure is small. The next publish carries the pass code.
- **Monetization gaps.** There is no analytics at all, and no upsell, bundle, season pass, daily shop or Premium benefit.

**Process (CLAUDE.md):**
- Ultracode is on, so each slice runs as a Workflow (build → adversarial review → fix → verify).
- The Game Master verifies through the Studio MCP.
- Everything new stays behind Theme.Polish (Studio-only) until Aiden's Gate C.
- No play session while any game is running.
- Uploads, Import 3D, saves, Creator Hub changes, pricing, spending, the questionnaire and publishing are Aiden's gates.

**Check numbers are reserved per part** so parallel slices never collide:
- A: C128
- B: C130-C135
- C: C140-C150

---

## Part A: Bots fix and the next publish (first; about one session)

**Code (luau-scripter):**
- **`QueueService.launch`** (`src-mirror/ServerScriptService/Server/Services/QueueService.luau:105-136`) calls a new `BotService.LaunchFill(mode, realCount, current)`. It tops bots up to `FillTo[mode]` at launch whatever the wait, clamped by `MaxPlayers`, `MaxBotsPerMatch` and free server bots. This fixes the live countdown race.
- **`BotService.FillCount`** (`BotService.luau:218-239`) keeps the waiting rule for a lone player. `LaunchFill` reuses its clamps and honours the harness `overrides`.
- **`Config.Bots`** (`ReplicatedStorage/Shared/Config.luau:944-946`):
  - `FillInStudio = true`, so Studio queues behave like live.
  - `FillAfterSeconds` 15 → 8, a tunable for game feel.
- **Harness:**
  - `BotHarness` C17 gains `LaunchFill` cases: 2 real in Bed Wars → 2 bots; Duels 2 real → 0; a full queue → 0.
  - New **C128**: a default-settings real queue join gives a Bed Wars match with `Source = "queue"` and `BotCount = 3`. Its control, the old launch rule, must fail first.
  - C16 must still pass.

**Then:**
1. Reviewer, mirror plus mirror-gate, playtester (Test 8), and computer-player (statue E in each mode gives a match with bots).
2. Correct buglist S67-8 and ask 32's wording ("start each mode from the statues").
3. Commit and push.

**Publish preflight** (Game Master; only Aiden presses Alt+P):
1. Audit what ships since v53: pass code, Starter Pack, bot-ownership fix (ask 40), queue fix. Everything new stays behind switches that are on only in Studio.
2. Run the C114 Polish-off boot test, after Aiden OKs the one-run Theme flip.
3. Questionnaire recheck (ask 15) before the publish, and the 16+ audience setting (ask 12) right after it. No new Robux SKU goes on sale before the audience is set.
4. Run the board, clean-up and preflight in that order; "gates passed" is never said before them. Verify the publish through published-versions.

---

## Part B: Kit program, Blender art (Slices 8-12)

The design detail goes into a new `T-Interactive/games/voxelwars/architecture-kit.md` (roblox-architect, per slice).

**New decision:** Blender kit art replaces the voxel items, chests, hats and capes. This reverses decision #9 ("items are 3D voxel") and decision #39 ("cutscene keeps voxel chests").

**Foundation (Slice 8a, code only, no gate):**
- **Extract `tools/kit/kitlib/`** (geom, uv, paint, rig, checks, stage, export) from `tools/models/make_gear.py`.
  - Proof: the refactored `make_gear.py` must reproduce every gear piece digest and the sha1 of both uploaded sheets. Otherwise it stays frozen and kitlib becomes a fork.
- **Recipe scripts:** `make_items.py`, `make_armor.py`, `make_chests.py` (parametric, so a seasonal chest is a row), `make_wear.py`, `make_fx_tex.py`. Outputs go to `art/kit/<family>/`.
- **`Shared.KitAssets.Model(key)`:** routes keys by prefix to the family folders, falling back to `Assets.Models`. The 9 lookup sites each become a one-line change:
  - `Icon3D.templateFor`
  - `InventoryService.voxelHeld`
  - `CosmeticService.filedMesh`
  - `ChestCutscene` ×3
  - `RigPreview.AddProp`
  - `BotService`
  - `BowRig`
  - `ArrowFlight`

  With Polish off it returns the voxel template, which is also the rollback.
- **Templates and boot copy:** templates are saved in `ServerStorage.KitArt.<Family>`. A Polish-only `KitArt.Init` copies them to `ReplicatedStorage.Assets.Items`, `Assets.Wearables`, `Assets.Chests` and `Assets.Fx.Cos`. Armor stays server-only.
- **Filing chunks:** `world/43_file_items`, `44_file_chests`, `45_file_armor`, `46_file_wear`, with stand-in chunks first, generated from the manifests, as `42_file_gear` was.

**Slices** (art runs in parallel; code is serialized under the DevPlayLock):

| Slice | Content | Aiden gates |
|---|---|---|
| 8b Items | 14 items plus the bow parts, built to the voxel grip, pivot and thickness, so held, first-person and icon code stay unchanged (also fixes F12). Item sheets at 128 px per stud or more. Icon atlas v6 | I0 board → I stills → upload, import, save |
| 8c Armor | Visible Chain (leggings and boots) → Iron (+ breastplate with a team-band window) → Diamond (+ pauldrons); no helmet, so hats show. An `ArmorTier` attribute is set beside the 7 numeric Armor writes. `ArmorWear.Sync` re-dresses every life and on every upgrade | T0 board → T stills |
| 9 Chests | Chest_Wood and Chest_Gem at the cutscene contract (Body/Lid/Lock, Hinge/Mouth/LockSeat; about 3k triangles against about 11k voxel). A seasonal-chest recipe | R stills (5 camera shots) |
| 10 Wearables | 5 hats and 7 capes remade; +10 hats, +6 capes, 4 outfit sets (torso, sleeves, legs). `Shared.Wear` sits over ClassGear (new `skipSlots`). Ownership: armor > class gear > outfit in class modes; outfits show fully in the hub | W0 board (outfit direction) → W stills |
| 11 VFX and trails | Textured trails (5 upgraded, +5, fixes V8). New slots: KillFx (sent from server to client, rate-limited, within 120 studs), Aura (hub only), WinFx. Particle caps: ≤120 live in the hub, ≤80 in a match, half on low-end devices | F0 storyboard → F Studio captures |
| 12 Loot | Wood pool 21 → about 41, Gem 25 → about 48, seasonal crate rows (`Season` window on server time, own pity), Index pages (Outfit, KillFx, Aura, WinFx, Season), per-item odds | P pool table |

**Rules and budgets:**
- **Rarity look:** Neon and glow are allowed on loot from Epic up, in steps (Epic ≤4% of the visible area, Legendary ≤8%, Mythic ≤12% plus one animated element). Class gear keeps its no-glow rules.
- **Triangle caps:**

  | Kind | Cap |
  |---|---|
  | Item | 1,200 |
  | Armor tier | 3,200 |
  | Hat | 1,500 |
  | Cape | 1,000 |
  | Outfit | 3,800 |
  | Rig in a class match | 10,500 |
  | Match worn and held | about 120k |

- **Texture memory is the binding budget.** Each scene stays at 150 MB or less of `GraphicsTexture`: the hub with the Locker open, an 8-player Bed Wars match, and the cutscene. Levers in order:
  1. One item sheet.
  2. 256 px cells for Common and Uncommon hats.
  3. Defer the second outfit sheet.
- **Phone:** RenderFidelity Automatic, and a client cull of outfit pieces beyond 90 studs.

**Proof per slice** (each mark's control must fail first):

| Check | What it proves |
|---|---|
| C130 Items | rows, resolver rollback, held per kind, grip parity, first person, icons, low-end, bow |
| C131 Armor | tiers, Knight floor, bots, dummies, band ≤15% in team tint, ownership, match budget |
| C132 Chests | contract, plus C50/C51 re-run |
| C133 Wear | hub equip, hat with outfit, ownership per context, Locker preview, cards bare, redress |
| C134 FX | caps, trail, KillFx range, aura LOD |
| C135 Loot | pools, per-item odds, pity on new crates, PolicyGate fails closed, Index totals; C40's hard-coded 44 is updated |

Plus playtester Test 7 per slice (triangles, parts, texture per scene, particles, join time) and Gate stills.

---

## Part C: Monetization at 16+ (Slices M0-M7; most run beside Part B)

**Rules:**
- **One grant path.** Every SKU is a MetaConfig `Products` row granted only by `ReceiptService` through `StatsService.CommitReceipt`, which is idempotent, uses only Add, Own and Max ops, and has no randomness in the receipt. Keys are granted, and `CrateService` rolls.
- **No combat power for Robux.**
- **Bonus labels are computed** from the live `GetProductInfo` price, floored to 5%, and hidden until it loads.
- **Timers are real server timers.**

**Products (all prices are proposals for Aiden's pricing gate; nothing above R$399):**

| Product | Proposal |
|---|---|
| Gem packs | Handful R$49 → 55; Pouch R$99 → 125 (+10%); Sack R$199 → 270 (+20%); Vault R$399 → 600 (+30%, Best value). Changes MetaConfig amounts only |
| Starter Pack (exists) | R$49 once: 100 Gems + cape + title, shown after match 2 or the first level-up |
| Champion Bundle (new, once) | R$199: 450 Gems + one ProductOnly Epic outfit set (after the first purchase or Level 10) |
| Gem Chest keys | ×1 R$79; ×5 R$349. Blocked and hidden where restricted; keys held there convert to 100 Gems each |
| Multi-open | Gem ×10 for 900 Gems (≥1 Epic guaranteed); Wood ×10 for 2,250 Gold (≥1 Rare); pity advances per roll |
| Booster (progress only) | +100% match Gold and XP: 10 matches R$49, 30 matches R$119. All paid multipliers capped at 3x. Bot Gold cap, first-win and level rewards never multiplied |
| Passes | VIP R$99, 2x Gold R$149 (keep) |
| Class Kits | R$149 or 220 Gems (Deluxe R$249): outfit set + class item skins + class VFX + title. Unlocks the class if not owned (same stats). Knight, Scout, Medic first |
| Season Pass | Premium R$199, Premium + 10 tiers R$399, tier skip 40 Gems. 30 tiers on the 30-day seasons. Free track 10 rewards. No keys on either track, so no paid-random gate. One reusable dev product grants `Own Seasons "S<n>"`. Launch on Season 13 (Dec 31) unless the set is ready by about Nov 24 |
| Daily shop | 3 Gold slots + 1 Gem slot by `Progression.Day`, beside the weekly featured item |
| Free daily | Daily Supply (50 Gold + 2 Gems, banked up to 3 days), a capped bank, not a streak |
| Premium | Badge, +10% Season XP, 5 Gems a day banked; a `PromptPremiumPurchase` card for non-Premium |
| Gifting | Deferred (needs a declaration change) |

**Purchase optimization:**
- **Shop order:** Starter or Champion, Season banner, daily shop and featured, Gem packs, passes and Booster, kits.
- **Upsell when short:** replaces "Not enough to buy that yet" (`Rewards.luau:67`). The `funds` error carries `short` and `currency`.
  - Short of Gems: the smallest covering pack, with the leftover shown. After the grant the item reopens; nothing is spent automatically.
  - Short of Gold: "About N matches", plus the Booster and 2x Gold cards.
- **After a match:** one line per session ("2x Gold would have paid +N here").
- **Offer pacing:** no offer before match 1 ends, never in a match, at most one unprompted offer per session.
- **"See items" sheet:** each item's exact %, computed from Config.
- **Price changes:** managed pricing for dev products, with sequential 2-week price periods logged in decisions. Traffic is too low for A/B tests.

**Analytics (needed before pricing can be judged):**
- Port `T-Interactive/games/giant-pumpkin/src-mirror/ServerScriptService/Services/Analytics.luau`.
- Economy events come from one subscriber on `MatchEvents "ProfileOps"` (StatsService:1036, :1079, :1102). Gold, Gems and Keys are each logged as Sources and Sinks.
- Funnels:
  - Onboarding: FirstMatch → FirstPurchase.
  - Shop: Opened → OfferViewed → PromptShown → Granted.
  - Upsell.
- Custom events: ChestOpen, DupRefund, BoostUsed, SeasonTier and others.
- Client-only steps go through one rate-limited, enum-checked `Analytics_Seen` remote that only logs.

**Slices:**

| # | Slice | Key files | Proof | Gates |
|---|---|---|---|---|
| M0 | Passes stay as they are until the Part A publish (or go Off Sale now if Aiden prefers) | Creator Hub | Sales count | Aiden |
| M1 | Analytics | new `Services/Analytics.luau`, Main, Receipt/Store/PassService, `Net`, MetaUI | C140, C141 | none |
| M2 | Policy rule, Workshop, "See items" odds | CrateService, `PassService.PerkOn`, PolicyGate, MetaUI CratesPanel | C142, C143 | questionnaire, 16+ |
| M3 | Price pass, upsells, Starter placement, multi-open | MetaConfig Products/Crates (`PricingPlaceholder=false`), StoreService, new `OfferService.luau`, CrateService, MetaUI, Rewards | C144, C145, C146; Studio test purchases | pricing, ask 18 |
| M4 | Schema v4, Keys, Boosts | StatsService (`SCHEMA_VERSION 4`, `Keys.*`, `Boosts.*`, `Own Seasons`, migration), `ReceiptService.GrantOps`, CrateService, RewardService | C147, C148; real-store run | schema flag, pricing |
| M5 | Daily shop, Daily Supply, Premium | StoreService, new `PremiumService.luau`, HubStatusService | C149 | pricing |
| M6 | Class Kits | MetaConfig kit rows, ReceiptService, CosmeticService, ClassService, `ClassGear.Pieces.<KitId>` | C150 | pricing, product creation |
| M7 | Season Pass | new `SeasonPassService.luau`, `MetaConfig.Season`, `Season_Claim` remote, MetaUI SeasonPanel | C150b | pricing, spending (1 real purchase) |

Gifting is a later slice. New rows ship `Enabled=false` with no ProductId until Aiden creates each product in his Chrome.

**What the content plan provides to monetization** (Part B rows):
- Per cosmetic row:
  - a slot-prefixed `Id`;
  - `Slot` (new: Outfit, KillFx, Aura, WinFx, WeaponSkin);
  - `Rarity`;
  - `Crates`, `SetId`, `Source`, `ShopEligible`, `ProductOnly`.
- Pool sizes per season.
- Kit rows: `ClassId`, set, item skins, VFX, title.
- The season set: one Legendary premium set, one Rare or Epic free set, 6-10 seasonal chest items, a title and a Mythic.

---

## Order and parallelism

1. **Part A**, now: bots, then publish prep. Then Aiden publishes, the questionnaire is rechecked and the 16+ audience is set.
2. **8a foundation** together with **M1 analytics**, both code-only with no Aiden gate. They are serialized in Studio, since MetaConfig edits queue.
3. **Art beside code:**
   - Art runs in parallel: 8b items and 8c armor boards first, then the 9 chests and 10 wear boards.
   - Code runs in order: M2 → M3 → M4.
4. **10 wearables and 11 VFX**, then **12 loot**, beside M5 → M6 (needs Slice 10 outfit sets) → M7 (needs the season set).
5. **Each slice** ends with a commit, push and Studio save (Aiden's OK). Publishing a slice is Aiden's call. Gate C turns the Polish switches on live.

## Aiden's gates this plan raises

1. Polish-off boot test flip (C114).
2. Publish (Part A).
3. Questionnaire (ask 15).
4. 16+ audience (ask 12).
5. Boards and stills for I0/I, T0/T, R, W0/W, F0/F and P.
6. Uploads, Import 3D, saves.
7. Prices: every SKU above; Gold prices, odds and refunds (ask 18).
8. Product creation on Creator Hub.
9. Schema v4.
10. Studio test purchases and one real purchase per new pass or season product.
11. Season launch date.

## Verification

- **Part A:**
  - C17 (with `LaunchFill`), C128 and C16 pass.
  - In a Studio play session (no game running, display on), statue E in each of the 6 modes gives a match whose scoreboard lists bot teams. Read `match.Source`, `BotCount` and `StartRealCount` on the Server.
  - Playtester Test 8: the server boots clean.
  - C114 Polish-off boot after Aiden's flip.
  - After publish: published-versions shows the new version.
- **Part B, per slice:**
  - kitlib byte-identical proof (8a).
  - Blender hard-stop checks and stills.
  - C130-C135 with their controls failing first.
  - Playtester Test 7 budgets in three scenes, with `GraphicsTexture` ≤150 MB.
  - In-play stills.
  - computer-player marks (Item, Armor, Chest, Wear, Fx, Loot).
  - mirror-gate PASS, reviewer PASS.
- **Part C, per slice:**
  - C140-C150 (receipt replay grants once; restricted policy refuses chests and converts keys; labels match live prices; 10-open is atomic; boosts decrement only on paid matches; season claims pay once).
  - mirror-gate E1/R2/C1.
  - Studio test purchases per dev product.
  - Analytics events seen in the Studio ring buffer.
