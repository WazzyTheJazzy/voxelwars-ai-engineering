# Giant Pumpkin — Architecture Document
Cycle: 1 (one-shot game "Giant Pumpkin") | Studio: not provided | Report path: T-Interactive/games/giant-pumpkin/reports/01-roblox-architect.md
Architecture: none | Task: new game (TYPE A): the complete v1 blueprint for the one-shot game in design-brief.md (concept, numbers, passes + developer products and the public release decided by Aiden 2026-10-10; not re-opened)
Task type: A | Genre: "Giant Pumpkin": a cosy autumn-fair idle-growth game (one never-stopping giant per patch slot; harvest any time to weigh and sell, or keep it for the record)
HOOK: Your giant pumpkin keeps growing while you're away, so come back and thud it onto the fair scale for a new record.
ORIGINALITY CHECK: PASS
Originality source: online (web search: gosugamers.net, allthings.how x2, en.wikipedia.org, robloxden.com; rblxdb.com returned HTTP 429, so chart numbers come from press and market-2026-09.md)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 400 (hard limit 1200; actual before this cycle 2: fresh Baseplate + SpawnLocation)

## Core Concept
A cosy autumn fair where each of your 5 patch slots grows one giant pumpkin that never stops growing (it only slows down: W = K·sqrt(minutes)). Every harvest is a public weigh-in on the fair scale, and each pumpkin poses one choice: sell now, or keep growing it for the record. Grow a Garden's lens is many crops and many harvests. Ours is one giant per slot, the weigh-off, and records.

## Originality Check
| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Grow a Garden (2025-03-26; 35.3B+ visits; record 22.3M CCU) | buy seeds, plant, multi-harvest many crops, weather mutations, pets from loot boxes, Robux crop stealing | one giant per slot that never stops growing; one harvest, one weigh, a sell-or-keep choice; no pets, weather, stealing or paid randomness | title leads with weigh-off, fair, giant or record; never "Grow a", "Garden", "Seeds" or "Steal" | a fairground hub with a weigh-scale stage and a Records Board, ringed by 6 fenced patches of 5 big slots; not rows of open rectangular plots |
| Grow a Garden 2 (2026-06-12; reported 1B+ visits, ~550K CCU) | GAG plus night raids, traps, combat, prop crates | no theft, combat or crates; growth only, server records and shouts | cosy autumn-fair look, a scale in the icon, never a garden plot | the weigh-scale stage is the hub centrepiece; patches are owner-gated |
| GAG2 Fall Harvest "Atlantic Giant Pumpkin" (event crop, ended 2026-09-30) | a Legendary that grows forever, multi-harvest, immune to mutations, 2% restock, bought with Leaves or 379 R$ | our Atlantic is 1 of 7 crops, single harvest, mutates on real age, coin seeds only, 3% plus a 3 h pity | crop names stay out of title, icon and description line 1 | a whole game of giants, not an event map |
| Pumpkin Carving Simulator (code trackers active Aug 2026) | carve pumpkins for candy and seeds | growth, weight and records, no carving loop | "pumpkin" plus weigh-off/fair, not carving or candy | fair hub and patches, no carving stations |

Verdict: PASS. The loop's unit (one giant per slot, sell or keep, weigh-off) and the place structure (fair hub with a scale stage, gated patches) both differ from every listed hit. Overlaps fixed by the brief: a global 5-minute restock, the mutation names Golden, Moonlit and Frosted (GAG has Gold, Moonlit and Frozen) and the crop name "Atlantic Giant". These stay out of the title, icon, thumbnail and description line 1.

Titles (Aiden picks at release; none is "Grow a ___"):
1. **Giant Pumpkin Weigh-Off**. Icon: a huge orange voxel pumpkin on a brass fair scale with a blue rosette. Thumbnail: an avatar dwarfed by a 12-stud pumpkin on the stage, a "1,842 lbs" tag, bunting at golden hour.
2. **Pumpkin Fair Champion**. Icon: a blue prize rosette pinned to a voxel pumpkin's stem. Thumbnail: an aerial view of the fairground at sunset, six patches, one giant towering over the Records Board.
3. **Heaviest Pumpkin at the Fair**. Icon: a pumpkin with a "2,000 lbs" weight tag. Thumbnail: a lavender Moonlit giant glowing beside the scale while a crowd of avatars cheers.

Description line 1: "Grow one giant pumpkin per slot. It keeps growing while you're away, then weigh it at the autumn fair for a new record." Keywords: weigh-off, giant pumpkin, autumn fair, record, cosy, idle, harvest.

## Content Label
Minimal. What we will not put in: no blood, weapons or damage of any kind (no Health changes anywhere); no fear, dark or horror (the Jack-o'-Lantern is a friendly smile with no teeth, and the light is warm daylight); no gambling look (no reels, wheels, slot sounds, odds display or reveal delay; a mutation shows at once); no romance; no crude humour; no free-form text or drawing (no TextBox; owner signs and shouts use the Roblox DisplayName set by the server; TextChatService only); no media feed with rewards.
PolicyService descriptors Aiden declares: none. No Robux path touches randomness: mutations are free, decided by real age, and never sold. No paid trading.

## Kit Composition
Base: none (no kit). Studio code reused read-only from Hold Fast's mirror (not a kit): `RateLimiter` verbatim, `DayMath` verbatim, `UIAnimations` (TEMPLATE_NAME becomes "RowTemplate"), a `PlayerData` port (see Scripts Detail) and the Main bootstrap pattern.
Hazards to avoid (kit-hazards.md): a second ProcessReceipt (exactly one assignment, in MonetizationService.init); a custom trade or chat channel (none); unauthorized audio (`Balance.Audio.HarvestChimeId` stays 0 = silent until it holds a Roblox-authored Creator Store id); the store-key trap (`Data.StoreName` never changes after launch, the PROFILE_KEY lesson); the client-grant trap (nothing runs on PromptPurchaseFinished except UI).

## Retention Design
- First 60 s (bounce): the server places you at your own patch gate facing slot 1, which glows (client Highlight), with a "Plant 🌱" arrow and a free Patch seed. Plant at 0:08: a 1-stud sprout swells. Water at 0:15: a puff and the weight jumps. Ripe at about 0:38. Harvest: it flies to the stage scale, "49 lbs!", +49 🟡.
- Visible progress every 30 s: weight tags tick every 5 s on every pumpkin; the coin counter; the "Next delivery m:ss" clock; the slot-2 sign glows once you can afford it (5-7 min); the 4th harvest is Golden (about 4 min); Index %.
- D1 return reason: growth runs offline (8 h cap per absence); rare 🌙 seeds have their sweet spot overnight (Peanut 4.3 h, Atlantic 8.2 h); the Gift calendar moves one tile per day played (Day 7 is an Atlantic seed); your Heaviest record and the Records Board.
- Weekly live-ops slot: Saturday 16:00 UTC (Home traffic peaks Saturday). One `Content.Crops` row with `availableFrom`/`availableUntil` (a limited giant; after Oct 31 a giant watermelon is a new row plus a new modelKey) or a `Content.Mutations` share change. A config row, never a new system.

## Core Loop
Buy seed (Shop_BuySeed: in this window's stock, under the per-player limit, coins >= price) → plant (Garden_Plant: own unlocked empty slot, seed in bag, within reach) → it grows, online on the 5 s tick and offline at join (server time only) → water (Garden_Water: cooldown 60 s per slot) / Instant Grow (Garden_Boost: token, at most 3 per planting) → harvest once ripe (Garden_Harvest: age >= 30 s and W·V >= seed price) → weigh: coins = floor(W × V × mult), with the mutation rolled from real age → spend on seeds and slots; fill the Index (row reward) and records. Feelings: anticipation (watching the tag), the thud and number (weigh), pride (shout, board), the choice (sell or keep).

## Service Architecture
14 scripts (the limit).
```
ServerScriptService
  Main (Script)
  Services (Folder)
    PlayerData (ModuleScript)       PlayerSchema (ModuleScript)    RateLimiter (ModuleScript)
    GardenService (ModuleScript)    ShopService (ModuleScript)     ShopSecrets (ModuleScript, server only)
    MonetizationService (ModuleScript)
ReplicatedStorage
  Shared (Folder): Config (Folder): Balance, Content, Products (ModuleScripts); DayMath (ModuleScript)
  Remotes (Folder, made at edit time): Garden_Plant, Garden_Water, Garden_Harvest, Garden_Boost,
    Shop_BuySeed, Shop_BuySlot, Gift_Claim, Ui_Notify (8 RemoteEvents)
  Assets (Folder): PumpkinPreview (Model, 5 parts; client-side Index art)
ServerStorage
  Templates (Folder): Pumpkin (Model, 6 parts + WeightTag BillboardGui)
  DevHooks (BindableFunction, created by Main only when RunService:IsStudio())
StarterGui
  GardenGui (ScreenGui, ResetOnSpawn false): GardenController (LocalScript), UIAnimations (LocalScript)
Workspace
  Map (Folder): Ground, Hub, FairPaths, Patches (Patch1..Patch6), Perimeter
  Runtime (Folder, made by Main): Pumpkins, ScaleShow, Showcase
```
### Scripts Detail
**Main (Script) — ServerScriptService.Main**
- Purpose: boot and player lifecycle. It asserts config, `Balance.Data.StoreName == "GiantPumpkinPlayer_v1"`, the 8 remotes (RemoteEvent) and `ServerStorage.Templates.Pumpkin`, and creates the Workspace.Runtime folders.
- Init order: PlayerData.init → GardenService.init → ShopService.init → MonetizationService.init.
- Join (PlayerAdded; then iterate existing players):
  - Create `leaderstats` (IntValue Coins, Heaviest), then GardenService.assignPatch, and connect CharacterAdded → GardenService.placeAtGate.
  - task.spawn(joinData): PlayerData.load (failSession on throw) → Heartbeat → markReady → MonetizationService.onJoin (passes, yields) → GardenService.onJoin (offline credit, models, publish) → ShopService.onJoin (free seed, gift and shop attributes). Each step goes through safeCall.
- Leave: RateLimiter.clear first → ShopService.clear → MonetizationService.clear → GardenService.clear (settle, free the patch) → PlayerData.release last (task.spawn).
- DevHooks ops (Studio only, every result a short string):
  - Rejoin(name, seedJson?): awaited leave → Seed → join.
  - Seed(userId, json), SaveNow(name), PeekStore(userId), FailNext(n): forwarded to PlayerData.dev.
  - Receipt(name, key, purchaseId) and PassGrant(name, key): MonetizationService.dev.
  - Stock(window?): ShopService.dev.
  - Showcase(lbs): GardenService.dev; 0 clears.
- Depends on: every service, Balance, Content.

**PlayerData (ModuleScript) — ServerScriptService.Services.PlayerData** (port of Hold Fast's)
- Keep: session lock, withRetry, autosave, BindToClose, Memory store and `DevDataMode = "Store"` + `DevStoreTag` (→ `GiantPumpkinPlayer_v1_Studio_<tag>`; Studio never opens the live store), migrations, reconcile (floors numbers and refuses any draft it would change), `today()` with Studio-only `DevDayOffset`, dev ops (Seed, SeedRaw, SeedLock, FailNext, SaveNow, PeekStore, Session, UpdateProbe).
- Strip, per the brief: handoff, loadout, wallet attributes, economyChanged/save-soon, milestone save.
- Replace the field lists:
  - `SET_FIELDS = { rowsPaid = true }`, `WHOLE_MAP_FIELDS = { seeds = true, shopBought = true, index = true }`. `records` is NOT a whole map (it holds strings).
  - Seed fields: coins, slotsBought, growTokens, tutorialStep, lastSeen, shopWindow and goldenDone are top-level; slots, records and daily merge field by field; whole maps are replaced wholesale.
  - devSession JSON: state, writable, dirty, outcome, coins, tutorialStep, slotsBought, growTokens, goldenDone, records.harvests.
- New public `saveNow(player): boolean`: waits up to `Data.SaveNowWaitSeconds` for an in-flight autosave, then runSave("SaveNow"); true only on "saved".
- Public: init, load, failSession, markReady, update, get, today, canWrite, saveNow, release, dev. Publishes only `DataState`.
- Depends on: PlayerSchema, Balance, Content.MessageIndex, DayMath, `Remotes.Ui_Notify` (must exist at load).

**PlayerSchema (ModuleScript) — ServerScriptService.Services.PlayerSchema** (the foreman.json dataSchemaFile)
- `SCHEMA_VERSION = 1`, `DEFAULTS` (Player Data), `MIGRATIONS = {}`, `export type Profile, Slot`. Requires nothing.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter**: verbatim. `allow(player, key)`, `clear(player)`; keys are the remote names.

**GardenService (ModuleScript) — ServerScriptService.Services.GardenService**
- Purpose: patches, growth, plant/water/boost/harvest, mutation, sale, records, index, shouts, stepped ScaleTo, tutorial, attributes.
- Functions:
  - assignPatch(p), placeAtGate(p, char), onJoin(p), clear(p), publish(p) (every player attribute and leaderstat).
  - settle(p): growthSec += (now − accruedAt) × rate; accruedAt = now; lastSeen = now.
  - weightOf(slot, crop) = floor(K·sqrt(growthSec/60)); isRipe(slot, crop, now); diameterOf(lbs).
  - rollMutation(profile, age); harvest(p, i); queueShout(...); refreshBoard().
  - Remote handlers for the 4 Garden remotes; a single 5 s tick loop; dev("Showcase", lbs).
- Depends on: PlayerData, RateLimiter, MonetizationService.ownsPass (lazy require inside functions to avoid a cycle), Balance, Content.

**ShopService (ModuleScript) — ServerScriptService.Services.ShopService**
- Purpose: global restock, seeds, slots, daily gift, never-stuck.
- Functions: stockFor(window) (pure: ShopSecrets + Content, array order, never `pairs`); currentStock(); handlers for Shop_BuySeed, Shop_BuySlot and Gift_Claim; checkNeverStuck(p); onJoin(p); clear(p); dev("Stock", w).
- Depends on: PlayerData, RateLimiter, GardenService.publish, ShopSecrets, Balance, Content.

**ShopSecrets (ModuleScript) — ServerScriptService.Services.ShopSecrets**: `{ SALT = <integer the scripter picks, 1..2^30>, PITY_OFFSET = <integer 0..35> }`, frozen. Server only, never in ReplicatedStorage.

**MonetizationService (ModuleScript) — ServerScriptService.Services.MonetizationService**
- init:
  - The ONLY `MarketplaceService.ProcessReceipt = MonetizationService.processReceipt`.
  - Server `PromptGamePassPurchaseFinished`.
  - A spawned pcall loop over `GetProductInfo` sets `ReplicatedStorage` attributes `Price_<Key>` (rows with id 0 are skipped).
- processReceipt(receipt):
  - No player, no row, or not `PlayerData.canWrite` → `NotProcessedYet`. (Game Master, review 05 #2: it first waits up to `Monetization.ReceiptLoadWaitSeconds` (60) via `PlayerData.waitForWritable` for a profile still on its way to Ready, since Roblox re-sends pending receipts at join; a profile that resolves unwritable still gets `NotProcessedYet` at once.)
  - One `PlayerData.update`: if `receipts[tostring(PurchaseId)]` exists → no grant; else grant coins or growTokens, write the ledger entry, and trim the ledger to the newest `ReceiptLedgerSize`.
  - Update false → `NotProcessedYet`; `PlayerData.saveNow` false → `NotProcessedYet`; else publish + `PurchaseGranted`.
- onJoin(p): pcall `UserOwnsGamePassAsync` per pass row, with `PassRetryAttempts`; cache the result; set `Pass_<Key>`. In Studio, the ServerStorage `DevOwnedPasses` string ("Growth2x,BrassCan") is OR-ed in.
- Pass bought: Growth2x calls `GardenService.settle` before the cache flips; ExtraSlot publishes slot 5.
- Also: ownsPass(p, key), clear(p), dev("Receipt"|"PassGrant", ...).
- Depends on: PlayerData, Products, Balance, GardenService (lazy).

**Balance / Content / Products (ModuleScripts) — ReplicatedStorage.Shared.Config.*** (tables below), frozen. **DayMath** verbatim.

**GardenController (LocalScript) — StarterGui.GardenGui.GardenController**
- Purpose: every client behaviour.
- Prompts: enables only own-patch prompts from the slot attributes; ShopPrompt.
- Panels: HUD, SeedPicker, Shop, Store (PromptGamePassPurchase / PromptProductPurchase only), Gift, Index (ViewportFrames of PumpkinPreview).
- Messages: toasts, shout banner, harvest card (confetti, chime).
- Guide cue: one cue at a time (a world BillboardGui `GuideCue` created in PlayerGui with Adornee set; arrow drawn with Frames, no arrow glyph).
- Sign glow when affordable, the restock clock.
- Fires remotes by exact path: `local Remotes = ReplicatedStorage:WaitForChild("Remotes") :: any`, then `Remotes.Garden_Plant:FireServer(slotIndex, seedIndex)` with no aliases (gate R1).

**UIAnimations (LocalScript) — StarterGui.GardenGui.UIAnimations**: the port. It wires hover and press on every GuiButton except those named `RowTemplate`. It reads Balance.Ui.Button*.

## Data Flow
Every handler order: `RateLimiter.allow(player, "<Remote>")` → types (`typeof == "number"`, integer, finite) → range → `player:GetAttribute("PatchIndex") > 0` → `PlayerData.canWrite` → state → reach (HumanoidRootPart within `Garden.ReachStuds` of own `Patch<p>.Slot<i>.PromptAnchor`) → one `PlayerData.update` → publish. It fails silently.
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Garden_Plant | RemoteEvent | C→S | slotIndex 1..5, seedIndex 1..#Content.Crops | order above; slot unlocked (1; 2-4 if slotsBought >= i−1; 5 if ownsPass ExtraSlot); `crop == ""`; crop active (availableFrom <= now < availableUntil, 0 = open); `seeds[id] >= 1` | slot = {crop, plantedAt = now, growthSec = 0, accruedAt = now, waterReadyAt kept, instantGrows = 0}; seeds −1; model spawned at D = 1; tutorialStep 0→1 or 4→5 (then 6 after `Tutorial.DoneDelaySeconds`, guarded by `== 5`) |
| Garden_Water | RemoteEvent | C→S | slotIndex 1..5 | order; unlocked; `crop ~= ""`; `now >= waterReadyAt` | growthSec += WaterSeconds (PassWaterSeconds with BrassCan); waterReadyAt = now + WaterCooldownSeconds; step 1→2 |
| Garden_Harvest | RemoteEvent | C→S | slotIndex 1..5 | order; `crop ~= ""`; isRipe: `now − plantedAt >= MinRipeAgeSeconds` AND `weightOf × valuePerLb >= seedPrice` | settle; W; mutation; coins += floor(W·V·mult); records, index max, row reward, goldenDone; slot cleared (waterReadyAt kept); step 1 or 2 → 3; recolour + flight; harvest card; shout; never-stuck |
| Garden_Boost | RemoteEvent | C→S | slotIndex 1..5 | order; `crop ~= ""`; `growTokens >= 1`; `instantGrows < MaxInstantGrowsPerPlanting` | growthSec += InstantGrowSeconds; growTokens −1; instantGrows +1 |
| Shop_BuySeed | RemoteEvent | C→S | stockIndex 1..#Content.Crops (a Content.Crops row index, stable across a restock) | Rate → type → range → PatchIndex > 0 → canWrite; `currentStock()[id] > 0`; if `shopWindow ~= w` then shopBought = {}, shopWindow = w (same update); `shopBought[id] < stock`; `coins >= seedPrice` | coins −price; seeds +1; shopBought +1; step 3→4 |
| Shop_BuySlot | RemoteEvent | C→S | none | Rate → PatchIndex > 0 → canWrite; `slotsBought < Slots.MaxBoughtSlots`; target i = slotsBought + 2; `coins >= SlotPrices[i]`; reach to Slot i's PromptAnchor | coins −price; slotsBought +1; sign hidden; toast SlotUnlocked; never-stuck |
| Gift_Claim | RemoteEvent | C→S | none | Rate → canWrite; `PlayerData.today() > daily.lastDay` | tile = daily.tile % 7 + 1; grant `Content.GiftTiles[tile]` and set daily = {lastDay = today, tile} in ONE update; GiftReady false; toast |
| Ui_Notify | RemoteEvent | S→C | (messageIndex, a?, b?, c?, d?, displayName?): numbers, plus a DisplayName in shouts only | client: messageIndex in Content.Messages, numbers typed, else ignored | toast, harvest card or shout banner |

Server → client pushes:
- Player attributes: `DataState`, `PatchIndex`, `Coins`, `Heaviest`, `PumpkinsSold`, `GrowTokens`, `TutorialStep`, `SlotsUnlocked` (count), `Seeds_<id>`, `ShopBought_<id>`, `ShopWindowSeen`, `GiftReady`, `GiftTile`, `Idx_<id>_<col>` (lbs, 0 = none), `Pass_Growth2x`, `Pass_ExtraSlot`, `Pass_BrassCan`.
- Slot model attributes: `Unlocked`, `Crop`, `WeightLbs`, `Ripe`, `RipePct` (0-100), `WaterReadyAt`, `InstantGrows`.
- Patch model: `OwnerUserId`.
- ReplicatedStorage: `ShopWindow`, `NextRestockAt`, `Stock_<id>`, `Price_<Key>`.
- Notify events: on each window change, FireAllClients Restock, plus RareRestock(cropIndex of the rarest stocked crop with rarity >= `Shop.RareToastMinRarity`).

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default / Garden_Plant / Garden_Water / Garden_Harvest / Garden_Boost / Shop_BuySeed / Shop_BuySlot / Gift_Claim | number | 0.25 / 0.4 / 0.4 / 0.4 / 0.4 / 0.15 / 1 / 1 | RateLimiter | spam guard; seed buys stay snappy |
| Data.StoreName | string | "GiantPumpkinPlayer_v1" | PlayerData, Main assert | never rename after launch |
| Data.StudioStoreSuffix | string | "_Studio_" | PlayerData | Studio store isolation |
| Data.RetryAttempts / RetryBaseSeconds / BudgetWaitSeconds | number | 3 / 1 / 1 | PlayerData | DataStore retry |
| Data.AutosaveSeconds / EconomyRetrySeconds / CloseBudgetSeconds | number | 60 / 15 / 25 | PlayerData | save cadence, close budget |
| Data.LockStaleSeconds / LockWaitSeconds / LockPollSeconds / SaveNowWaitSeconds | number | 1800 / 12 / 3 / 10 | PlayerData | session lock; receipt save |
| Dev.StudioDataMode / StudioStoreTag | string | "Memory" / "gp1" | PlayerData | Studio defaults |
| Garden.TickSeconds | number | 5 | GardenService | one growth tick per server |
| Garden.PatchCount / SlotCount | number | 6 / 5 | GardenService, ShopService | world shape |
| Garden.GrowthRate / PassGrowthRate | number | 1 / 2 | GardenService | 2x Growth pass |
| Garden.OfflineCapSeconds | number | 28800 | GardenService | 8 h credit per absence |
| Garden.WaterSeconds / PassWaterSeconds / WaterCooldownSeconds | number | 60 / 120 / 60 | GardenService | water, Brass Can |
| Garden.InstantGrowSeconds / MaxInstantGrowsPerPlanting | number | 3600 / 3 | GardenService | Instant Grow token |
| Garden.MinRipeAgeSeconds / ReachStuds / ArrivalHeightStuds | number | 30 / 16 / 3 | GardenService | ripe floor; reach; arrival height above floor |
| Mutation.MaxChance / AgeTauSeconds | number | 0.30 / 7200 | GardenService | chance = 0.30·(1 − e^(−age/7200)) |
| Mutation.GuaranteedGoldenHarvest / GuaranteedMutationId | number / string | 4 / "golden" | GardenService | 4th harvest Golden, once |
| Mutation.FestivalEndsAt | number | 1793491200 | GardenService, GardenController | 2026-11-01 00:00 UTC: Jack-o'-Lantern share → 0 |
| Visual.TemplateDiameterStuds / BodyHeightStuds | number | 7 / 5 | GardenService | scale = D / 7; tag offset |
| Visual.MinDiameterStuds / MaxDiameterStuds / ScaleStepFraction | number | 1 / 12 / 0.01 | GardenService | D = clamp(cbrt(W), 1, 12); ScaleTo only when the step >= 1% |
| Visual.TagGapStuds / TagMaxDistance | number | 2 / 150 | GardenService | weight tag placement |
| Visual.RosetteBlueLbs / RosetteGoldLbs / RosetteBlueHex / RosetteGoldHex | number / string | 2000 / 3000 / "#3d7bd9" / "#f2c230" | GardenService | past-the-cap flex |
| Visual.FlightSeconds / FlightArcStuds / ScaleShowSeconds | number | 1 / 14 / 6 | GardenService | harvest flight and scale show |
| Shop.WindowSeconds / SeedMultiplier / PityPeriodWindows / PityCropId | number / string | 300 / 1000003 / 36 / "atlantic" | ShopService | global restock; Atlantic at least once per 3 h |
| Shop.FallbackCropId / FallbackStock | string / number | "sugarpie" / 3 | ShopService | if only Patch rolled |
| Shop.FreeSeedCropId / FreeSeedBelowCoins / RareToastMinRarity / StockCheckSeconds | string / number | "patch" / 20 / 3 / 1 | ShopService | never stuck; toast; boundary check |
| Slots.SlotPrices / PassSlot / MaxBoughtSlots | {number} / number | {0, 300, 3000, 50000, 0} / 5 / 3 | ShopService, GardenService, GardenController | slot economy |
| Index.RowRewardMultiplier / Columns / FestivalColumn | number / {string} / string | 5 / {"plain","frosted","golden","moonlit"} / "jack" | GardenService, GardenController | 28 cells plus a bonus column |
| Records.BoardSize | number | 3 | GardenService | server top 3 |
| Shouts.MinGapSeconds / QueueSize / RecordMinLbs / HeavyLbs | number | 15 / 3 / 500 / 2000 | GardenService | shout rules |
| Tutorial.DoneDelaySeconds / DoneStep | number | 4 / 6 | GardenService | step 5 → 6 |
| Monetization.PassRetryAttempts / PassRetrySeconds / ReceiptLedgerSize | number | 3 / 2 / 100 | MonetizationService | pass check; ledger |
| Ui.ButtonHoverLift / ButtonPressScale / ButtonHoverSeconds / ButtonPressSeconds | number | 0.06 / 0.94 / 0.12 / 0.08 | UIAnimations | button feel |
| Ui.ToastSeconds / HarvestCardSeconds / ShoutSeconds / ComeBackCueSeconds / PromptDistanceStuds | number | 4 / 4 / 6 / 600 / 12 | GardenController | UI timing; 10-minute cue; prompt range |
| Audio.HarvestChimeId | number | 0 | GardenController | 0 = silent until a verified Roblox-authored id |

Content tables (rows, not systems):
- `Content.Crops` (array order is the seedIndex and stockIndex).
  - Row shape: `{id, displayName, family = "pumpkin", rarity (1 Common..5 Legendary), seedPrice, shopChance, stockMin, stockMax, shopSeed, growthK, valuePerLb, modelKey = "Pumpkin", palette = {body, ribs}, availableFrom = 0, availableUntil = 0, always, moon, shoutOnMutation}`.

  | # | id | displayName | r | seed | chance | stock | shopSeed | K | V | body / ribs | always | moon | shout |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|---|
  | 1 | patch | Patch Pumpkin | 1 | 20 | 1 | 6-6 | 101 | 40 | 1 | #f0841c / #db7100 | true | false | false |
  | 2 | sugarpie | Sugar Pie | 1 | 150 | 0.85 | 3-5 | 211 | 25 | 6 | #e0661a / #cb5300 | false | false | false |
  | 3 | lumina | Lumina | 2 | 750 | 0.55 | 2-3 | 307 | 45 | 10 | #efe6d2 / #dbd2bf | false | false | false |
  | 4 | jarrahdale | Jarrahdale | 3 | 3000 | 0.30 | 1-2 | 401 | 55 | 20 | #7f98a8 / #6d8695 | false | true | false |
  | 5 | cinderella | Cinderella | 3 | 10000 | 0.15 | 1-2 | 503 | 60 | 35 | #d8452b / #c32f14 | false | true | true |
  | 6 | peanut | Peanut Pumpkin | 4 | 30000 | 0.07 | 1-1 | 601 | 75 | 50 | #f2b58f / #dea27d | false | true | true |
  | 7 | atlantic | Atlantic Giant | 5 | 80000 | 0.03 | 1-1 | 709 | 120 | 60 | #f3b562 / #dfa24e | false | true | true |

- `Content.Mutations`.
  - Row shape: `{id, displayName, multiplier, shareFestival, shareAfter, body?, ribs?, ribsNeon, faceNeon, particles ("" | "Frost" | "Sparkle"), lightHex?, festival}`.
  - Rows:
    - frosted: ×2, shares 40 / 50, #bfe6f5 / #acd2e1, particles "Frost".
    - golden: ×3, shares 25 / 30, #f2c230 / #deaf00, particles "Sparkle".
    - moonlit: ×5, shares 15 / 20, #b9a3e3 / #a690cf, ribsNeon true, light #c9b6f2.
    - jack ("Jack-o'-Lantern"): ×4, shares 20 / 0, keeps the crop colours, faceNeon true (Face Neon #ffd35c), light #ffb347, festival true.
  - Particles use the engine's default ParticleEmitter texture: no asset id.
- `Content.GiftTiles` (7): {coins 150}, {seeds lumina 2}, {coins 2500}, {seeds jarrahdale 2}, {coins 10000}, {seeds peanut 1}, {seeds atlantic 1}.
- `Content.Rarities`: {"Common", "Uncommon", "Rare", "Epic", "Legendary"}.
- `Content.Messages` (array of {id, text}) plus `MessageIndex` (id → index), positive copy, with placeholders filled by the client:
  - NotSaved "Saving is paused this visit; your patch is still here 🌱"
  - Restock "Fresh seeds at the stall 🌱"
  - RareRestock "{crop} seeds at the stall 🌟"
  - Harvest (card: a crop, b lbs, c coins, d mutation index or 0)
  - FreeSeed "A free Patch seed for you 🌱"
  - GiftClaimed "Day {a} gift collected 🎁"
  - RowComplete "{crop} row complete! +{b} 🟡"
  - SlotUnlocked "Slot {a} is ready 🌱"
  - PurchaseThanks "Thank you! {product} added ✨"
  - PassActive "{product} is active ✨"
  - TutorialDone "Pumpkins keep growing while you're away 🌙"
  - ComeBack "Plant a 🌙 seed before you go"
  - ShoutRecord "{name} set a fair record: {b} lbs! 🏆"
  - ShoutMoonlit "{name} grew a Moonlit {crop} ✨"
  - ShoutMutation "{name} grew a {mutation} {crop} ✨"
  - ShoutHeavy "{name} weighed a {b} lb {crop}! 🎃"
  - PatchWaiting "The fair is full right now 🎪 Your patch opens soon"
  - All glyphs are Emoji 12 or older; the coin is 🟡, never 🪙.
- `Products` (real field names; a row with id 0 or missing is hidden everywhere; Foreman C1 stays HIGH until Aiden's ids replace the 0s):
  - `Passes = { {key = "Growth2x", gamePassId = 0, displayName = "2x Growth", blurb = "Pumpkins grow twice as fast, online and offline"}, {key = "ExtraSlot", gamePassId = 0, displayName = "+1 Patch Slot", blurb = "Opens slot 5 in your patch"}, {key = "BrassCan", gamePassId = 0, displayName = "Brass Watering Can", blurb = "Watering adds +120 s"} }`
  - `DevProducts = { {key = "CoinsS", productId = 0, coins = 3000}, {key = "CoinsM", productId = 0, coins = 15000}, {key = "CoinsL", productId = 0, coins = 60000}, {key = "InstantGrow", productId = 0, growTokens = 1, blurb = "+1 h on a pumpkin you pick ⚡"} }`
  - Plus `ById` and `PassByKey` lookups built at load, skipping 0.

## Player Data
Store: `GiantPumpkinPlayer_v1`, key `u_<UserId>`, UpdateAsync only. Studio: Memory, or `GiantPumpkinPlayer_v1_Studio_<tag>`.
Schema: v1, whole numbers only; times are `os.time()`; weights are whole lbs.
```
SCHEMA_VERSION = 1   MIGRATIONS = {}
SLOT = { crop = "", plantedAt = 0, growthSec = 0, accruedAt = 0, waterReadyAt = 0, instantGrows = 0 }  -- crop "" = empty
DEFAULTS = { coins = 0, slotsBought = 0, growTokens = 0, tutorialStep = 0, lastSeen = 0,
  slots = { s1 = SLOT, s2 = SLOT, s3 = SLOT, s4 = SLOT, s5 = SLOT },    -- five distinct copies
  seeds = {}, shopWindow = 0, shopBought = {}, index = {},            -- whole maps: cropId -> n; "crop:col" -> lbs
  records = { heaviestLbs = 0, heaviestCrop = "", heaviestMutation = "", harvests = 0, coinsEarned = 0 },
  daily = { lastDay = 0, tile = 0 }, goldenDone = false, rowsPaid = {}, receipts = {} }  -- rowsPaid: cropId -> true; receipts: purchaseId -> time, newest 100
```
- Integer rule: tick credit is (now − accruedAt) × rate (1 or 2), and water, boost and coin amounts are all whole. W and coins use math.floor before they are written, so a fractional value never reaches update (it would be refused).
- Migration: none (new store). Unsure: none.

## Monetization (design only)
| Product | Kind | Grant | Price | Descriptor |
|---|---|---|---|---|
| 2x Growth | game pass | server cache `ownsPass`; GardenService.settle runs before the rate change | R$ TBD (suggested 299) | none |
| +1 Patch Slot | game pass | unlocks slot 5 while owned | R$ TBD (249) | none |
| Brass Watering Can | game pass | water +120 s | R$ TBD (149) | none |
| Coins S / M / L | developer product | in ProcessReceipt: coins +3,000 / +15,000 / +60,000, plus the ledger, in one update, then saveNow | R$ TBD (49 / 149 / 399) | none |
| Instant Grow | developer product | in ProcessReceipt: growTokens +1 (never targets a pumpkin) | R$ TBD (39) | none |

All prices are R$ TBD: pricing gate. Never sold: restock skips, rerolls, seed packs, luck. The client only prompts.

## World Layout
- Ground: `Workspace.Map.Ground.Grass` (the Baseplate, moved and renamed) is 512x16x512 at (0,−8,0), top Y=0, #7da34a. Every walk surface is a 1-stud slab on it: top **Y=1**, centre y = 0.5.
- Walk-surface colours: walkways (plaza, paths, aisles) share #c9a46a, so the 3-stud overlaps cannot flicker. Slot soil is #6b4a2e with furrows #5a3d25.
- Streaming: off (`Workspace.StreamingEnabled = false`): a small map for 6 players, and clients read prompts and signs without WaitForChild races.
- Lighting:
  - ClockTime 16.5, Brightness 2.2, GeographicLatitude 35, Ambient #7a6a58, OutdoorAmbient #b49c80, ColorShift_Top #ffcf99, EnvironmentDiffuseScale 0.6, EnvironmentSpecularScale 0.2, GlobalShadows true, FogColor #f2d0a0, FogStart 300, FogEnd 900.
  - `Lighting.Atmosphere`: Density 0.28, Offset 0.1, Color #f4d6ad, Decay #d9935a, Glare 0.15, Haze 1.2.
  - `Lighting.WarmGrade` (ColorCorrection): Saturation 0.08, TintColor #fff1e0.
  - Lantern lamps: Neon #ffc46b + PointLight (Range 12, Brightness 1).
- Palette: wood #8a5a35, dark wood #6e4527, cream #f3e3c3, fair red #c8473a, brass #c9a13b, hay #e2c25a, corn #d9b84a / #6f8f3a.
- Voxel: world pieces use the 1-stud grid, props the 0.5-stud grid; SmoothPlastic; Neon only for lamps. Each decor named part is built with VoxelBuilder union mode as one union; script-touched parts are single-colour Parts with the exact names below.

### Templates (built first; not in Workspace, not in the static budget)
- `ServerStorage.Templates.Pumpkin`, built from `voxel/models/giant-pumpkin/Pumpkin.json` (0.5-stud; native 7x7x7).
  - Build with union mode inside `Workspace.TemplateBuild_Temp`, pivot CFrame at the base centre (model origin), then move the Model to ServerStorage and destroy the temp folder.
  - Parts: Body (67 boxes), Ribs (48), Face (11), Stem (2), Leaf (3) → 5 unions.
  - Plus **Rosette** (to author, 0.5-stud, one key): a 5x5x1-voxel disc with the corners cut (2.5x2.5x0.5 studs), template-local bounds x −1.25..1.25, y 5.5..8.0, z −1.0..−0.5 (on the stem's −Z face). Transparency 1, colour #3d7bd9. This makes 6 parts.
  - Every part: `UsePartColor = true` (so the server can recolour), Anchored, CanCollide false, CanTouch false, CanQuery false, CastShadow true.
  - `Body.WeightTag` (BillboardGui): Size offset 180x64, LightInfluence 0, MaxDistance 150, AlwaysOnTop false.
    - `WeightLabel` (TextLabel, TextScaled false, TextSize 28, GothamBold, cream text with a dark stroke).
    - `RipeBar` (Frame 1,0 x 0.18,0) containing `Fill` (Frame, Size X = RipePct/100; #e2c25a growing, #7fc94a ripe).
- `ReplicatedStorage.Assets.PumpkinPreview`: the same 5 unions (no Rosette, no WeightTag), UsePartColor true.

### Hub  (Workspace.Map.Hub)
- Position: Vector3(0, 0.5, 0) centre (plaza slab) | Dimensions: 56x1x56 (x,z −28..28)
- Floor #c9a46a with a 1-stud border union #a8854e | Walls: none | Accent: fair red #c8473a, cream #f3e3c3
- Lighting: 6 LanternPosts at (±26, 1, ±26) and (±26, 1, 0), each with a Neon lamp and a PointLight
- Part count: ~97 | Voxel assets (all to author):
  - SeedStall: 1-stud, 16x11x8.
  - WeighStage: 1-stud, 20x2x14, with steps.
  - ScaleBase / ScaleDial: 1-stud, 8x6x8.
  - RecordsBoard frame: 1-stud, 14x12x2.
  - LanternPost: 0.5-stud, 1x6x1.
  - HayBaleStack: 0.5-stud, 4x3x3.
  - CornStalks: 0.5-stud, 3x6x3.
  - Scarecrow: 0.5-stud, 3x6x2, friendly smile.
  - BuntingLine: 0.5-stud, 24x2x0.5.
  - Assets: none.
- Connections: WestPath via the open plaza edge at (−28, 1, 0), width 56 (3-stud overlap); EastPath at (28, 1, 0), width 56
- Key objects:
  - `SpawnLocation` (6x1x6) at (0, 1.5, 0); see below.
  - `SeedStall`: stall spans x −8..8, z −22..−14, counter faces +Z.
    - `SeedStall.Counter`: Part 14x3x2, centre (0, 2.5, −15), #8a5a35. It holds `ShopPrompt` (ProximityPrompt, ActionText "Shop", KeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false).
    - `SeedStall.StallSign`: Part 12x3x1, centre (0, 10.5, −14.5), SurfaceGui on Back (+Z), static "SEEDS 🌱".
  - `WeighStage`: stage x −10..10, z 11..25, top y = 3; steps on its −Z side (x −4..4, z 9..11).
    - `WeighStage.ScalePlatform`: Part 12x1x12, centre (0, 3.5, 19), top y = 4, brass #c9a13b; harvest landing.
    - `WeighStage.ScaleDisplay`: Part 10x5x1, centre (0, 9.5, 25.5). `DisplayGui` SurfaceGui on Front (−Z) with `NameLabel` and `WeightLabel`; the server writes them.
  - `RecordsBoard.BoardFace`: Part 1x8x12, centre (22.5, 6, 0). `BoardGui` SurfaceGui on Left (−X) with `Title` "Fair Records" and `Row1`..`Row3`; the server writes the rows, empty ones read "Your giant could be here 🎃".
  - Decor (each tagged SeasonalDecor): HayBaleStack at (±22, 1, ±22), Scarecrow at (−20, 1, 0) facing +X, CornStalks at (±11, 1, −20), BuntingLine at x = ±10 from the stall roof to the stage (y = 12).
- Character: a bustling little fair square, the stage as its heart | Life: lanterns glow (ambient); harvested pumpkins land on the scale and the display and board update (reactive)

### FairPaths  (Workspace.Map.FairPaths)
- WestPath: Vector3(−30.5, 0.5, 0), 11x1x122 (x −36..−25, z −61..61). EastPath: mirror at x +30.5. Colour #c9a46a.
- Part count: ~2 | Voxel assets: none | Connections: Hub (3-stud overlap), each patch Aisle (3-stud overlap at its gate)
- Character: the fair's ring road | Life: bunting overhead (ambient); players pass between hub and patches (reactive: none needed, a walkway)

### Patches  (Workspace.Map.Patches.Patch1 .. Patch6)
Centres (cx, cz): Patch1 (−62, −40), Patch2 (−62, 0), Patch3 (−62, 40), Patch4 (62, −40), Patch5 (62, 0), Patch6 (62, 40). East patches mirror every x below (x → −x).
Values for a west patch:
- Position: Vector3(cx, 0.5, cz) | Dimensions: 50x10x38 (x −86..−36, z cz−19..cz+19)
- Floor: Aisle #c9a46a; Soil #6b4a2e with furrows #5a3d25 | Fence: #8a5a35 posts, #6e4527 rails, 3 high | Accent: cream sign boards
- Lighting: 2 LanternPosts at (−38, 1, cz±6)
- Part count: ~40 each (240) | Voxel assets (to author): FenceRun (1-stud, one union per patch), GateArch (1-stud, 10x10x1), SoilBed (1-stud, 14x1x14, two colours, union), plus Hub's HayBaleStack, CornStalks and LanternPost | Assets: none
- Connections: its FairPath via the Gate in the hub-side fence at (−36, 1, cz), width 8 (z cz−4..cz+4). The `Aisle` Part is 52x1x8, centre (−59, 0.5, cz) (x −85..−33; 3-stud overlap with the path).
- Key objects:
  - `Gate.GateArch` (union, top y = 10).
  - `Gate.OwnerSign`: Part 8x2x1, centre (−36, 8, cz), SurfaceGui `SignGui.OwnerLabel` on Right (+X). The server writes "<DisplayName>'s Patch" or "Welcome 🌱".
  - `Gate.ArrivalPoint`: Part 2x1x2 at (−40, 4, cz), Transparency 1, CanCollide/CanQuery/CanTouch false. CFrame = lookAt toward Slot1's soil centre at y = 4.
  - `Slot1..Slot5` (Model, tag PatchSlot, attributes PatchIndex, SlotIndex). Soil centres at y 0.5:
    - Slot1 (−44, cz−11), Slot2 (−44, cz+11), Slot3 (−60, cz−11), Slot4 (−60, cz+11), Slot5 (−76, cz−11).
    - Each soil is 14x1x14 and touches the aisle edge (z cz±4).
  - Each Slot holds:
    - `Soil` (union).
    - `PromptAnchor`: Part 2x2x1, Transparency 1, no collide/query/touch, at (slotX, 2.5, cz∓5) (1 stud inside the aisle-side soil edge). It holds `ActionPrompt` (E), `WaterPrompt` (R, ActionText "Water"), `BoostPrompt` (F, ActionText "Instant Grow"). All have Enabled false, HoldDuration 0, MaxActivationDistance 12, RequiresLineOfSight false, Exclusivity OnePerButton.
    - Slots 2-5 also hold `PriceSign`: Part 8x3x1 at (slotX, 3.5, cz∓7), facing the aisle. `SignGui` holds `PriceLabel` and `Glow` (Frame with UIStroke, Visible false).
  - `Decor` (tag SeasonalDecor): one HayBaleStack at (−83, 1, cz), CornStalks at (−84, 1, cz±16), the 2 LanternPosts.
- Character: your own fenced giant-pumpkin plot | Life: pumpkins swell and tags tick (ambient); prompts, the slot-1 glow and the affordable-sign glow answer the owner (reactive)

### Perimeter  (Workspace.Map.Perimeter)
- Position: ring at |x| 96..104 and |z| 66..74 around (0,0,0) | Dimensions: 208x14x148 ring
- Part count: ~60. Voxel assets (to author): AutumnTree (1-stud, 7x12x7, trunk union + canopy union; canopies #d9822b / #c8473a / #e2b53a) ×24 → 48; PumpkinPile (0.5-stud, 4x2x4) ×6 → 6; spare 6. All tagged SeasonalDecor.
- Connections: none (backdrop) | Character: a warm autumn woodland frame | Life: canopy colours (ambient); none reactive (backdrop; stated, not a dead zone, since nothing is reachable there)

### SpawnLocation
`Workspace.Map.Hub.SpawnLocation` at Vector3(0, 1.5, 0), 6x1x6, #e8c27a, Neutral true, Duration 0. Orientation (0, 180, 0), so LookVector is +Z, facing WeighStage (verify `dot(LookVector, (ScalePlatform.Position − spawn.Position).Unit) > 0`). The server immediately pivots each patch owner's character to their `Gate.ArrivalPoint` (+ ArrivalHeightStuds), facing glowing Slot1. A 7th player stays at the spawn with WaitingFrame.

### Tags  (one row per tag)
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Patch | Model | Patches | 6 | PatchIndex: number = 1..6; OwnerUserId: number = 0 (server writes) | patch lookup | world-builder |
| PatchSlot | Model | Patches | 30 | PatchIndex: number = 1..6; SlotIndex: number = 1..5 (runtime: Unlocked, Crop, WeightLbs, Ripe, RipePct, WaterReadyAt, InstantGrows by the server) | slot lookup, playtester counts | world-builder |
| SeasonalDecor | Model or UnionOperation | Hub ~16, Patches 4 each (24), Perimeter 30 | ~70 | none | decor inventory; a future seasonal swap | world-builder |

## UI Brief
`GardenGui` (ScreenGui, ResetOnSpawn false, IgnoreGuiInset false, ZIndexBehavior Sibling). All sizes Scale. Every button gets a UISizeConstraint MinSize 44x44. Clone prototypes are named `RowTemplate` (Visible false). No TextBox anywhere.
- `Hud`:
  - `CoinsLabel` (0.02,0.02 / 0.2x0.07, "🟡 1,234").
  - `BagButton` (0.02,0.10 / 0.2x0.06, "🌱 3"; opens SeedPicker in view mode).
  - `TokensLabel` (0.02,0.17 / 0.12x0.05, "⚡ 2", hidden at 0).
  - `ButtonBar` (0.89,0.30 / 0.09x0.44, vertical UIListLayout) holding `ShopButton`, `IndexButton`, `GiftButton`, `StoreButton`, each 1x0.23 with UIAspectRatioConstraint 1 and a `Pulse` UIStroke.
  - `CueLabel` (0.5,0.85 anchor 0.5 / 0.5x0.07).
- Panels: centred, anchor 0.5, 0.6x0.7, MinSize 300x260. Each has `Title`, a `CloseButton` (top-right, 0.1x0.1) and a `List` (ScrollingFrame 1x0.75):
  - `SeedPicker`: `List.Row_<id>` with `NameLabel`, `CountLabel`, `MoonLabel` (🌙 when moon), `PlantButton`.
  - `ShopPanel`: `RestockLabel` "Next delivery m:ss"; `List.Row_<id>` with `NameLabel`, `PriceLabel` "150 🟡", `LeftLabel` "x3 left", `BuyButton` (dimmed when unaffordable or sold out).
  - `GiftPanel`: `Tiles.Tile1..Tile7` (claimed ✓, today highlighted), `ClaimButton`.
  - `IndexPanel`: `CompletionLabel` "Index 25%"; `Grid` (UIGridLayout, 4 columns + `FestivalColumn` "Harvest Festival 2026"). `Cell_<id>_<col>` each hold a ViewportFrame with a recoloured PumpkinPreview and `LbsLabel` ("812 lbs" or "Grow one 🌱"). Real art always: no silhouettes, no "???".
  - `StorePanel`: `List.Row_<Key>` with `NameLabel`, `BlurbLabel`, `PriceLabel` "R$ 299" from `Price_<Key>`, `BuyButton` ("Owned ✓" for an owned pass).
- `HarvestCard` (0.5,0.12 anchor 0.5,0 / 0.36x0.2): `WeightLabel` "49 lbs!", `MutationLabel` "Golden! ×3 ✨", `CoinsLabel` "+49 🟡", leaf confetti (Frames, 1 s).
- `ToastStack` (0.5,0.02 / 0.5x0.18, ToastTemplate named RowTemplate), `ShoutBanner` (0.5,0.22 / 0.7x0.07), `WaitingFrame`.
- Scripter wires: names, Visible, Text, every handler, prompt Enabled and ActionText ("Plant", "Harvest", "Unlock 300 🟡"; ActionPrompt is enabled only for: next locked slot, empty unlocked slot, ripe slot).
- ui-designer polishes: palette (cream panels #f3e3c3, wood frames #8a5a35, red accents #c8473a), UICorner, UIStroke, GothamBold, readable sizes. No gambling look.

## Signature Moments
1. **The first weigh (about 0:40).** Trigger: Garden_Harvest.
   - Server: recolour, then the model flies along a 1 s arc (14 studs high) to `ScalePlatform` and sits there 6 s. ScaleDisplay shows "<DisplayName> / 49 lbs".
   - Client: harvest card, leaf confetti, chime.
   - Builders: scripter (flight, card), world-builder (stage, display).
2. **The 4th harvest is Golden (about 4:00).** Gold recolour with sparkles, "Golden! ×3 ✨", and the Index button pulses. No shout. Scripter.
3. **A fair shout.** A record of 500+ lbs, a Moonlit, a mutation on Cinderella or rarer, or a 2,000+ lb harvest shows a banner on every client (15 s gap, queue 3). The Records Board rows update; giants show a blue rosette at 2,000 lbs that turns gold at 3,000. Scripter (queue, rosette), world-builder (board, Rosette part).

## Build Order
1. world-builder: templates (Pumpkin + Rosette + WeightTag; PumpkinPreview). The scripter's visuals depend on the exact names.
2. In parallel:
   - world-builder: Ground, FairPaths, Hub, Patches (Slot models, PromptAnchors with 3 prompts, signs, ArrivalPoints), Perimeter, Lighting, tags, SpawnLocation, `StreamingEnabled = false`.
   - luau-scripter: Remotes (8), Shared config (Balance, Content, Products, DayMath), then PlayerSchema, RateLimiter, PlayerData port (+saveNow), ShopSecrets, GardenService, ShopService, MonetizationService, Main.
3. luau-scripter: the GardenGui hierarchy, GardenController, UIAnimations. Cross-check that every FireServer path and payload matches the handlers.
4. Review (Foreman: C1 stays HIGH until real ids), UI polish, playtester (Test 7 on `DevHooks Showcase(1500)` = 24 pumpkins), computer-player.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Ground | 1 | Grass (the Baseplate) |
| FairPaths | 2 | two slabs |
| Hub | 97 | stall, stage, board, 6 lanterns, decor, spawn |
| Patches | 240 | 6 × 40 |
| Perimeter | 60 | 24 trees ×2, 6 piles, spare |
| Runtime (not static) | ≤ 186 | 30 pumpkins × 6 + 1 scale show ×6; Showcase 24×6 in Studio only |

Total 400 of 1,200; reserve 800. Each named decor part is one union, so world-builder counts parts from merged unions, not voxel boxes.

## PLAY-TEST WALKTHROUGH
Goal: as a new player, plant, water, harvest and sell, buy a seed and replant, so the tutorial completes.
Proof: `Players.<name>` attribute `TutorialStep` expected `6` within 6 seconds of the last step (backup: attribute `PumpkinsSold >= 1`). Read with execute_luau, `datamodel_type: "Server"`.
Controls:
- Keys: E = ActionPrompt (Plant / Harvest / Unlock), R = WaterPrompt, F = BoostPrompt. Or `prompt:InputHoldBegin()` / `InputHoldEnd()` on the Client.
- Buttons: `Players.<name>.PlayerGui.GardenGui.Hud.ButtonBar.ShopButton`, `.SeedPicker.List.Row_patch.PlantButton`, `.ShopPanel.List.Row_patch.BuyButton`, `.ShopPanel.CloseButton`.
Hazards per zone: Workspace.Map.Hub: none | Workspace.Map.Patches: none | Workspace.Map.FairPaths: none (no damage exists anywhere).
Steps (solo; expect PatchIndex 1, so Patch1, cx −62, cz −40):
1. Spawn at `Workspace.Map.Hub.SpawnLocation`. Within 10 s expect: the character near `Workspace.Map.Patches.Patch1.Gate.ArrivalPoint` (−40, 4, −40); attributes `DataState = "Ready"`, `PatchIndex = 1`, `TutorialStep = 0`, `Seeds_patch = 1`; `Patch1.OwnerUserId` = your UserId.
2. Navigate to (−44, 4, −40) (aisle, beside `Patch1.Slot1.PromptAnchor` at (−44, 2.5, −45)). Expect ActionPrompt ActionText "Plant". Press E. Expect `GardenGui.SeedPicker` Visible.
3. Click `GardenGui.SeedPicker.List.Row_patch.PlantButton`. Expect `Slot1.Crop = "patch"`, `TutorialStep = 1`, model `Workspace.Runtime.Pumpkins.P1_S1`.
4. Press R (WaterPrompt). Expect `TutorialStep = 2`, `Slot1.WaterReadyAt` > now, `Slot1.WeightLbs` >= 42 by the next tick.
5. Wait until `Slot1.Ripe = true` (≤ 40 s after step 3; ActionText "Harvest"). Press E. Expect `TutorialStep = 3`, `PumpkinsSold = 1`, `Coins` >= 20 (about 49), `GardenGui.HarvestCard` Visible, one model under `Workspace.Runtime.ScaleShow`.
6. Click `GardenGui.Hud.ButtonBar.ShopButton`, then `GardenGui.ShopPanel.List.Row_patch.BuyButton`. Expect `Seeds_patch = 1`, `TutorialStep = 4`, Coins −20. Click `ShopPanel.CloseButton`.
7. At (−44, 4, −40) press E, then click `SeedPicker.List.Row_patch.PlantButton`. Expect `TutorialStep = 5`, then `6` within 6 s, plus the toast "Pumpkins keep growing while you're away 🌙".
Abort if: `PatchIndex` is not set within 15 s; `DataState` is not "Ready" within 20 s; `Slot1.Ripe` is not true 60 s after planting; a prompt never enables at its aisle point; the server log shows any error from Main or a Service.

## Risk Areas
- Scripts at the 14 cap: GardenController is large. The scripter writes it in chunks; no 15th script; a new feature goes in an existing module.
- Product ids are 0: C1 is HIGH until Aiden sends the 7 ids (the GM writes them). Rows with id 0 stay hidden, so nothing sells broken.
- A union recolour needs `UsePartColor = true`. A failed UnionAsync leaves a multi-part Model; recolouring a Model must loop its Parts. Playtester checks 6 parts per pumpkin.
- ScaleTo at D = 1 (scale 0.143): stepped at 1%. BillboardGui offsets are set explicitly after each ScaleTo, never assumed scaled.
- An Unsaved or Failed session cannot act (update returns false): data safety first. The NotSaved toast explains; the patch still renders.
- If the pass check fails at join, offline credit uses 1× (under-credit, never over). Retries, then `PromptGamePassPurchaseFinished` corrects later purchases.
- Global stock assumes one place version. During an update rollout, servers on two versions may show different stock (cosmetic; per-player limits are saved).
- Originality overlaps fixed by the brief (5-minute restock, Golden/Moonlit/Frosted, "Atlantic Giant"): keep them out of the title, icon, thumbnail and description line 1.
- One template shape in v1: "flat", "bumpy" and "lumpy" read through colour and size only. `modelKey` is the hook for real shapes later.
- Shout spam: 15 s gap and a 3-item queue; extras are dropped.
- Harvest flight vs leave: GardenService.clear destroys that player's runtime models, ScaleShow included.

## Mobile Checklist
- [x] every action has a touch path (ProximityPrompts give tap buttons; HUD and panel buttons)  - [x] UI Scale-based, 44 px MinSize on every button  - [x] parts under budget (400 of 1,200; runtime ≤ 186)

## WAITING ON AIDEN
- { "gate": "pricing", "ask": "Create in Creator Hub > Giant Pumpkin > Monetization the 3 game passes (2x Growth, +1 Patch Slot, Brass Watering Can; suggested 299/249/149 R$) and 4 developer products (Coins S 3,000 / Coins M 15,000 / Coins L 60,000 coins, Instant Grow +1 token; suggested 49/149/399/39 R$) at your prices, then send the 7 ids (same ask as state A2).", "since": "2026-10-10" }
- { "gate": "universe", "ask": "Create the Giant Pumpkin universe once in Studio (Baseplate > Publish to Roblox as a new experience, Private), as state A1 already asks.", "since": "2026-10-10" }
- { "gate": "studio_ui", "ask": "Experience Settings: Places > Max Players 6; Avatar > R15 only; Security > Enable Studio Access to API Services (on, if not done in A1).", "since": "2026-10-10" }
- { "gate": "questionnaire", "ask": "Answer the maturity questionnaire as Minimal: cosy farming, no violence, blood, fear, romance or crude humour; no free-form user creation (built-in chat only); free random mutation at harvest that is never purchasable (no paid random items); no paid trading.", "since": "2026-10-10" }
- { "gate": "live_publish", "ask": "At the end of the session (release decided 2026-10-10): pick one of the 3 titles (Giant Pumpkin Weigh-Off / Pumpkin Fair Champion / Heaviest Pumpkin at the Fair), then publish and set the experience Public in Creator Hub.", "since": "2026-10-10" }

ARCHITECTURE COMPLETE
