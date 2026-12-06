# VOXELWARS HUB — Architecture Document
Cycle: voxelwars v1, feature design 2 (revision 2: folds in the direction board) | Studio: not provided (state.json names 0024ab07-4008-44ca-a220-45f76f21806c, place "VoxelWars", placeId 102398406188704; I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-hub.md (Game Master writes it)
Architecture: T-Interactive/games/voxelwars/architecture.md (bots, C-SYSTEMIC). This document is a **companion** to it. Keep both and file this one as `architecture-hub.md`. It **supersedes my first hub document** delivered earlier in this run. Board read: T-Interactive/games/voxelwars/art/board-hub/experience-spec.md (index.html renders). | Task: TYPE B — the hub (lobby) expansion and the meta systems.
Task type: B | Genre: Hypixel-style voxel minigame network (Aiden's choice). Kits: T-Interactive/kits/README.md. Content label target: Minimal (PvP violence already flagged; audience 16+).
HOOK: Six voxel minigames that always start (honest [BOT]s fill empty seats), and every match pays Gold and XP into an autumn island hub where you unlock classes, open crates and fight for a statue on the leaderboard podium.
ORIGINALITY CHECK: RISK
Originality source: online (apis.roblox.com omni-search "skywars bedwars minigames", 2026-10-29) plus the carried cycle-1 verdict (RISK vs Easy.gg BedWars)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 3255 (hard limit 5000; actual before this cycle 2)

## What changed in revision 2 (the coordinator's 4 points, decided)
1. **HIGH: hub currency attribute names.** I adopt the board's attribute set (spec section 9), with one rename (point 2):
   - `HubGold`, `Gems`, `AccountLevel`, `AccountXp`, `AccountXpNext`, `EquippedClass`, `GoalText`, `GoalProgress`, `Badge_Crates`, `Badge_Classes`, `Badge_Upgrades`, `Badge_Index`, plus `ProfileLoaded`, `PaidRandomAllowed` and `Cos_<Slot>`.
   - The profile fields are named `HubGold` and `Gems` too.
   - Nothing in the meta layer reads or writes the Player attributes `Gold` or `Emerald`. Those stay Bed Wars match resources, and LobbyService `RESET_ATTRIBUTES` is unchanged. The reviewer greps for this.
2. **MEDIUM: "Emerald" collision.** Decision: the **premium currency is renamed Gems**, and the paid crate becomes the **Gem Crate**. The Bed Wars Emerald resource is unchanged.
   - Why the premium side: a Robux currency that shares a word with a free in-match resource invites a player to buy "Emeralds" expecting Bed Wars power (R8, fair readable pricing).
   - Renaming Bed Wars instead would touch Config.Modes.BedWars generators and shop rows, the bot brain, and harness C10.
   - Hub Gold keeps the word "Gold". The board separates it by place: hub HUD versus the match InfoPanel, which shows ingot icons only.
   - The display words are Config rows (`Meta.Currencies.Premium.DisplayName = "Gems"`, `.CrateName = "Gem Crate"`). If Aiden wants "Emeralds" back, it is a two-string change. Internal ids stay `Gems`.
   - Board names that change: `Wallet.Emeralds` → `Wallet.Gems`, `CrateCard_Emerald` → `CrateCard_Gem`, `WalletPills.Emeralds` → `WalletPills.Gems`.
3. **LOW: hub bots.** Adopted, capped at 2. They run on the existing bot runtime with a new `Brains.Hub` (wander between `HubWaypoint` parts and pause).
   - They are labelled `[BOT]`, are not Players, and are never counted in "Online".
   - They are cosmetic-only looks from Config rows, never a real player's items.
   - They are evicted first when queue fill needs the seats, and are off in Studio unless the harness turns them on, so C19 stays valid. New check C37.
4. **Board assumptions:**
   - Head slot = hats on the player's own avatar: confirmed.
   - Fastest Win: changed to Duels-only (confirmed), on a 30-day **season** that also scopes Top Kills and Best Streak, as the board's "Last 30 days" headings say. It is implemented as season-keyed OrderedDataStores. OrderedDataStore cannot do a rolling window.
   - Training yard = world-only dummies: confirmed. A client-only damage-number pop with no remote, no reward and no server path.
   - Classes: I propose the real list (below), 8 to fill the 4×2 grid, using only items that exist today. The board's Archer, Bomber and Frostbite need new systems (a Bed/Sky Wars bow, TNT, a freeze status), so they go to next_planned.
   - All prices, odds, refunds, pack sizes and rewards that cost or grant currency are Config rows flagged `Placeholder = true` under `Meta.PricingPlaceholder = true`, pending the pricing gate.

## Core Concept
VoxelWars keeps its six modes and bot fill, and adds a persistent account layer that lives on a physical hub:
- Gold, Gems and XP/level are earned per match.
- Classes are kit loadouts applied at spawn in Bed Wars and Sky Wars.
- Upgrades are permanent Gold levels.
- The Locker has 7 cosmetic slots, visible to everyone.
- Crates: the Wood Crate is bought with Gold; the Gem Crate is a paid random item, PolicyService fail-closed, odds shown, with pity.
- The Index is a collection book with page rewards.
- Three seasonal OrderedDataStore boards each carry a #1 statue.

The hub follows Aiden's reference closely in feel and layout, with our own names, logo, items and icons.

All modes stay in this place (Aiden 2026-10-29). **Seam for `next_planned`:** the MatchService mode contract plus `RewardService.OnMatchEnded(summary)` taking a plain table. A mode moved to a sibling place later posts the same summary (MemoryStore or teleport data) and nothing in the meta layer changes.

## Originality Check
| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| [PART 2] BedWars (Easy.gg, place 6872265039; 19,872 playing, 2.49M upvotes at check time) | bed defence, generators, kits, many modes from one lobby, crates and pass | weak: same genre loops for Bed Wars and Sky Wars; classes and crates are genre staples | weak: mode names are genre terms; our own title, logo, class and item names | weak: one hub island with stations queueing into arenas |
| SkyWars [SEASON 3!] (place 8542259458; 989 playing) | island chests, bridge, last one standing; kits, seasons | partial: Sky Wars is one of six modes | different title | different: single-mode game |
| [UPD] Block Wars (place 132768098780837; 1,435 playing) | voxel team PvP | partial: six modes plus bot fill | different title | not inspected beyond the search hit |
| Battle Minigames (place 122593073500987; 374 playing) | rotating minigames | different: player-chosen queues | shares the "minigames" keyword | not inspected |
| Murder Minigames (place 94117097581780; 33 playing) | murder rounds | different: MM is one of six | genre term | not inspected |

Verdict: RISK.
- The station hub plus Bed Wars and Sky Wars reads as a reskin of BedWars in loop and place structure. That is the honest result of Aiden's "very close match" choice.
- I revised the hook once (guaranteed starts plus every match paying into the account layer). It is still RISK.
- Guard for the Game Master: never echo the reference game's name, logo, item names or text in the title, description, keywords or icon.

## Content Label
Target Minimal. It may end at Mild because of PvP (gate id 1). Declared features:
- Paid random items: the Gem Crate (odds shown first, server roll, pity, PolicyService fail closed).
- Bounded pay-for-advantage: Gem class (Tank) and Gold upgrades. MaxHealth ≤ 125, WalkSpeed 13-18, Bed Wars and Sky Wars only.

No new free text: kill messages, titles and goal lines are fixed Config strings, and names are Roblox usernames or display names.

Not put in: trading, gifting, any TextBox, gore or kill-cams, countdown or "last chance" offers, and a daily streak that zeroes on a missed day (the first-win bonus is a capped bank, R5). Descriptor Aiden declares: paid random items.

## Kit Composition
Base: none (petsim does not fit). PolicyGate and the receipt ledger are written fresh from the luau-notes templates. Hazards avoided (kit-hazards.md):
- A second ProcessReceipt. The mirror has none today; exactly one assignment goes in ReceiptService.
- The PROFILE_KEY lesson: store `VoxelWarsStats_v1` and key `p_<UserId>` are unchanged, so v1 saves migrate in place.
- Custom chat: none.
- Unauthorized audio: the board's `Audio` keys get ids only after verification in the build pass (content/assets.json, C3).

## Retention Design
- **First 60 s (bounce):**
  - Spawn on the gold tile at the south edge. The camera eases toward the Arena Portal (plaza centre) and the three boards behind it.
  - PLAY pulses and the goal chip says "Play your first match". Tap PLAY or walk to the portal.
  - Bots fill in 8 s and the match starts about 10 s later (Duels about 4 s later, because one bot fills it). Duels is tagged "Quick · good first match".
- **Visible progress every 30 s:**
  - The post-match RewardToast counts "+51g / +54 XP" into the wallet. The XP bar fills.
  - Badges appear only when you can act (Crates "1" once the Wood Crate is affordable).
  - The goal chip always names the next thing ("Open a Wood Crate · 250g", "Next: Builder · 187 / 1,000g").
- **D1 return reason:**
  - The First Win bank (+150 Gold on a win, one charge per UTC day, cap 3, never zeroes).
  - The next class in reach.
  - Wood Crate pity shown on the card.
- **Week 1:** Index page rewards (50% and 100% per page) and the season boards (30 days).
- **Weekly live-ops slot:** Monday 00:00 UTC (`Meta.Store.EpochMonday = 1767571200`, 2026-01-05). The ShopPanel `FeaturedCard` rotates through `Meta.Store.Rotation` rows. The season roll (every 30 days from the same epoch) resets the boards.
  - Both are real server timers from `os.time()`.

## Core Loop
1. **Hub:** the HUD reads profile attributes; panels read the `Profile_Sync` snapshot.
2. **PLAY → ModePicker → queue → match** (existing). At spawn, `LoadoutService` applies class and upgrades, server-side, for real players in Bed Wars and Sky Wars only.
3. **Fight:** PlayerState splits RealKills, RealFinalKills and BotKills.
4. **Match end:** `RewardService.OnMatchEnded` computes Gold and XP from the server's own record:
   - Quit gives 0.
   - Bot-sourced Gold is capped per day.
   - Bots never have a profile.
   - It applies ops and sends `Meta_Result("Reward")` → RewardToast, and LevelUp if any.
5. **Spend:** Upgrade_Buy, Class_Unlock / Class_Equip, Crate_Open, Store_Buy, Locker_Equip, Index_Claim. Each sends an id. The server checks row, funds, ownership and state.
6. **Status:** cosmetics are visible to others. Boards refresh every 120 s, and a new #1 swaps the statue.

## Service Architecture
```
ServerScriptService.Server
├─ Main (Script)                         MODIFIED  boot order, meta wiring, MetaHarness
├─ Participant, Kit                      unchanged
├─ RateLimiter (ModuleScript)            NEW
├─ Bots/Brains/Hub (ModuleScript)        NEW  hub idle wander
├─ Bots/* (others)                       unchanged
├─ Modes/BedWars (ModuleScript)          MODIFIED  kill line via CosmeticService
├─ Modes/* (others)                      unchanged
└─ Services
   ├─ StatsService                       MODIFIED  profile store, SCHEMA_VERSION 2 (foreman dataSchemaFile, unchanged path)
   ├─ PolicyGate                         NEW
   ├─ ReceiptService                     NEW  the only ProcessReceipt
   ├─ RewardService                      NEW
   ├─ LoadoutService                     NEW
   ├─ ClassService                       NEW  + hall mannequins
   ├─ UpgradeService                     NEW
   ├─ CosmeticService                    NEW  Locker, dressing, name tags, kill lines, bot looks
   ├─ CrateService                       NEW
   ├─ StoreService                       NEW  hub Shop stall (not the in-match ShopService)
   ├─ IndexService                       NEW
   ├─ LeaderboardService                 NEW
   ├─ HubStatusService                   NEW  goal chip + badges (attributes)
   ├─ LobbyService                       MODIFIED  binds Workspace.Map, lighting preset, NPCs, fallback island
   ├─ MatchService                       MODIFIED
   ├─ BotService                         MODIFIED  CloneRig, hub bots, eviction, orphan exemption
   └─ MatchEvents, CharacterService, InventoryService, VoxelService, CombatService, ShopService, QueueService   unchanged
ReplicatedStorage
├─ Shared/Config                         MODIFIED  one line: Meta = require(script.Parent.MetaConfig)
├─ Shared/MetaConfig                     NEW  every meta row (placeholders flagged)
├─ Shared/Progression                    NEW  pure level and index math
├─ Shared/Net                            MODIFIED  +12 names (14 → 26)
├─ Remotes                               26 RemoteEvents
└─ Assets/Fx                             experience-designer (CrateBurst, RaritySparkle, Confetti, LeafFall, PortalShimmer, LevelUpRing, DropTrail_<ItemId>)
ServerStorage
├─ VoxelTest/BotHarness                  MODIFIED  Extend(), start{meta}, hubBots handler hook, B2 fix
├─ VoxelTest/MetaHarness                 NEW  C20-C37
└─ Cosmetics/Head/<Id>, Cosmetics/Cape/<Id>   world-builder voxel Models (union, ≤2 parts, Handle + AttachOffset)
StarterGui (experience-designer builds; luau-scripter wires by Name)
├─ HubHud, HubPanels, Moments            hub (this cycle)
└─ MatchHud                              in-match restyle (build order step S13; may slip to the next cycle)
StarterPlayer.StarterPlayerScripts
├─ ClientMain                            MODIFIED  init Meta + MetaUI; combined modal; TouchControlsEnabled handling
└─ Controllers
   ├─ Meta                               NEW  snapshot cache + signals
   ├─ MetaUI                             NEW  HubHud, HubPanels, Moments, ModePicker, station prompts, board YOU rows, statue spin
   ├─ Hud                                MODIFIED  legacy PLAY/menu only when HubPanels is missing; OpenGameMenu()
   ├─ Interact                           MODIFIED  training-dummy hit pop (client only)
   └─ Hotbar, UI                         unchanged (Hotbar moves into MatchHud in S13)
Workspace
├─ Map (static, world-builder)           HubIsland, SpawnPad, Plaza, ArenaPortal, Spine, LeaderboardRow, ClassesHall,
│                                        ShopStall, UpgradesStall, LockerBooth, CrateStage, IndexLibrary, TrainingYard,
│                                        Garden, Walkways, Decor
├─ Arenas, VoxelBots (runtime)
└─ Baseplate and the default SpawnLocation: removed
```
Scripts: 40 + 19 new = 59.

### Scripts Detail
**StatsService — Server.Services.StatsService** (schema owner)
- **Purpose:** load, hold, mutate and save the v2 profile. Keeps leaderstats Wins and Kills, UpdateAsync, retry and BindToClose.
- **Key functions:**
  - `Init`, `Add(player, "Wins"|"Kills", n)` (kept), `Get`.
  - `IsLoaded(player)`, `Read(player)` (read-only), `View(player)` (client snapshot).
  - `Apply(player, ops, reason): boolean`: validates paths against `FIELDS`, applies to memory, queues Pending, sets attributes, schedules a coalesced `Profile_Sync`, fires `MatchEvents.Fire("ProfileOps", …)`, then calls `HubStatusService.Refresh(player)`.
  - `CommitReceipt(player, purchaseId, ops)`, `OnSaved(fn)`, `CurrentSeason()`.
  - Studio-only test hooks: `_TestMigrate`, `_TestMerge`, `_TestReset`, `_TestGrant`.
- **Write strategy (decided and justified).** The delta model is kept and generalised into commutative or monotonic ops, so replaying pending ops over whatever another server stored is always correct:
  - `Add {Path, Amount}`: currencies and counters.
  - `Own {Set, Id}`: union into `Owned.Classes`, `Owned.Cosmetics`, `IndexSeen`.
  - `Max {Path, Value}`: upgrade levels, BestStreak, LevelRewarded, `IndexClaimed.<page>`.
  - `Min {Path, Value}`: `FastestWin.<mode>`.
  - `Set {Path, Value}`: Equipped, CurrentStreak, Pity, WinBonus, Daily.
  - `Season {Kind = Add|Max|Min, Field, Value, SeasonId}`: the transform resets the `Season` block when `SeasonId > stored.Season.Id`, and drops the op when `SeasonId < stored.Season.Id`.
  - Pending is compacted per kind. The transform applies Season, Add, Own, Max, Min, Set, then clamps currencies at ≥ 0. Only what was applied is cleared after a successful write.
  - Full-profile SetAsync is rejected: a failed load must never let a save overwrite real data (today's guarantee), and union or monotonic ops can never lose an item another server granted.
  - **Spending** is the one non-commutative risk (fast rejoin, double spend). It is closed by a **session lock** inside the record:
    - Load is an UpdateAsync that claims `Lock = {JobId, At}` when it is absent, stale (> `LockStaleSeconds`) or already ours. If another server holds it fresh, the transform returns nil (no write) and the load retries every `LockRetrySeconds` up to `LockWaitSeconds`, then steals.
    - Autosave every `AutosaveSeconds` refreshes `At`. The leave and BindToClose save clears it.
  - **Load failure live:** `ProfileLoaded = false`; earnings still accrue as deltas; every spend or equip rejects with `notloaded`; retry every `LoadRetrySeconds`. In Studio, a nil store or failed loads give an in-memory profile with `Persistent = false`.
- **Daily accruals at load:** `WinBonus.Banked = min(Cap, Banked + days since WinBonus.Day)`; Daily resets on a new UTC day; the Season block resets when `CurrentSeason() > Season.Id`.
- **Attributes it writes:** `ProfileLoaded`, `HubGold`, `Gems`, `AccountLevel`, `AccountXp` (XP into the current level), `AccountXpNext` (XP needed for the next level), `EquippedClass`.

**PolicyGate — Server.Services.PolicyGate**
- The luau-notes template. `Load(player)` runs on PlayerAdded under pcall; an error means not allowed.
- It sets the `PaidRandomAllowed` attribute.
- Also `CanBuyRandomItem`, `Clear`, and Studio-only `_TestOverride`.

**ReceiptService — Server.Services.ReceiptService**
- `Init` assigns `MarketplaceService.ProcessReceipt = Process`.
- `Process(receipt)`:
  1. Find the player; the pack by `Meta.Products.ByProductId[ProductId]`; check `IsLoaded`.
  2. If any of these is missing, return `NotProcessedYet`.
  3. Otherwise call `StatsService.CommitReceipt(player, tostring(PurchaseId), {{Op="Add", Path="Gems", Amount=pack.Gems}})`.
- `CommitReceipt` is one `pcall(store.UpdateAsync, …)`:
  - If `Receipts[id]` already exists, return unchanged ("already").
  - Otherwise apply the ops and the ledger together, and trim to `ReceiptLedgerMax`.
  - Memory is updated without queueing, because the ops are already persisted.
- `_TestProcess(receipt, packRow)` is Studio only. The client only prompts.

**RewardService — Server.Services.RewardService**
- `OnMatchEnded(match, winners)` is passed as `MatchService.Init{OnMatchEnded}` and pcall-wrapped by the caller.
- It skips harness matches without `Data.Meta`.
- It pays each IsPlayer, IsPresent, non-Quit participant.
- `Compute(input)` is a pure function:
  - `input = {modeId, practice, quit, winner, counted, realKills, realFinalKills, botKills, matchSeconds, botGoldToday, banked, goldRushLevel}`.
  - Quit, or `matchSeconds < MinMatchSeconds`, gives 0.
  - `realBase` (not practice) = Participation + realKills×Kill + realFinalKills×FinalKillBonus + (counted ? Win : 0).
  - `botBase` = botKills×BotKill + (practice ? Participation + (winner ? PracticeWin : 0) : 0).
  - `m = ModeMultiplier[mode] × (1 + GoldRushPerLevel × goldRushLevel)`, Gold only; XP uses the mode multiplier alone.
  - `gold = floor(realBase×m) + min(floor(botBase×m), max(0, BotGoldDailyCap − botGoldToday)) + (winner and banked ≥ 1 ? FirstWinBonus : 0)`.
  - XP is the same shape with the XP rows, uncapped.
  - "Practice" = `match.StartRealCount < 1 + Config.Bots.MinRealOpponentsForWin`.
- **Ops it applies:**
  - Add HubGold, Xp, Matches 1, FinalKills.
  - Set Daily and WinBonus.
  - Streak: a counted win sets CurrentStreak +1 and Max BestStreak, and also applies `Season Max BestStreak`; a real loss with winners sets CurrentStreak 0; practice or draw changes nothing.
  - A counted Duels win applies `Min FastestWin.Duels` and `Season Min FastestDuels` (tenths of a second).
  - Every real kill applies `Season Add Kills`. Lifetime Kills stays on MatchService.OnStat.
  - Level-up rewards for levels above LevelRewarded, then `Max LevelRewarded`.

**LoadoutService — Server.Services.LoadoutService**
- `Applies(match, p)`: IsPlayer, `Meta.Classes.Modes[mode]`, and not a harness match without `Data.Meta`.
- `ApplySpawn(match, p)` runs every life:
  - Class `Stats` plus ToughSkin: MaxHealth (cap `MaxHealthCap`; Health = MaxHealth); WalkSpeed (base + delta, clamped).
  - Class `Armor` minimum (Armor attribute = max).
  - SharpStart: Bed Wars `InventoryService.ReplaceKind(p, "Sword", "StoneSword")`; Sky Wars `Give WoodSword` when no Sword is held.
- `ApplyStart(match)` runs once, after `mode.Start`:
  - Class `StartItems[mode]`.
  - StartBlocks (Wool or Wood).
  - StartIron (Bed Wars `Iron` attribute += 4×level).
  - ApplePouch.
- An unloaded profile gets the default class and no upgrades.

**ClassService — Server.Services.ClassService**
- **Remotes:** Class_Unlock, Class_Equip.
- **Mannequins:** `Init` spawns them in task.spawn:
  1. Wait up to 20 s for `BotService.TemplateReady`.
  2. For each `Meta.Classes.Order` id: `BotService.CloneRig()`, apply the `Look` colours, Anchored, DisplayDistanceType None.
  3. Weld a single-part `ClassProp`.
  4. Name it `Mannequin_<ClassId>` and PivotTo `Workspace.Map.ClassesHall.Bays.Bay_<ClassId>.Pedestal`, facing +X.
  5. Fill the bay `Plate` SurfaceGui with the name and how the class is gained.
- If a bay is missing, warn once and skip.

**UpgradeService — Server.Services.UpgradeService**: remote Upgrade_Buy; `Level`, `NextCost`.

**CosmeticService — Server.Services.CosmeticService**
- **Remote:** Locker_Equip.
- `Dress(p, character, teamColor?)`: replaces `Cosmetic_Head`, `Cosmetic_Cape` (fallback one coloured Part) and `Cosmetic_Trail` (a Trail on HumanoidRootPart from the row colours; always on, in hub and match), then `AttachNameTag`.
- `AttachNameTag(p, character, teamColor?)`: BillboardGui `NameTag` with `TitleLabel` and `NameLabel`.
  - Colour: team colour, else NameColor, else white.
  - Fixed TextSize (TextScaled trap).
  - Bots get NameLabel only.
- `DressBotLook(bot, character, lookIndex)` for hub bots: a cape colour and head model from `Meta.HubBots.Looks`, never from a player.
- `KillLine(killer, victim)`: the equipped template with `{killer}`/`{victim}` replaced by DisplayName. Default "{victim} was toppled by {killer}".
- Mirrors `Cos_<Slot>` attributes (string, "" for none).

**CrateService — Server.Services.CrateService**
- **Remote:** Crate_Open.
- `RollRarity(crate, pity, rng, ignorePity?)` is pure: pity forces ≥ `PityMinRarity` at `PityAt`, renormalised.
- `PickItem` is uniform within the tier pool.
- Duplicates refund in the crate's own currency: Wood → Gold, Gem → Gems. No Robux value can reach Gold, so the Wood Crate stays free-currency random. This overrides the board's "duplicates refund gold" for the Gem Crate only.
- A Legendary or Mythic roll sends `Meta_Result(all hub players, "BigRoll", …)` and sets `Workspace.Map.CrateStage` attribute `LastBigRoll`.

**StoreService — Server.Services.StoreService**
- **Remotes:** Store_Buy, Store_PromptProduct.
- `CurrentWeek()`, `CurrentFeatured() = Rotation[week % #Rotation + 1]`, `FeaturedEndsAt()`.
- The prompt goes through `MarketplaceService:PromptProductPurchase` only when the pack is `Enabled` with a positive `ProductId`. It never grants.

**IndexService — Server.Services.IndexService**
- **Remotes:** Index_Claim, Index_MarkSeen.
- Pages come from `Meta.Index.Pages`. `Found(page)` = owned ids of that page. Tier thresholds: 50% (`ceil`) and 100%.

**LeaderboardService — Server.Services.LeaderboardService**
- **Stores:** resolved lazily under pcall. Three seasonal ODS names, `format(StoreNames[board], seasonId)` (Studio uses its own names).
- **Board binding:** `Workspace.Map.LeaderboardRow.Board_<Id>.Screen`. It creates a SurfaceGui `BoardGui` (Face Back = +Z) with `Header` ("TOP KILLS / Season n · ends in Xd"), `Rows.Row1..Row10` and a `You` label slot. The client fills `You`.
- **Submit:** on `StatsService.OnSaved`, submit any changed season value with `pcall(ods.SetAsync, ods, "p_"..UserId, value)`, only when the SetIncrementSortedAsync budget is at least `MinBudget`.
- **Refresh:** every `RefreshSeconds`, staggered: `pcall(ods.GetSortedAsync, ods, ascending, PageSize)` under the GetSortedAsync budget. Names come from `GetNameFromUserIdAsync` (pcall, cached).
  - Row name colour and frame apply only for players present in the server; others plain. Offline cosmetics are not readable from ODS.
- **Statue:** on a #1 change, `pcall(Players.CreateHumanoidModelFromUserId, Players, id)` for id > 0:
  - Anchor every part; CanCollide and CanQuery false; strip scripts; DisplayDistanceType None.
  - Sit it on `StatueSlot`, name it `Statue`, attribute `UserId`.
  - Fallback is a stone `BotService.CloneRig()` with UserId 0.
  - Set the `StatueChanged` attribute (os.clock) on the slot.
- Also fills the podium `Plate`, and `DebugState()` is Studio only.

**HubStatusService — Server.Services.HubStatusService**
- `Refresh(player)` is called after Apply, load and week or season roll. It sets `GoalText`, `GoalProgress` and the `Badge_*` attributes.
- Goal rules, first that applies (templates are fixed strings in `Meta.Goals`):
  1. Matches == 0 → "Play your first match" (progress −1).
  2. CrateOpens == 0 and HubGold ≥ Wood price → "Open a Wood Crate · 250g".
  3. The cheapest unowned Gold class → "Next: <Name> class · HubGold / price" (progress ratio).
  4. Next level → "LV n+1 reward · AccountXp / AccountXpNext".
  5. Otherwise GoalText "" and progress −1 (chip hidden).
- Badges:
  - `Badge_Crates` = number of crates affordable now, max 9; the Gem Crate counts only when PaidRandomAllowed.
  - `Badge_Classes` = unlockable now.
  - `Badge_Upgrades` = affordable now.
  - `Badge_Index` = owned ids not in `IndexSeen`.

**LobbyService:** see Script Modifications.

**RateLimiter — Server.RateLimiter**: the template; `Allow(player, key)` with gaps from `Meta.Remote.Gaps`, and `Clear`.

**Brains.Hub — Server.Bots.Brains.Hub**
- `Tick(bot, ctx)`: when arrived (within ArriveDistance) or stuck, pause `rng:NextNumber(PauseMin, PauseMax)`, then `BotNav.MoveTo` a random `HubWaypoint` other than the current one.
- Walk speed `Meta.HubBots.WalkSpeed`. It never calls a combat, voxel, shop or meta service.

**MetaConfig, Progression (Shared):** rows below; pure math. **Meta, MetaUI (client):** see UI Brief. **MetaHarness:** see PLAY-TEST WALKTHROUGH.

## Data Flow
**META GUARD** runs first on every new C→S handler and fails silently:
1. `RateLimiter.Allow(player, name)`.
2. `player.Parent == Players`.
3. `StatsService.IsLoaded`, else `Meta_Result Error "notloaded"`.
4. Not in a match (`MatchService.GetMatch(player) == nil`), else "inmatch".

Profile_Ready runs steps 1-2 only; Store_PromptProduct skips step 4. Type and range failures are silent. Error codes go only for states a legit client can reach: `funds`, `owned`, `notowned`, `level`, `maxlevel`, `policy`, `disabled`, `rotation`, `tier`, `notloaded`, `inmatch`. Bots are not Players and no bot code calls these services.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Profile_Ready | RemoteEvent | C→S | none | gap 2 s; present | `Profile_Sync(view)` |
| Class_Unlock | RemoteEvent | C→S | classId: string | META GUARD; string ≤ 32; `Meta.Classes.Rows[id]` exists; not owned; `row.Unlock.Kind` is "Free", "Gold", "Gems" or "Level"; Gold/Gems balance ≥ Amount; Level: AccountLevel ≥ Amount | Gold/Gems: Add −Amount; Own Classes id; `Meta_Result("Unlocked")` |
| Class_Equip | RemoteEvent | C→S | classId: string | META GUARD; string ≤ 32; row exists; owned | Set Equipped.Class; `EquippedClass` attribute |
| Upgrade_Buy | RemoteEvent | C→S | upgradeId: string | META GUARD; string ≤ 32; row exists; level < MaxLevel; HubGold ≥ `Costs[level+1]` | Add HubGold −cost; Max Upgrades.<id> |
| Locker_Equip | RemoteEvent | C→S | slot: string; cosmeticId: string or `false` | META GUARD; slot in the 7 slots; string ≤ 32; row exists; `row.Slot == slot`; owned | Set Equipped.<slot>; `Cos_<slot>`; `Dress` in the hub |
| Crate_Open | RemoteEvent | C→S | crateId: string | META GUARD; gap 0.8 s; string ≤ 16; row exists and Enabled; `PaidRandom` → `PolicyGate.CanBuyRandomItem` (else "policy"); balance ≥ price | server roll; Add −price, Set Pity, Own or Add refund, Add CrateOpens; `Meta_Result("Roll")` |
| Store_Buy | RemoteEvent | C→S | offerId: string | META GUARD; string ≤ 32; equals `CurrentFeatured().OfferId` (else "rotation"); not owned; balance ≥ price | Add −price; Own Cosmetics |
| Store_PromptProduct | RemoteEvent | C→S | packKey: string | GUARD 1-3; gap 2 s; string ≤ 32; pack exists; `Enabled`; `ProductId` is a number > 0 (else "disabled") | `PromptProductPurchase`; grant only in ProcessReceipt |
| Index_Claim | RemoteEvent | C→S | pageId: string; tier: number | META GUARD; string ≤ 32, page exists; tier is an integer 1 or 2, not NaN; `tier == IndexClaimed[page] + 1`; Found ≥ threshold (else "tier") | the page's tier reward ops; Max `IndexClaimed.<page>` |
| Index_MarkSeen | RemoteEvent | C→S | pageId: string | META GUARD; gap 0.5 s; page exists | Own IndexSeen for every owned id of that page (server-derived); Badge_Index recomputed |
| Profile_Sync | RemoteEvent | S→C | view table | coalesced `SyncCoalesceSeconds` | client cache |
| Meta_Result | RemoteEvent | S→C | kind, data | kinds: Reward, Unlocked, Roll, BigRoll, Error, Claimed, Bought | Moments and toasts |

Not a remote: `MarketplaceService.ProcessReceipt` → `ReceiptService.Process`, the single handler with the ledger in the profile record. Existing remotes are unchanged. ModePicker uses the existing `Queue_Request` and `Lobby_Snapshot`.

ProfileView fields:
- `{ HubGold, Gems, Xp, Level, XpInto, XpToNext, Wins, Kills, Matches, CrateOpens, BestStreak, CurrentStreak, FastestWin }`
- `Season = {Id, EndsAt, Kills, BestStreak, FastestDuels}`, `Owned`, `Equipped`, `Upgrades`, `Pity`, `IndexClaimed`, `IndexSeen`
- `WinBonusBanked, BotGoldToday, PaidRandomAllowed`, `Store = {Week, EndsAt, FeaturedOfferId}`, `Persistent`.

New MatchEvents names (live fires; the harness listens): `ProfileOps`, `Reward`, `MetaResult`.

## Config (Balance)
Everything lives in `ReplicatedStorage.Shared.MetaConfig`, reached as `Config.Meta.*`. **`Meta.PricingPlaceholder = true`**, and every price, odds, refund, pack or currency-reward table carries `Placeholder = true` until Aiden's pricing gate.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Meta (in Config) | table | `require(script.Parent.MetaConfig)` | all | one entry point |
| PricingPlaceholder | boolean | true | MetaUI (a small "test prices" footer in Studio only), reviewer | marks every price as an example |
| Currencies.Soft | table | {Id="HubGold", DisplayName="Gold", Suffix="g"} | MetaUI, HubStatusService | hub Gold, separate attribute |
| Currencies.Premium | table | {Id="Gems", DisplayName="Gems", CrateName="Gem Crate"} | MetaUI | rename decision (point 2) |
| Hub.SpawnPoint | Vector3 | (0, 201.5, 56) | LobbyService.SpawnCFrame | the gold tile |
| Hub.SpawnSpread | number | 4 | SpawnCFrame | stays on the pad |
| Hub.SpawnLook | Vector3 | (0, 0, -1) | SpawnCFrame | faces the portal and the boards |
| Hub.MapWaitSeconds | number | 10 | Lobby, Class, Leaderboard, HubBots | wait for Workspace.Map |
| Hub.LightPreset | string | "GoldenHour" | LobbyService | the board's toggle (Aiden picks) |
| Hub.LightPresets | rows | GoldenHour / BrightNoon (World Layout) | LobbyService | single source for Lighting |
| Profile.AutosaveSeconds / LockStaleSeconds / LockRetrySeconds / LockWaitSeconds / LoadRetrySeconds | number | 60 / 150 / 3 / 15 / 30 | StatsService | lock and loss bounds |
| Profile.ReceiptLedgerMax / SyncCoalesceSeconds | number | 200 / 0.25 | StatsService | |
| Profile.DefaultClass | string | "Brawler" | StatsService, LoadoutService | free class |
| Remote.Gaps | {[string]: number} | Default 0.25, Crate_Open 0.8, Store_PromptProduct 2, Profile_Ready 2, Index_Claim 0.5, Index_MarkSeen 0.5 | RateLimiter | |
| Remote.IdMaxLength | number | 32 | handlers | |
| Rewards.ParticipationGold / ParticipationXp | number | 25 / 30 | RewardService.Compute | |
| Rewards.KillGold / KillXp | number | 10 / 15 | Compute | real kills |
| Rewards.FinalKillBonusGold | number | 10 | Compute | |
| Rewards.BotKillGold / BotKillXp | number | 3 / 3 | Compute | |
| Rewards.WinGold / WinXp | number | 100 / 100 | Compute | counted win |
| Rewards.PracticeWinGold / PracticeWinXp | number | 40 / 40 | Compute | lone players progress |
| Rewards.FirstWinBonusGold | number | 150 | Compute | D1 reason |
| Rewards.WinBonusBankCap / WinBonusStartBanked | number | 3 / 1 | StatsService | R5 bank |
| Rewards.BotGoldDailyCap | number | 600 | Compute | anti-farm |
| Rewards.MinMatchSeconds | number | 15 | Compute | no instant-forfeit pay |
| Rewards.ModeMultiplier | {[mode]: number} | BedWars 1.5, SkyWars 1.25, Duels 0.75, TNTRun 1, Spleef 1, MurderMystery 1 | Compute | pay per minute is roughly even |
| Progression.XpBase / XpStep / MaxLevel | number | 200 / 100 / 100 | Progression | LV 2 after ~3 matches |
| Progression.LevelUpGold / LevelUpGems / MilestoneEvery / MilestoneGems | number | 50 / 5 / 5 / 20 | RewardService | the free Gem trickle (Placeholder) |
| Loadout.MaxHealthCap / WalkSpeedMin / WalkSpeedMax | number | 125 / 13 / 18 | LoadoutService | bounded advantage |
| Classes.Modes / Upgrades.Modes | {[mode]: boolean} | BedWars, SkyWars | LoadoutService | Duels, TNT Run, Spleef and MM stay fixed-kit |
| Classes.Order | {string} | Brawler, Builder, Miner, Scout, Knight, Forager, Medic, Tank | ClassService, MetaUI | bay order and 4×2 grid |
| Upgrades.BlocksPerLevel / IronPerLevel / HealthPerLevel / GoldRushPerLevel | number | 8 / 4 / 5 / 0.05 | LoadoutService, RewardService | |
| Store.EpochMonday | number | 1767571200 | Store, Leaderboard, Stats | 2026-01-05 00:00 UTC |
| Leaderboards.SeasonDays | number | 30 | StatsService.CurrentSeason, LeaderboardService | "Last 30 days" boards |
| Leaderboards.StoreNames | table | TopKills "VW_TopKills_S%d", BestStreak "VW_BestStreak_S%d", FastestWin "VW_FastestDuels_S%d" (Studio: "VW_Studio_…") | LeaderboardService | per-season stores |
| Leaderboards.RefreshSeconds / StaggerSeconds / PageSize / MinBudget / NameCacheSize | number | 120 / 40 / 10 / 5 / 200 | LeaderboardService | budgets |
| Leaderboards.StatueSpinSeconds | number | 20 | MetaUI | the board's 360° spin |
| Leaderboards.StatueFallbackColor | Color3 | #7D7D86 | LeaderboardService | |
| HubBots.Enabled / InStudio | boolean | true / false | BotService | the hub feels alive; off for harness determinism |
| HubBots.Count | number | 2 | BotService | point 3 (2-3) |
| HubBots.KeepFreeForFill | number | 6 | BotService | hub bots never block a match seat |
| HubBots.PauseMin / PauseMax / WalkSpeed / RespawnSeconds | number | 3 / 8 / 10 / 20 | Brains.Hub, BotService | idle stroll |
| HubBots.Looks | rows | {Cape="Cape_Autumn", Head="Head_Beanie"}, {Cape="Cape_Red", Head="Head_PumpkinHat"}, {Cape="Cape_Knight", Head=""} | CosmeticService.DressBotLook | config looks, never player items |
| Training.DummyHitText | string | "-%d" | Interact (client) | damage pop only |
| UI.ToastSeconds | number | 5 | MetaUI | |
| Icons | {[id]: string} | {} | MetaUI | filled from verified art |
| Audio | {[key]: string} | {} (keys from the board, section 8) | MetaUI | ids added only once verified (C3) |
| Goals | table | the 4 goal templates above | HubStatusService | fixed strings |

Content tables (rows, not systems):

**Rarities** (ordered; board colours): Common #B8B8B8, Uncommon #7FDC6A, Rare #4EA3FF, Epic #B26CFF, Legendary #FFB02E, Mythic #FF5A8A. The board's "Relic" tier is not in v1; Aiden named Common through Mythic.

**Classes.Rows** (Placeholder prices; `{Id, Name, Desc, Unlock = {Kind, Amount}, StartItems = {[mode] = {{Item, Count}}}, Stats, Armor?, Kit = {3 item ids for the card icons}, Look = {Torso, Arms, Legs, Prop}}`):

| Id | Unlock | Once per match (Bed Wars / Sky Wars) | Per life | Look torso |
|---|---|---|---|---|
| Brawler | Free (default) | Steak 2 / Steak 2 | none | #C9462C |
| Builder | Gold 1,000 | Wool 16 / Wood 16 | none | #E8B13A |
| Miner | Gold 2,000 | WoodPickaxe / WoodPickaxe | none | #7D7D86 |
| Scout | Gold 3,000 | none | WalkSpeed +2, MaxHealth −10 | #5AB0F0 |
| Knight | Gold 4,500 | none | Armor Chain minimum, WalkSpeed −1 | #D8D8D8 |
| Forager | Level 10 (free at LV 10) | IronAxe, Steak 2 / IronAxe, Steak 2 | none | #5E7A2E |
| Medic | Gold 6,000 | GoldenApple 1 / GoldenApple 1 | MaxHealth +10 | #F2F2F2 |
| Tank | Gems 500 | none | MaxHealth +20, WalkSpeed −2 | #5E5E66 |

next_planned: Archer (needs a Bed/Sky Wars bow), Bomber (TNT block plus explosion), Frostbite (freeze status).

**Upgrades.Rows** (Placeholder costs, Gold):

| Id | Name | MaxLevel | Costs | Effect |
|---|---|---|---|---|
| StartBlocks | Block Pouch | 3 | 600, 1,500, 3,000 | +8 blocks per level at start |
| StartIron | Iron Purse | 3 | 500, 1,200, 2,500 | Bed Wars: +4 Iron per level at start |
| SharpStart | Sharp Start | 1 | 3,500 | Bed Wars StoneSword each life; Sky Wars WoodSword each life |
| ToughSkin | Tough Skin | 2 | 1,500, 4,000 | +5 MaxHealth per level |
| ApplePouch | Apple Pouch | 1 | 2,000 | +1 GoldenApple at start |
| GoldRush | Gold Rush | 5 | 800, 1,600, 3,200, 6,400, 12,800 | +5% match Gold per level (meta-only, no combat power) |

**Cosmetics.Rows** (`{Id, Slot, Name, Rarity, Crates, InIndex?, Visual}`; W = Wood, G = Gem):

| Slot | Rows |
|---|---|
| Head | Head_PumpkinHat Common [W]; Head_Beanie Common [W]; Head_KnightHelm Rare [W,G]; Head_Crown Legendary [G]; Head_FlameHalo Mythic [G] |
| NameColor | Name_Leaf Common [W] #E8A33D; Name_Sky Uncommon [W] #5AB0F0; Name_Ruby Rare [W,G] #E0433A; Name_Emerald Epic [G] #3CCB6A; Name_Gold Legendary [G] #FFC83D |
| Title | Title_Rookie Common [W]; Title_Bridger Uncommon [W]; Title_BedBreaker Rare [W,G]; Title_Untouchable Epic [W,G]; Title_Legend Legendary [G]; Title_Mythic "Voxel Myth" Mythic [G]; Title_Completionist Legendary [] InIndex false |
| Frame | Frame_Oak Common [W] #A8743F; Frame_Iron Uncommon [W] #D8D8D8; Frame_Diamond Epic [W,G] #5AE6E6; Frame_Ember Legendary [G] #FF7A2E |
| KillMessage | Kill_Bonk "{victim} got bonked by {killer}" Common [W]; Kill_Yeet "{killer} sent {victim} flying" Uncommon [W,G]; Kill_Leaves "{victim} was raked up by {killer}" Rare [W,G]; Kill_Pie "{killer} turned {victim} into pumpkin pie" Epic [G]; Kill_Thunder "{killer} struck {victim} down" Legendary [G] |
| DropTrail | Trail_Leaves Uncommon [W]; Trail_Sparks Rare [W,G]; Trail_Emerald Epic [G]; Trail_Ember Legendary [G]; Trail_Void Mythic [G] (colour pairs as in the Fx templates `DropTrail_<ItemId>`) |
| Cape | Cape_Red Common [W] #C9462C; Cape_Autumn Uncommon [W,G] #E07A2E; Cape_Knight Rare [W,G] #5E5E66; Cape_Emerald Epic [G] #3CCB6A; Cape_Phoenix Legendary [G]; Cape_Starfall Mythic [G] |

**Crates.Rows** (Placeholder):
- **Wood:**
  - Price Gold 250. Odds Common 62, Uncommon 26, Rare 9, Epic 3; Legendary and Mythic shown as "not in this crate".
  - PityAt 40, PityMinRarity Epic.
  - Refund Gold: Common 40, Uncommon 80, Rare 160, Epic 400.
  - PaidRandom false.
- **Gem:**
  - Price Gems 100. Odds Uncommon 35, Rare 38, Epic 19, Legendary 6.5, Mythic 1.5; Common "not in this crate".
  - PityAt 50, PityMinRarity Legendary.
  - Refund Gems: Uncommon 10, Rare 20, Epic 40, Legendary 100, Mythic 250.
  - PaidRandom true.
- Pools: Wood C7, U6, R6, E2. Gem U2, R6, E6, L7, M4.

**Store.Rotation** (Placeholder; one featured offer per week, cycling):
1. Head_PumpkinHat Gold 500
2. Cape_Autumn Gold 900
3. Title_Bridger Gold 900
4. Trail_Sparks Gems 150
5. Kill_Yeet Gold 900
6. Cape_Knight Gems 200
7. Frame_Iron Gold 900
8. Name_Emerald Gems 300

**Products.Packs** (Placeholder; `Enabled = false`, **no ProductId field** until priced; never `ProductId = 0`, content-lint C1):
- GemPouch 80.
- GemSack 250.
- GemChest 550.
- GemVault 1,200.

These fill the board's 2×2 pack grid. `ByProductId` is built from rows that have an id.

**Index.Pages** (Placeholder rewards in Gems; Gems only, so no Robux reaches Gold):
- Classes (8): 20 / 100.
- Head (5): 10 / 40.
- NameColor (5): 10 / 40.
- Title (6): 10 / 40.
- Frame (4): 10 / 40.
- KillMessage (5): 10 / 40.
- DropTrail (5): 10 / 40.
- Cape (6): 10 / 40.
- All (44): tier 2 only, Own Title_Completionist.

## Player Data
Store `VoxelWarsStats_v1` (live) and `VoxelWarsStats_Studio_v1` (Studio): unchanged, key `p_<UserId>`. `SCHEMA_VERSION = 2`:
```
SchemaVersion = 2
Wins = 0, Kills = 0                                  -- v1, leaderstats
HubGold = 0, Gems = 0, Xp = 0, LevelRewarded = 1, Matches = 0, FinalKills = 0, CrateOpens = 0
BestStreak = 0, CurrentStreak = 0, FastestWin = {} :: {[modeId]: number}   -- tenths of a second
Season = { Id = <current>, Kills = 0, BestStreak = 0, FastestDuels = 0 }    -- 0 = none
Owned = { Classes = { Brawler = true }, Cosmetics = {} }
Equipped = { Class = "Brawler", Head = "", NameColor = "", Title = "", Frame = "", KillMessage = "", DropTrail = "", Cape = "" }
Upgrades = {}, Pity = { Wood = 0, Gem = 0 }, IndexClaimed = {} :: {[page]: number}, IndexSeen = {} :: {[id]: true}
WinBonus = { Banked = 1, Day = 0 }, Daily = { Day = 0, BotGold = 0 }
Receipts = {} :: {[purchaseId]: number}, Lock = { JobId, At }?   -- absent when released
```
Migration:
- `MIGRATIONS = { [0] = <existing stamp>, [1] = migrateV1 }`. The keyed `[1]` satisfies schema-guard S3.
- `migrateV1` keeps Wins and Kills, adds every v2 field at its default (`Owned.Classes.Brawler`, `Equipped.Class = "Brawler"`, Banked = WinBonusStartBanked) and stamps 2.
- `normalize` then runs on every load and save:
  - Coerce non-numbers to defaults; clamp currencies ≥ 0.
  - Drop owned ids missing from Config.
  - Reset an Equipped id that is not owned.
  - Keep unknown keys.

Unsure: none. The lock and the season block are deliberate shape changes covered by the version bump.

## Monetization (design only)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| GemPouch / GemSack / GemChest / GemVault | Developer products | Add Gems 80 / 250 / 550 / 1,200 + ledger, one UpdateAsync | R$ TBD | none |
| Gem Crate | In-game, Gems 100 (Placeholder) | server roll | pricing gate | paid random items (PolicyService fail closed) |
| Tank class; Gem featured offers | In-game, Gems | handler ops | Placeholder | bounded pay-for-advantage (Tank only) |

All prices R$ TBD: pricing gate. Packs ship `Enabled = false` and the PackCard shows "Coming soon". No `content/monetization.json` until the products exist (C2); then items and products are added together.

## World Layout
Island 160×144 (X −80..80, Z −72..72) on an 8-stud grid, north = −Z. **Ground plane:** grass top Y=201. Walkable overlays (pads, plaza, paths, station floors) are 0.5 thick, top Y=201.5, and abut exactly with no overlap: they are coplanar, the grass beneath leaves no gap, and overlap would z-fight. Streaming off.

**Lighting:** LobbyService applies `Meta.Hub.LightPresets[LightPreset]` at Init; world-builder does not set Lighting. Arenas share it.
- **GoldenHour (default):** ClockTime 15.8, Brightness 2.6, Ambient #3A3029, OutdoorAmbient #8C7A68, ColorShift_Top #FFD9A8, EnvironmentDiffuseScale 0.5, ShadowSoftness 0.2. Atmosphere Density 0.28, Color #F2C9A0, Decay #B06A3B, Haze 1.2, Glare 0.
- **BrightNoon:** ClockTime 13, Brightness 3, Ambient #4A4A4A, OutdoorAmbient #9A9A9A. Atmosphere Density 0.2, Color #D8E6F2, Decay #8AA0B8, Haze 0.8.

**Palette** (SmoothPlastic; Neon only for lights):
- Grass #7FA34A. Leaves #E07A2E / #C9462C / #E8B13A.
- Dirt #8A5A3B. Stone #7D7D86 / #5E5E66.
- Cobble #A39E93, trim #847F75.
- Planks #A8743F, dark wood #6E4527. Roof #9E3B2C. Cream #EFE3C8.
- Lantern Neon #FFC56B. Portal #7A4FD0 with Neon face #B26CFF. Gold tile #FFC83D. Board slate #2A2A33, title band #D8483A.

**Removals:** `Workspace.Baseplate` and the default `Workspace.SpawnLocation`. Do not build `Workspace.Lobby`; LobbyService builds it only as a fallback when Map is absent.

Station sign colours follow the board's title-bar colours: Classes #2F7FD6, Locker #F0A020, Upgrades #D8483A, Index #D9479A, Shop #7A4FD0, Crates #1F9E8F.

Voxel generators go in `T-Interactive/shared-assets/voxel/src/voxelwars/` (the board's `concepts/hubConcepts.mjs` is the starting point). World pieces use the 1-stud grid, props the 0.5 grid. Station `PromptAnchor` parts are 2×2×2, Transparency 1, CanCollide false. Each holds a ProximityPrompt `StationPrompt`: ActionText "Open <Station>", KeyboardKeyCode E, HoldDuration 0, MaxActivationDistance 10, RequiresLineOfSight false.

### HubIsland  (Workspace.Map.HubIsland)
- Position: Vector3(0, 196, 0) | Dimensions: 160×10×144 + stone cone
- **Layers:**
  - `GrassTop` 160×2×144 at (0,200,0), #7FA34A.
  - `Dirt` 152×6×136 at (0,196,0).
  - `Stone1` 128×8×112 at (0,189,0); `Stone2` 88×8×80 at (0,181,0); `Stone3` 48×8×40 at (0,173,0).
  - Edge staircase chunks and leaf patches.
  - `EdgeWall_N/S/E/W`: invisible, CanQuery false, 40 tall, at X ±80.5 / Z ±72.5.
- Part count: ~170 | Voxel assets: to author IslandEdge (1-stud)
- Character: a floating autumn island | Life: drifting leaves (client `Fx.LeafFall`, at most 2 emitters on screen); falling off respawns you on the pad (KillY 140)

### SpawnPad  (Workspace.Map.SpawnPad)
- Position: Vector3(0, 201.25, 52) | Dimensions: 32×0.5×24 (X −16..16, Z 40..64)
- Floor #7D7D86 with `GoldTile` 6×0.2×6 at (0, 201.6, 56), #FFC83D
- Part count: ~60 | Voxel assets: StonePad (1-stud)
- Connections: Plaza at Z 40 (width 32); Walkways.SouthWest at X −16 and Walkways.SouthEast at X 16 (Z 48..56, width 8)
- Key objects: `SpawnLocation` 6×0.2×6 at (0, 201.6, 56), Transparency 1, CanCollide false, Neutral, Duration 0, Orientation (0,0,0), facing −Z
- Character: the arrival tile | Life: the gold tile glints (static); stepping off reveals the portal prompt range ahead

### Plaza  (Workspace.Map.Plaza)
- Position: Vector3(0, 201.25, 16) | Dimensions: 48×0.5×48 (X −24..24, Z −8..40)
- Floor #A39E93 with #847F75 ring | Benches #6E4527 | Pumpkins
- Lighting: 4 LampPosts at (±20, 203, −4) and (±20, 203, 36): PointLight Range 14, Brightness 1, #FFC56B
- Part count: ~120 | Voxel assets: Bench, LampPost, Pumpkin
- Connections: SpawnPad at Z 40; Spine at Z −8 (X −4..4); Walkways.West at X −24 (Z 4..12); Walkways.East courtyard at X 24 (Z −8..36)
- Character: the town square | Life: lamps glow steadily; benches face the portal

### ArenaPortal  (Workspace.Map.ArenaPortal)
- Position: Vector3(0, 201.5, 16) plaza centre | Dimensions: 16×20×4 arch, opening 10 wide × 14 tall, facing +Z
- Arch #7A4FD0 stone steps #5E5E66 | `PortalFace` single Part 10×14×0.5 at (0, 209, 16), Neon #B26CFF, CanCollide false
- Lighting: PointLight in PortalFace, Range 18, Brightness 2, #B26CFF
- Part count: ~160 | Voxel assets: to author PortalArch (1-stud, ≤150)
- Connections: none (it stands on the Plaza)
- Key objects: `PromptAnchor` at (0, 203, 20) with HubStation, Station = "Portal", ActionText "Open Arena Portal" (opens ModePicker)
- Character: a glowing purple arch | Life: `Fx.PortalShimmer` plus a soft hum (Audio key once verified); the prompt opens ModePicker

### Spine  (Workspace.Map.Spine)
- Position: Vector3(0, 201.25, -28) | Dimensions: 8×0.5×40 (X −4..4, Z −48..−8), cobble
- Lighting: 2 LampPosts at (±6, 203, −28)
- Part count: ~40 (in the walkway total below)
- Connections: Plaza at Z −8; LeaderboardRow at Z −48

### LeaderboardRow  (Workspace.Map.LeaderboardRow)
- Position: Vector3(0, 201.25, -60) | Dimensions: 80×0.5×24 (X −40..40, Z −72..−48)
- Slate #2A2A33, title band #D8483A, frames #6E4527, podiums #FFC83D on #7D7D86
- Lighting: a LampPost per board at (x+12, 203, −52)
- Part count: ~230 | Voxel assets: BoardFrame (≤35), Podium (≤25)
- Connections: Spine at Z −48; IndexLibrary at X −40 (Z −72..−48 open edge, 24 wide); Walkways.East courtyard at X 24..40 on Z −48 (abut)
- **Key objects** (x = −24, 0, 24 for TopKills, BestStreak, FastestWin):
  - `Board_<Id>`: Model, tag LeaderboardBoard, attribute Board.
  - `Screen`: single Part 18×16×1 at (x, 213, −68), front +Z.
  - `Podium_<Id>` 8×3×8 at (x, 203, −56).
  - `Plate` single Part 6×1.5×0.5 at (x, 202.5, −51.9).
  - `StatueSlot` 1×1×1 at (x, 205, −56), invisible, tag LeaderboardStatueSlot.
- Character: hall of fame facing the spawn | Life: rows refresh on change; statues spin 360° per 20 s (client); a new #1 swaps the statue with a dust burst

### ClassesHall  (Workspace.Map.ClassesHall)
- Position: Vector3(-60, 201.25, 8) | Dimensions: 40×18×48 (X −80..−40, Z −16..32); walls Y 201..219
- Walls #7D7D86 stone, timber #6E4527, roof #9E3B2C, sign #2F7FD6 | 8 coloured bays (bay colour = class Look torso)
- Lighting: 4 lanterns at (−52/−70, 214, −4/20): PointLight Range 16, Brightness 1.5, #FFC56B
- Part count: ~400 | Voxel assets: ClassesHallShell (≤280), Bay (≤12 ×8)
- Connections: Walkways.West via `Doorway` centred at (−40, 207, 8), 16 wide × 12 tall, east wall
- **Key objects:**
  - `Bays.Bay_<ClassId>` for Classes.Order: Pedestal single Part 4×2×4 at (−74, 202.5, z), z = −12, −6, 0, 6, 12, 18, 24, 30 (6-stud pitch); top 203.5; tag ClassPedestal; ClassId.
  - Each bay has a `Plate` (single Part 4×1.5×0.5 at (−71.9, 202.5, z)) and a `PromptAnchor` at (−70, 203, z) with HubStation, Station = "Classes", ClassId, ActionText "Open Classes".
  - Hall entrance `PromptAnchor` at (−44, 203, 8) with HubStation, Station = "Classes".
- Character: a stone guild hall | Life: mannequins hold their class prop (client bob); the bay prompt opens that class card

### Garden  (Workspace.Map.Garden)  (reserved; later the Quests board and Playtime clock)
- Position: Vector3(-60, 201, -28) | Dimensions: 40×0×24 (X −80..−40, Z −40..−16)
- Flower beds #E8B13A / #C9462C, one bench, an empty sign post
- Part count: ~60 | Connections: open grass to Spine and IndexLibrary
- Life: flowers sway (client); none reactive in v1

### IndexLibrary  (Workspace.Map.IndexLibrary)
- Position: Vector3(-60, 201.25, -56) | Dimensions: 40×14×32 (X −80..−40, Z −72..−40)
- Floor #6E4527, shelves #A8743F, books #C9462C / #4EA3FF / #E8B13A, sign #D9479A
- Lighting: PointLight at (−60, 211, −56), Range 14, Brightness 1.2
- Part count: ~170 | Voxel assets: BoothShell (≤90), Bookshelf (≤25 ×2), Lectern (≤15)
- Connections: LeaderboardRow at X −40 (open east front, Z −72..−48)
- Key objects: `Lectern` at (−52, 202.5, −56); `PromptAnchor` at (−44, 203, −56) with HubStation, Station = "Index"
- Life: book pages flutter (client); the lectern lights when the prompt shows

### ShopStall  (Workspace.Map.ShopStall)
- Position: Vector3(60, 201.25, -14) | Dimensions: 40×14×28 (X 40..80, Z −28..0)
- Floor #A8743F, counter #6E4527, awning #D8483A / #EFE3C8, sign #7A4FD0
- Lighting: PointLight (52, 210, −14), Range 16
- Part count: ~170 | Voxel assets: MarketStall (≤110), GoodsCrate (≤10 ×3)
- Connections: Walkways.East courtyard at X 40 (open front Z −24..−4)
- **Key objects:**
  - `Counter` 3×4×20 at (46, 203.5, −14).
  - `NpcSpot` at (50, 201.5, −14): HubNpcSpot, NpcName "Maple", Role "Shop", TorsoColor #C8642D, LegsColor #6E4527, Facing (−1,0,0).
  - `PromptAnchor` at (44, 203, −14): HubStation, Station = "Shop".
- Life: the shopkeeper waves once per approach within 12 studs (client); the featured sign shows the weekly countdown

### UpgradesStall  (Workspace.Map.UpgradesStall)
- Position: Vector3(60, 201.25, 24) | Dimensions: 40×14×32 (X 40..80, Z 8..40)
- Floor #5E5E66, counter #6E4527, sign #D8483A with gold ingot, forge coals Neon #FF7A2E, anvil #5E5E66
- Lighting: PointLight in `Forge.Coals` (70, 204, 24), Range 14, Brightness 2, #FF7A2E
- Part count: ~170 | Voxel assets: Forge (≤60), Anvil (≤12), MarketStall (reuse)
- Connections: Walkways.East courtyard at X 40 (Z 12..36)
- **Key objects:**
  - `Counter` 3×4×24 at (46, 203.5, 24).
  - `Anvil` on the counter at (46, 205.5, 28).
  - `NpcSpot` at (50, 201.5, 24): "Bram", Role "Upgrades", TorsoColor #5E5E66, LegsColor #3A3029, Facing (−1,0,0).
  - `PromptAnchor` at (44, 203, 24): Station = "Upgrades".
- Life: the coals pulse (client); a purchase plays a spark burst on the anvil

### LockerBooth  (Workspace.Map.LockerBooth)
- Position: Vector3(-56, 201.25, 56) | Dimensions: 32×14×32 (X −72..−40, Z 40..72)
- Floor #6E4527, walls #EFE3C8, sign #F0A020, cape rack #A8743F, mirror #BFE3F0
- Lighting: PointLight (−56, 211, 56), Range 14
- Part count: ~150 | Voxel assets: BoothShell (reuse), CapeRack (≤20), Mirror (≤8)
- Connections: Walkways.SouthWest at X −40 (open east front, Z 48..56 doorway, 8 wide; front opening 16 wide Z 44..60)
- **Key objects:**
  - `Mirror` 6×8×0.5 at (−71.5, 206, 56).
  - `NpcSpot` at (−48, 201.5, 64): "Juniper", Role "Locker", TorsoColor #F0A020, LegsColor #3A3A52, Facing (1,0,0).
  - `PromptAnchor` at (−44, 203, 52): Station = "Locker".
- Life: capes on the rack sway (client); equipping re-dresses you live

### CrateStage  (Workspace.Map.CrateStage)
- Position: Vector3(56, 201.25, 56) | Dimensions: 32×0.5×32 (X 40..72, Z 40..72); plank stage 24×2×12
- Stage #A8743F, sign #1F9E8F, Wood crate #A8743F, Gem crate #3CCB6A, `Beam` Neon #FFE08A
- Lighting: PointLight in each crate display (Gem: #3CCB6A, Range 12; Wood: #FFC56B, Range 10)
- Part count: ~190 | Voxel assets: PlankStage (≤50), CrateWood and CrateGem (0.5 grid, ≤60 each; the Meshy hero crate may replace one at the same size)
- Connections: Walkways.SouthEast at X 40 (open west front, Z 44..60)
- **Key objects:**
  - `Stage` at (58, 202.5, 58), top 203.5.
  - `CrateDisplay_Wood` Model 4×4×4 at (54, 205.5, 60), tag CrateDisplay, CrateId "Wood".
  - `CrateDisplay_Gem` at (62, 205.5, 60), CrateId "Gem".
  - `Beam` 2×30×2 at (58, 219, 60), Transparency 1, CanCollide false.
  - `PromptAnchor` at (44, 203, 52): Station = "Crates".
- Life: gentle sparkle and hum; a Legendary or better roll flashes the Beam for everyone

### TrainingYard  (Workspace.Map.TrainingYard)  (world-only dummies, confirmed)
- Position: Vector3(60, 201.25, -54) | Dimensions: 40×0.5×36 (X 40..80, Z −72..−36)
- Dirt floor #8A5A3B, fence #6E4527, dummies #EFE3C8 with #C9462C target
- Part count: ~110 | Voxel assets: PracticeDummy (0.5 grid, ≤15 ×4), Fence
- Connections: Walkways.East courtyard at X 40 (Z −48..−36, opening 12 wide)
- Key objects: `Dummy_1..4`: Models at (52/68, 201.5, −62/−48), tag TrainingDummy, attribute `TrainingDummy: boolean = true`, Anchored, with a `Humanoid`-free `HitBox` part
- Life: hitting a dummy shows a client-only damage number from the held item (fists = `Config.FistDamage`); no remote, no reward

### Walkways  (Workspace.Map.Walkways)
- `West` 16×0.5×8 at (−32, 201.25, 8) (X −40..−24, Z 4..12).
- `East` courtyard 16×0.5×84 at (32, 201.25, −6) (X 24..40, Z −48..36).
- `SouthWest` 24×0.5×8 at (−28, 201.25, 52) (X −40..−16, Z 48..56).
- `SouthEast` 24×0.5×8 at (28, 201.25, 52) (X 16..40, Z 48..56).
- Spine (above). 10 LampPosts along them (at Z ±0 and every 16 studs).
- Part count: ~120 including Spine | Connections: as listed per zone; every width is at least 8

### Decor  (Workspace.Map.Decor)
- 10 `AutumnTree_<n>` (A/B/C, ≤30 parts) at (−76,−36), (−44,−36), (−76,36), (−44,−44), (76,4), (76,−32), (−20,−44), (20,−44), (−76,68), (76,68).
- 14 Pumpkins, 8 LeafPiles, edge fences.
- Part count: ~380 | Life: leaves fall near trees (pooled client emitters)

### HubWaypoints  (Workspace.Map.HubWaypoints)
- 12 `Waypoint_<n>` Parts 1×1×1, invisible, CanCollide false, tag HubWaypoint, Y 202, at:
  - (0,202,36), (−12,202,24), (12,202,24), (−12,202,0), (12,202,0), (0,202,−20)
  - (−32,202,8), (32,202,−20), (32,202,24), (−28,202,52), (28,202,52), (0,202,−40)
- Part count: 0 visual (12 invisible parts counted in Walkways)

### SpawnLocation
Workspace.Map.SpawnPad.SpawnLocation at Vector3(0, 201.6, 56), Orientation (0,0,0), facing −Z toward the ArenaPortal (z 16) and the boards (z −68). Verify `dot(LookVector, (ArenaPortal.PromptAnchor.Position - spawn.Position).Unit) > 0`.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| HubStation | Part (PromptAnchor + `StationPrompt`) | ArenaPortal 1, ShopStall 1, UpgradesStall 1, LockerBooth 1, CrateStage 1, IndexLibrary 1, ClassesHall 9 (entrance + 8 bays) | 15 | Station: string = Portal / Shop / Upgrades / Locker / Crates / Index / Classes; ClassId: string (bays) | MetaUI opens the panel | world-builder |
| ClassPedestal | Part | ClassesHall | 8 | ClassId: string | mannequin placement | world-builder |
| LeaderboardBoard | Model | LeaderboardRow | 3 | Board: string = TopKills / BestStreak / FastestWin | binding | world-builder |
| LeaderboardStatueSlot | Part | LeaderboardRow | 3 | Board: string | statue pivot | world-builder |
| CrateDisplay | Model | CrateStage | 2 | CrateId: string = Wood / Gem | client bob, reveal | world-builder |
| HubNpcSpot | Part | ShopStall, UpgradesStall, LockerBooth | 3 | NpcName, Role: string; TorsoColor, LegsColor: Color3; Facing: Vector3 | NPC rigs | world-builder |
| TrainingDummy | Model | TrainingYard | 4 | TrainingDummy: boolean = true | client hit pop | world-builder |
| HubWaypoint | Part | HubWaypoints | 12 | none | hub bot wander | world-builder |

## UI Brief
The board's Names are adopted, with the Gem renames. experience-designer builds the static trees; luau-scripter wires by Name only, binding through `WaitForChild(name, 10)` with one warning if a name is missing. All sizing is Scale plus `UISizeConstraint` (buttons 52-80 px, never under 44). No TextBox. `ResetOnSpawn = false`, `IgnoreGuiInset = false`, `ScreenInsets = CoreUISafeInsets`.

- **`HubHud`** (hidden while the `Mode` attribute is set):
  - `Wallet.Gold.Amount`, `Wallet.Gems.Amount`, `Wallet.Gems.AddButton` (→ ShopPanel packs), `Wallet.Level.Text`, `Wallet.Level.XpBar.Fill`.
  - `LeftGrid.{ClassesButton, LockerButton, UpgradesButton, IndexButton}` and `RightColumn.{ShopButton, CratesButton}`, each with `Icon`, `Label`, `Badge`.
  - `GoalChip` (Icon, Text, Bar.Fill).
  - `ClassStrip` (ClassIcon, ClassName, KitSlot1..3).
  - `PlayButton`.
- **`HubPanels`:**
  - `Scrim`, plus `PanelTemplate` (TitleBar: Icon, Title, `WalletPills.Gold`, `WalletPills.Gems`, CloseButton; Body).
  - `ModePicker` (`ModeCard_<ModeId>`, `LeaveQueueButton`).
  - `ClassesPanel` (`ClassCard_<ClassId>` + `BuyButton`).
  - `LockerPanel` (`Tabs.<Slot>Tab`, `ItemGrid`, `ItemCard_<ItemId>`, `SeenByOthers`, `Footer.Hint`, `Footer.AccountLevel`).
  - `UpgradesPanel` (`UpgradeCard_<UpgradeId>` + BuyButton, pips per MaxLevel up to 5).
  - `ShopPanel` (`FeaturedCard`, `PackCard_<PackKey>`, `Footer`).
  - `CratesPanel` (`CrateCard_Wood`, `CrateCard_Gem`, each with `OddsTable`, `OpenButton`, `PityLine`, `RefundLine`, `BlockedNote`).
  - `IndexPanel` (`Pages.<Page>Tab`, `IndexGrid`, `PageReward` with ClaimButton).
- **`Moments`:** `CrateReveal`, `LevelUp`, `RewardToast`, `QueueFound` this cycle; `Countdown`, `Victory` and `Defeated` with MatchHud.
- **`MatchHud`:** the board's section 6 (step S13).

**Scripter wires:**
- Attributes → HubHud.
- Snapshot → panels.
- Odds rows from `Meta.Crates.Rows` (all six rarities, "not in this crate" where 0, plus the pity line). `BlockedNote` shows and `OpenButton` hides when `PaidRandomAllowed == false`.
- One panel open at a time. `GuiService.TouchControlsEnabled = false` while open, restored on close. Esc/B closes.
- Marking a page seen (`Index_MarkSeen`) when its tab opens.
- Board YOU rows: a client-created label inside each `BoardGui`. It shows your season value and rank when in the top 10, else "Play a match to get on the board".
- Statue spin.
- Training-dummy pop in Interact.
- ModePicker on `Queue_Request` and `Lobby_Snapshot`. The legacy `Hud` PLAY and menu run only when `HubPanels` is absent.

## Signature Moments
1. **Big unbox** (Legendary+): CrateReveal (board timeline, 2 s) for the roller; for every hub player, a notice "@name unboxed Crown (Legendary)!" and a 3 s Beam flash. Built by CrateService, MetaUI and world-builder (Beam).
2. **New champion:** the season board refresh finds a new #1; statue swap with a dust burst; the Plate updates. Built by LeaderboardService, MetaUI and world-builder (podium).
3. **Level up:** the RewardToast counts into the wallet, then the LevelUp banner (2 s, Confetti 24), then "+5 Gems". Built by RewardService and MetaUI/Moments.

## Connection Point
- **From:** `ArenaPortal.PromptAnchor` at (0, 203, 20), or `HubHud.PlayButton`.
- **To:** ModePicker → `Queue_Request("Join", modeId)` → `MatchService.Start` pivots to arena slot (slot×900, 100, 1500).
- **Return:** `LeaveMatch` → `SendToLobby` → spawn on the gold tile (`Meta.Hub.SpawnPoint` ± 4, facing −Z) → `CosmeticService.Dress`.
- **Mechanism:** server pivot, one place, no teleport. **Trigger:** queue countdown (existing).

## Script Modifications
**Main:**
- Boot order: Stats → PolicyGate → Receipt → Inventory, Voxel, Combat, Shop → Cosmetic → `MatchService.Init{SendToLobby, ReleaseBot, OnMatchEnded = RewardService.OnMatchEnded}` → Character → Bot → Queue → Lobby → Class → Upgrade → Crate → Store → Index → Leaderboard → HubStatus → `BotService.StartHubBots()` → harnesses.
- `Participant.OnRemoving(RateLimiter.Clear)` and `PolicyGate.Clear`.
- Studio: require MetaHarness after BotHarness (guarded the same way).

**StatsService:** everything in Scripts Detail. Edge cases: Loaded gating; BindToClose saves and releases locks; Wins and Kills leaderstats kept in step.

**MatchService:**
1. PlayerState gains `RealKills`, `RealFinalKills`, `BotKills`; `AddKill` fills them.
2. `SpawnPlayer` replaces the inline NameTag with `CosmeticService.Dress(p, character, teamColor)`, then `LoadoutService.ApplySpawn` when Applies.
3. `Start` calls `LoadoutService.ApplyStart(match)` after `mode.Start`.
4. `End` sets `EndedAt` and pcall-wraps `onMatchEnded`, warning `[Meta] reward error`.
5. The default death notice uses `CosmeticService.KillLine`.

Names NameTag and NameLabel are unchanged.

**BedWars:** kill notices use `KillLine` (with " FINAL KILL!" kept).

**LobbyService:**
1. Wait for `Workspace.Map`. If it is absent, warn and run `buildFallbackLobby` (today's code).
2. `SpawnCFrame` uses `Meta.Hub`.
3. Apply the Lighting preset.
4. `SendToLobby` ends with `Dress`.
5. Spawn HubNpcSpot rigs via `BotService.CloneRig()`.
6. The scoreboard lines gain Level and Gold (the HubGold value).

`RESET_ATTRIBUTES` is unchanged.

**BotService:**
1. `CloneRig()`.
2. `StartHubBots()`: a loop every 5 s keeps `HubBots.Count` hub bots when Enabled (and `InStudio` or a harness override) and `MaxBotsPerServer − ActiveCount() > KeepFreeForFill`.
   - Each is `Acquire(1, "Hub")`, flagged `bot.HubIdle = true`, spawned via `CharacterService.Spawn` at a random waypoint, and dressed with `DressBotLook`.
3. `Acquire` releases hub bots first when there is not enough capacity.
4. `tickBot`: when `bot.HubIdle`, run `Brains.Hub.Tick` and skip the orphan release.
5. `SetHubBotsOverride(n?)` is Studio only.

Hub bots die by void like any bot (OnDied → HandleDeath false → Release); the loop replaces them after `RespawnSeconds`. `harness reset` releases them.

**Interact:** if the hovered model has `TrainingDummy == true` and is within AttackReach, primary click plays a local hit pop. It fires no remote.

**Hud / ClientMain:**
- `Hud.OpenGameMenu()`. The legacy menu only when `HubPanels` is missing.
- ClientMain inits Meta and MetaUI and combines modal state.

**BotHarness:**
- `Extend({checkIds, checks, handlers})`.
- `start{meta}` → `Data.Meta`.
- `reset` also releases hub bots and keeps the `Check_*` attributes (B2 fix).

**Config / Net:** one line; +12 names.

**Unchanged:** Kit, InventoryService, ShopService, QueueService, CombatService, VoxelService, CharacterService, the other Modes, the other Bots modules.

## Progression Arc
- **Hub:** LV 1 Brawler → a Wood Crate in about 5 matches → Builder on day 2 → Forager at LV 10 → Knight and Medic around week 1 → Index pages and season boards.
- **Duels / TNT Run / Spleef / Murder Mystery:** fixed kits, short matches. Duels feeds the Fastest Win board.
- **Sky Wars:** classes and upgrades apply, 1.25x.
- **Bed Wars:** classes and upgrades apply, 1.5x for the longest matches.

The escalation is from fixed-kit skill modes to long kit-driven team modes.

## Build Order
The three tracks run in parallel, with exclusive ownership:

| Owner | Owns |
|---|---|
| world-builder | `Workspace.Map.*`, removal of Baseplate and the default SpawnLocation, `ServerStorage.Cosmetics.*`, `games/voxelwars/world/*.luau`, `shared-assets/voxel/{src,models,renders}/voxelwars/*` (not Lighting: LobbyService owns it from Config) |
| experience-designer (build) | `StarterGui.HubHud`, `HubPanels`, `Moments`, `MatchHud` (+ visual-only `UIAnimations` LocalScripts), `ReplicatedStorage.Assets.Fx`, `games/voxelwars/ui/*`, `art/*`, `content/assets.json` (must list the existing 507777826 walk id under verified) |
| luau-scripter | every other script, `ReplicatedStorage.Shared.*`, Remotes, StarterPlayerScripts, `ServerStorage.VoxelTest.*` |

**world-builder:**
1. Author the voxel generators per zone (from `concepts/hubConcepts.mjs`), plus 5 Head and 6 Cape cosmetic models (union, ≤2 parts, Handle + AttachOffset).
2. Replay chunks: HubIsland → SpawnPad → Plaza → Walkways and Spine → ArenaPortal → LeaderboardRow → ClassesHall → IndexLibrary → Garden → ShopStall → UpgradesStall → LockerBooth → CrateStage → TrainingYard → HubWaypoints → Decor. Then the removals.
3. Prompts, tags and attributes.
4. Report part counts per zone.

**experience-designer:**
1. HubHud, HubPanels and Moments, exactly to the Names above.
2. Fx templates.
3. Icons uploaded and verified, with the id list handed to the scripter for `Meta.Icons`.
4. Audio ids picked and verified.
5. MatchHud last.

**luau-scripter:**
1. S1: MetaConfig, Progression, the Config line, Net, RateLimiter.
2. S2: StatsService v2. A play session must show `ProfileLoaded` true.
3. S3: PolicyGate, ReceiptService.
4. S4: MatchService changes, RewardService, Main. **Regression gate:** bots walkthrough C01-C19 still 19/0.
5. S5: LoadoutService, `BotService.CloneRig`, ClassService, UpgradeService.
6. S6: CosmeticService plus its call sites.
7. S7: CrateService, StoreService, IndexService.
8. S8: LeaderboardService.
9. S9: HubStatusService.
10. S10: LobbyService (hub binding, lighting, NPCs, fallback); hub bots (BotService, Brains.Hub).
11. S11: client Meta and MetaUI, Hud and ClientMain, Interact dummy pop.
12. S12: MetaHarness and the BotHarness changes.
13. S13: MatchHud wiring (Hotbar into `MatchHud.Hotbar`, InfoPanel from Hud_Scoreboard, KillFeed from Hud_Notice, Hearts and ArmorRow, Countdown/Victory Moments). It may slip to the next cycle without blocking the hub.
14. Hand-off: list the 10 new C→S handlers plus `ReceiptService.Process` for the hand-audit (#21). `script_grep ProcessReceipt` must show exactly one assignment.

Integration (Game Master): mirror → gate → luau-reviewer → ui-designer → roblox-playtester → computer-player (both walkthroughs) → experience-designer `look`.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| HubIsland | 170 | world-builder |
| SpawnPad | 60 | world-builder |
| Plaza | 120 | world-builder |
| ArenaPortal | 160 | world-builder |
| Walkways + Spine + Waypoints | 120 | world-builder |
| LeaderboardRow | 230 | world-builder |
| ClassesHall | 400 | world-builder, 8 bays |
| ShopStall | 170 | world-builder |
| UpgradesStall | 170 | world-builder |
| LockerBooth | 150 | world-builder |
| CrateStage | 190 | world-builder |
| IndexLibrary | 170 | world-builder |
| TrainingYard | 110 | world-builder |
| Garden | 60 | world-builder |
| Decor | 380 | world-builder |
| Mannequins (runtime) | 136 | 8 × (16 + ClassProp) |
| Hub NPCs (runtime) | 48 | 3 × 16 |
| Statues (runtime) | 75 | 3 × ~25 |
| Worn cosmetics (runtime) | 64 | 16 players × ≤4 |
| Bots (runtime, existing; hub bots included) | 272 | MaxBotsPerServer 16 × 17 |
Total 3,255 of 5,000. Reserve 1,745.
- Static hub: 2,660. Before this cycle: 2 static parts (both removed).
- `ServerStorage.Cosmetics` (~22) is outside Workspace.
- Arena voxels are per-match and measured by roblox-playtester Test 7.

## PLAY-TEST WALKTHROUGH
Goal: prove the meta layer server-side in one solo session without breaking the bots layer:
- v2 profile and migration; reward math and bot exclusion.
- Upgrade, class and loadout at spawn, and the Duels exclusion.
- Crates (odds, pity, PolicyService fail closed); Locker visibility; receipt idempotency.
- Boards and statues; Index pages; hub structure and UI; remote fuzz; op merge and lock; hub bots.

Proof: `ServerStorage.VoxelTest` attribute `ChecksPassed` expected 39 (`ChecksFailed` 0) within 5 s of the last step. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ChecksPassed")`. It is written by BotHarness `recount` over C01-C19, C128 and C129 plus MetaHarness C20-C37. Revision 3's amendment below adds C38, which makes it 40.

Controls:
- `H(cmd, args)` = `execute_luau` (Server) `return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(cmd, args)`.
- `C(...)` = `execute_luau` (Client) firing `game.ReplicatedStorage.Remotes.<Name>:FireServer(...)`, the exact MetaUI path; report it as a transport.
- Prompts: `StationPrompt:InputHoldBegin()` then `InputHoldEnd()` (Client), the same as E.
- Movement: `character_navigation`. UI: `scripts/ClientUiQuery.luau` and `user_mouse_input` on GUI paths.

Hazards per zone:
- `Workspace.Map`: the island edge (respawn on the pad; not expected).
- Arenas: as in the bots document (dying is expected in its steps 3, 4, 10, 11).

Steps (`start_stop_play is_start: true`):
1-17. **Bots walkthrough steps 1-17 (15b and 15c included), verbatim from architecture.md (C01-C19, C128 and C129).**
   - The spawn is now `Workspace.Map.SpawnPad.SpawnLocation`.
   - Harness matches without `meta` get no loadout and no rewards.
   - Hub bots are off in Studio, so C18 and C19 are unchanged.
18. `H("metaPing")` → `{profileLoaded = true, schema = 2}`. Then `H("metaGrant", {reset = true})`. Check **C20:** attributes `ProfileLoaded = true`, `EquippedClass = "Brawler"`, `HubGold = 0`, `Gems = 0`, `AccountLevel = 1`; `GoalText = "Play your first match"`; leaderstats Wins and Kills present; no Player attribute `Gold` set by the meta layer.
19. Check **C21:** `_TestMigrate`:
   - `{SchemaVersion=1, Wins=7, Kills=42}` → Wins 7, Kills 42, HubGold 0, Gems 0, Owned Brawler, Equipped.Class Brawler, Banked 1, Season block present, SchemaVersion 2.
   - The v0 record `{Wins=1, Kills=2}` → the same shape.
   - `{SchemaVersion=1, Wins="x", HubGold=-5}` → Wins 0, HubGold 0.
   - `Equipped.Cape = "Cape_Nope"` → "".
20. Check **C22:** `RewardService.Compute`, goldRushLevel 0, gold / xp:
   - Practice Duels win, 1 bot kill, banked 1 → 201 / 54.
   - The same with banked 0 → 51 / 54.
   - The same with botGold 580 → 20 / 54.
   - Quit → 0 / 0.
   - SkyWars counted win, realKills 2, realFinal 1, botKills 1 → 196 / 203.
   - BedWars real loss, banked 1 → 37 / 45.
   - matchSeconds 10 → 0 / 0.
   - Practice TNTRun loss → 25 / 30.
   - Plus the Gold Rush case: practice Duels win, banked 0, goldRushLevel 2 → floor(68 × 0.75 × 1.10) = 56 gold.
21. **Practice reward:**
   - `H("start", {mode="Duels", bots=1, brains="idle", meta=true})`; wait 4 s.
   - Approach as in bots step 2; client fires Combat_Attack 8 times, 0.6 s apart.
   - Wait EndScreenTime + 2 s.
   - **C23:** the player's Reward `result.gold` equals `Compute(start snapshot)` (expected 201), and `HubGold` rose by exactly that. `Daily.BotGold` rose by the bot part; Banked is 0. No ProfileOps event names a non-Player. No bot Identity has `HubGold`, `Gems` or `AccountLevel`.
22. **Upgrades:**
   - `H("metaGrant", {gold=20000, gems=1000})`.
   - Client, 0.5 s apart: `Upgrade_Buy("StartBlocks")`, `("StartIron")`, `("Nope")`, `(12345)`.
   - **C24:** StartBlocks 1, StartIron 1; HubGold −1,100; exactly 2 upgrade ProfileOps.
23. **Classes:**
   - Client: `Class_Unlock("Builder")`, `Class_Equip("Builder")`, `Class_Equip("Tank")`, `Class_Unlock("Forager")` (LV 1 → refused, code "level").
   - `H("start", {mode="BedWars", bots=1, brains="idle", meta=true})`; wait 3 s.
   - **C25:** Owned Builder; HubGold −1,000; EquippedClass "Builder"; Forager not owned. Inventory has Wool 24 and WoodSword 1; the `Iron` attribute is 4.
   - `H("stop", {})`.
24. **Duels exclusion:**
   - `H("start", {mode="Duels", bots=1, brains="idle", meta=true})`; wait 3 s.
   - **C26:** inventory exactly IronSword 1 and GoldenApple 3; MaxHealth 100; WalkSpeed 16.
   - `H("stop", {})`.
25. **Wood crates:**
   - Client: `Crate_Open("Wood")` 5 times, 1 s apart.
   - **C27:** 5 Roll results. HubGold change = −1,250 + the sum of refunds. Owned gained the non-duplicates. `Pity.Wood` equals the recount from the roll list. Every item's row lists Wood at the rolled rarity. `Badge_Crates` was recomputed.
26. Check **C28:**
   - 20,000 seeded rolls per crate (`Random.new(7)`, ignorePity): every rarity within ±1.0 percentage point of Config.
   - Always-Common rng stub: Wood at pity 39 → ≥ Epic and pity 0; Gem at 49 → ≥ Legendary.
27. **Policy:**
   - `H("metaPolicy", {paidRandom=false})`; client `Crate_Open("Gem")`.
   - Then `H("metaPolicy", {paidRandom=true})`; client `Crate_Open("Gem")`.
   - **C29:** the first gives Error "policy", Gems unchanged and `PaidRandomAllowed = false`. The second gives Gems −100 (+ refund) and one Roll with crateId "Gem".
28. **Locker:**
   - `H("metaGrant", {cosmetics={"Cape_Red","Title_Rookie"}})`.
   - Client: `Locker_Equip("Cape","Cape_Red")`, `("Title","Title_Rookie")`, `("Title","Title_Completionist")`, `("Cape","Title_Rookie")`.
   - **C30:** `Cos_Cape = "Cape_Red"`, `Cos_Title = "Title_Rookie"`; a `Cosmetic_Cape` child exists; `Head.NameTag.TitleLabel.Text == "Rookie"`; the last two calls changed nothing.
29. Check **C31:** `ReceiptService._TestProcess({PlayerId=<userId>, ProductId=1, PurchaseId="TEST-<os.time>"}, {Gems=100})` twice. Both return PurchaseGranted; Gems +100 once; the ledger has the id.
30. Check **C32:**
   - 3 `BoardGui`s, each with `Rows.Row1..Row10` and a Header containing "Season".
   - Each podium has a `Statue` with a `UserId` attribute (0 fallback allowed without ODS).
   - `DebugState` refreshed or `nodatastore`; no "[Leaderboard]" error lines.
31. **Index:**
   - `H("metaGrant", {cosmetics={"Head_PumpkinHat","Head_Beanie","Head_KnightHelm"}})`.
   - Client: `Index_MarkSeen("Head")`, `Index_Claim("Head",1)`, `Index_Claim("Head",1)`, `Index_Claim("Head",2)`.
   - **C33:** `IndexClaimed.Head = 1`; Gems +10 once; `Badge_Index` counts no Head ids.
32. **Hub and UI:**
   - `character_navigation` to `Workspace.Map.ShopStall.PromptAnchor`; trigger its StationPrompt (Client).
   - ClientUiQuery: `PlayerGui.HubPanels.ShopPanel` visible; click its `TitleBar.CloseButton`.
   - Also click `PlayerGui.HubHud.PlayButton` and expect `HubPanels.ModePicker` visible, then close it.
   - `screen_capture` from the spawn (retry once).
   - Check **C34:**
     - All 16 `Workspace.Map` zone children exist.
     - SpawnLocation within 1 stud of (0, 201.6, 56), facing the portal (dot > 0).
     - Tags: HubStation 15, ClassPedestal 8, LeaderboardBoard 3, LeaderboardStatueSlot 3, CrateDisplay 2, HubNpcSpot 3, TrainingDummy 4, HubWaypoint 12.
     - All 8 `Mannequin_<ClassId>` exist.
     - BaseParts under Map ≤ 2,660 + 5%.
     - No `Workspace.Baseplate`.
33. **Fuzz:**
   - Client: each of the 10 new C→S remotes with `nil`, `0/0`, `math.huge`, `{}`, `string.rep("x",1000)`, `true`, and a valid id with a junk second argument.
   - **C35:** no ProfileOps during the burst; no new server errors; the player is present.
34. Check **C36:** `_TestMerge`:
   - `{HubGold=50, Owned A}` + `{Add 30, Own B}` → 80, owns A and B.
   - A fresh foreign lock → "locked", no write. A stale lock → claimed.
   - Add −999 on 10 → 0.
   - A repeated receipt id leaves the ledger unchanged.
   - A Season op with an older SeasonId is dropped. A newer one resets the block, then applies.
35. **Hub bots:**
   - `H("hubBots", {count=2})`; wait 8 s.
   - **C37:**
     - Exactly 2 bots with `HubIdle` in `Workspace.VoxelBots`, named "[BOT] …".
     - Neither is in a match. Each moved ≥ 4 studs in the 8 s.
     - `#Players:GetPlayers() == 1`; the lobby "Online" count is unchanged.
     - Then `H("start", {mode="Duels", bots=1, brains="idle"})` succeeds, with ActiveCount ≤ MaxBotsPerServer.
   - `H("stop", {})`, then `H("hubBots", {count=0})`.
36. `H("reset")`, then `H("check", {id="C19"})`: expect pass.
37. Read the proof: `ChecksPassed` = 39 (40 with revision 3's C38), `ChecksFailed` = 0. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

Abort if:
- `HarnessCall` is missing, or `metaPing` returns `ok=false`.
- The output shows `[Meta] reward error`, `[Bots] brain error Hub`, or a second ProcessReceipt.
- `Workspace.Map` is missing (LobbyService fallback warning): the world track did not land. Run C20-C33, C35-C37, and file C34 as blocked on world-builder.
- `PlayerGui.HubPanels` is missing: skip the UI half of step 32.

C23, C25 and C37 may be retried once on timing.

## Risk Areas
- **[HIGH] Cross-server double spend.** Session lock plus Loaded gating (C36). The reviewer confirms every spend handler checks IsLoaded.
- **[HIGH] Receipts.** One ProcessReceipt; grant and ledger in one UpdateAsync (C31).
- **[HIGH] Paid random.** PolicyGate is checked on the server inside Crate_Open (C29). There is no Gems→Gold path: Gem refunds are in Gems and Index rewards are in Gems, so the Wood Crate stays free-currency.
- **[HIGH] Hand-audit of 10 new handlers (#21).** The reviewer walks every Data Flow row.
- **[HIGH] Attribute collision.** The meta layer never writes the attributes `Gold` or `Emerald`; the reviewer greps.
- **[MEDIUM] Gems rename vs Aiden's word "Emeralds".** Recorded as my decision with the reason. Reverting is two Config strings.
- **[MEDIUM] DataStore and ODS budgets.** 60 s autosave; season ODS writes only on change; 3 reads per 120 s; budgets checked. The E4 `pcall(` sits beside every write.
- **[MEDIUM] Seasonal boards start empty each season.** Intended (fresh competition). Lifetime totals stay in the profile.
- **[MEDIUM] Hub bots take bot capacity.** `KeepFreeForFill` 6, evicted first, off in Studio by default (C37). Honesty: the [BOT] label, not counted as online.
- **[MEDIUM] Name drift between tracks.** The Tags table and UI Names are the contract; WaitForChild plus warnings; C34.
- **[MEDIUM] Statue, mannequin and NPC yields.** pcall, task.spawn, stone fallback.
- **[MEDIUM] Shared Lighting in arenas.** The preset is a Config row; a per-zone client switch goes to next_planned if wanted.
- **[MEDIUM] Bounded pay-for-advantage.** Caps above; Duels stays fixed (C26).
- **[MEDIUM] Originality RISK.** Aiden's call; no echo of the reference metadata.
- **[LOW] content-lint.** No `ProductId = 0` (C1); assets.json must list existing ids (C3).
- **[LOW] Reward lost when a player leaves the game after elimination but before End.** Accepted.

## Mobile Checklist
- [x] Every action has a touch path: tappable prompts plus HubHud buttons; touch controls are hidden while a panel is open.
- [x] UI is Scale-based with a 52 px minimum; the board's clearances apply (top 58 px, bottom-right 180×180 kept clear).
- [x] Parts under budget: 3,255 of 5,000.

## WAITING ON AIDEN
- { "gate": "pricing", "ask": "Every price, odds row, refund, pack size and currency reward in MetaConfig is a flagged placeholder: set the Robux prices for the four Gem packs (80 / 250 / 550 / 1,200 Gems; create the developer products) and confirm or change the Gold/Gem prices, crate odds and refunds.", "since": "2026-10-29" }
- { "gate": "questionnaire", "ask": "Declare paid random items (the Gem Crate: Gems are sold for Robux; odds shown, PolicyService fail-closed) alongside the open PvP entry (id 1).", "since": "2026-10-29" }
- { "gate": "studio_ui", "ask": "Turn on Studio API access (Game Settings > Security) so profile v2 persistence, the session lock and the seasonal OrderedDataStore boards can be tested for real.", "since": "2026-10-29" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place after the hub build (Workspace.Map, ServerStorage.Cosmetics, four ScreenGuis, 19 new scripts).", "since": "2026-10-29" }

Not gates, but decisions for Aiden to confirm or veto, carried by the Game Master:
- Premium currency renamed **Gems**, with the **Gem Crate**.
- The class list (Archer, Bomber and Frostbite deferred).
- 30-day seasonal boards, with Fastest Win as Duels.
- Golden-hour versus bright-noon lighting.
- 2 hub bots.
- Originality RISK.

Open and unchanged: id 1 (questionnaire, PvP) and id 3 (two-client test). Board approval and each Meshy spend stay under the plan's existing gates.

ARCHITECTURE COMPLETE

Sources:
- [Roblox omni-search: skywars bedwars minigames](https://apis.roblox.com/search-api/omni-search?searchQuery=skywars%20bedwars%20minigames&sessionId=1&pageType=all)
- [BedWars game page](https://web.roblox.com/games/6872265039)
- [BedWars (TV Tropes)](https://tvtropes.org/pmwiki/pmwiki.php/VideoGame/BedWars)
- [Bloxodes BedWars wiki](https://bloxodes.com/wiki/bedwars)

---

# VOXELWARS HUB — Architecture Document
Cycle: voxelwars v1, feature design 2 (revision 3 amendment: pixel block textures) | Studio: not provided (state.json names 0024ab07-4008-44ca-a220-45f76f21806c, place "VoxelWars", placeId 102398406188704; I make no Studio calls) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-hub.md (Game Master writes it)
Architecture: T-Interactive/games/voxelwars/architecture.md (bots), plus my revision 2 hub document from earlier in this run. **File this amendment directly after revision 2, in the same file.** Every revision-2 section not named below is unchanged and still in force. | Task: TYPE B — the hub (lobby) expansion and the meta systems, with Aiden's 2026-10-29 change folded in: Minecraft-style 16×16 pixel textures on every ground and building block, in the hub and in the arenas.
Task type: B | Genre: Hypixel-style voxel minigame network (Aiden's choice). Kits: T-Interactive/kits/README.md. Content label target: Minimal (PvP violence already flagged; audience 16+).
HOOK: Six voxel minigames that always start (honest [BOT]s fill empty seats), and every match pays Gold and XP into an autumn island hub where you unlock classes, open crates and fight for a statue on the leaderboard podium.
ORIGINALITY CHECK: RISK
Originality source: carried from revision 2 (online, apis.roblox.com omni-search 2026-10-29). Textures change the look, not the loop, metadata or place structure, so the verdict stands. Minecraft-style pixel art is the genre's convention. All 21 textures are our own art.
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 3255 (hard limit 5000; actual before this cycle 2)

## Decisions
1. **One MaterialVariant per block type**, in `MaterialService`, named `VW_<BlockId>`. Each variant is set as follows:
   - `BaseMaterial` = that block's existing `Blocks[id].Material`, so friction, density and footstep sound are unchanged and Snow and Sand behave as today.
   - `ColorMap` = the uploaded PNG.
   - `StudsPerTile = Config.BLOCK` (3), so one 16×16 tile covers exactly one block face.
   - `MaterialPattern = Regular`. Organic would scramble the pixel grid.
   - Every block part's `Color` becomes the **tint**. The texture is multiplied by Color, so each block's `Tint` defaults to white `#FFFFFF`.
   - Wool and Bed keep team tinting: their PNGs are drawn light and near-grayscale, and `o.Color` (team colour) tints them exactly as today.
2. **Top vs side faces.**
   - **Grass:** the variant carries the **side** art (dirt with a green fringe), and one `Texture` instance (Face Top, `GrassTop` art) sits on the top face.
     - Cost: **0 BaseParts**, plus 1 Texture instance per Grass block.
     - Grass appears only as the surface layer of islands (`Kit.Island` layer 0). So it is roughly 700-1,000 Textures in the largest arena and 1 on the hub grass slab.
     - The alternative, 6 Textures per block, is about 6× the instances for no visible gain, because the bottom and inner faces are never seen. Rejected.
     - The overlay sits behind `Meta.Textures.GrassTopOverlay = true`. If roblox-playtester Test 7 shows a frame-time or memory problem in a full Bed Wars match, the fallback is `false`, which renders grass as side art on every face.
   - **Log:** bark on all faces in v1. Log ends are only visible under tree canopies.
     - `TopFace = "LogTop"` uses the same mechanism and is a one-row change later: next_planned.
   - **Glass and Barrier:** no variant.
     - Glass stays `Enum.Material.Glass`. A MaterialVariant ColorMap ignores alpha, so a framed see-through glass texture is not possible this way. next_planned: a pane-frame Texture overlay if Aiden wants the look.
     - Barrier is invisible.
3. **Hub world.** Every hub part whose palette key is a **ground or building block** gets the matching variant through the mapping table below.
   - Signs, Neon lights, the portal face, board screens and plates, prompt anchors, props under 6 studs, cosmetics, mannequins and NPCs stay SmoothPlastic.
   - This overrides voxel README rule 6 ("no textures on voxel faces") **for VoxelWars only**, by Aiden's 2026-10-29 decision. Record it in decisions.md.
   - Hub boxes are on the 8-stud grid while tiles repeat every 3 studs, so a partial tile can show at a merged-box edge. experience-designer `look` judges the seams from play screenshots. If a seam reads badly, world-builder rounds that box to a multiple of 3 where gameplay dimensions allow.
4. **Graceful absence.**
   - `VoxelService.Init` resolves each `Variant` once: `MaterialService:FindFirstChild(name)`, which must be a MaterialVariant with a non-empty ColorMap.
   - Missing ones are cached as absent and logged once as `[Voxel] texture variant missing <name>`.
   - Such blocks render exactly as today (Material plus `Color`), so the code, world and texture tracks can land in any order.
5. **Texture size.** 512 px nearest-upscaled PNGs, as specified, so Roblox's bilinear filtering keeps hard pixel edges.
   - Cost: 21 × 512² RGBA is about 21 MB of texture memory before mip and compression.
   - **MEDIUM risk on low-end phones.** roblox-playtester measures memory with all variants loaded. If it is high, experience-designer re-exports at 256 px (about a quarter of the memory) as a pure asset swap.

## Texture set
21 PNGs: 20 variants plus 1 face texture. All are drawn by experience-designer in `T-Interactive/games/voxelwars/art/textures/`.

| Asset | Block(s) | BaseMaterial (= Blocks.Material) | Tint rule |
|---|---|---|---|
| VW_Wool | Wool | Fabric | light grayscale art; team colour tints |
| VW_Clay | Clay | Slate | white |
| VW_Wood | Wood (Oak Planks) | WoodPlanks | white |
| VW_EndStone | EndStone | Limestone | white |
| VW_Obsidian | Obsidian | Basalt | white |
| VW_Cobble | Cobble | Cobblestone | white |
| VW_Grass (side) + GrassTop (Texture) | Grass | Grass | white; the top art can be tinted per palette (hub autumn green) |
| VW_Dirt | Dirt | Ground | white |
| VW_Stone | Stone | Slate | white |
| VW_Sand | Sand | Sand | white |
| VW_Gravel | Gravel | Pebble | white |
| VW_Snow | Snow | Snow | white |
| VW_Planks | Planks (Spruce) | WoodPlanks | white |
| VW_Brick | Brick | Brick | white |
| VW_Quartz | Quartz | Marble | white |
| VW_Leaves | Leaves | Grass | light grayscale; hub autumn tints #E07A2E / #C9462C / #E8B13A; arenas #3C782E |
| VW_Log | Log | Wood | white |
| VW_Bed | Bed | Fabric | light; red tint (`def.Color`) |
| VW_Chest | Chest | WoodPlanks | white |
| VW_Bedrock | Bedrock | Slate | white |

Two consequences of the BaseMaterial rule:
- Clay, Stone and Bedrock share Slate, and Wood, Planks and Chest share WoodPlanks. That is allowed: variants are told apart by name.
- Leaves keep `Transparency = 0.1`.

## Config (new rows)
- `Blocks.<id>.Variant: string?` ("VW_<id>"), `Blocks.<id>.TopFace: string?` (Grass only: "GrassTop"), and `Blocks.<id>.Tint: Color3?` (default white when Variant is set).
  - These go in `ReplicatedStorage.Shared.Blocks`.
  - The existing `Color` stays as the untextured fallback.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Meta.Textures.Enabled | boolean | true | VoxelService, world-builder chunk | master switch; false = today's look |
| Meta.Textures.GrassTopOverlay | boolean | true | VoxelService | the per-block top Texture; perf fallback |
| Meta.Textures.StudsPerTile | number | 3 (= Config.BLOCK) | the materials chunk, check C38 | one tile per block face |
| Meta.Textures.FacesFolder | string | "BlockFaces" | VoxelService | `ReplicatedStorage.Assets.BlockFaces` |
| Meta.Textures.HubPalette | rows | the table below | world-builder chunk, C38 | which hub parts are textured |

**`Meta.Textures.HubPalette`** (palette hex → block id + tint):

| Palette | Block | Tint |
|---|---|---|
| Grass #7FA34A | Grass (with TopFace) | top tint #B8D27A |
| Dirt #8A5A3B | Dirt | white |
| Stone #7D7D86 | Stone | white |
| Dark stone #5E5E66 | Cobble | #A0A0A8 |
| Cobble #A39E93 | Cobble | white |
| Trim #847F75 | Cobble | #C8C8C8 |
| Planks #A8743F | Wood | white |
| Dark wood #6E4527 | Planks | white |
| Cream #EFE3C8 | Quartz | white |
| Tree trunks | Log | white |
| Canopies | Leaves | autumn tints above |

Roofs (#9E3B2C) and all accent, sign and Neon keys stay SmoothPlastic.

## Script Modifications (additions to revision 2)
**Blocks (ModuleScript) — ReplicatedStorage.Shared.Blocks**
- CURRENTLY: `{Id, Name, Color, Material, Hardness, Tool, Transparency, Unbreakable, Drop}`.
- CHANGE:
  - `BlockDef` gains `Variant: string?`, `TopFace: string?` and `Tint: Color3?`.
  - Every row in the texture-set table gets `Variant = "VW_<id>"`; Grass also gets `TopFace = "GrassTop"`.
  - Glass and Barrier get no Variant.
- READS: none.
- EDGE CASES: Items.luau builds block items from Blocks. Item Color stays `Color`, the untextured value, so hotbar swatches are unchanged.

**VoxelService (ModuleScript) — ServerScriptService.Server.Services.VoxelService**
- CURRENTLY: `SetBlock` makes one 3-stud Part with `Color = o.Color or def.Color` and `Material = def.Material`.
- CHANGE:
  1. `Init` builds `_variantOk: {[string]: boolean}` and `_faceTemplates: {[string]: Texture}` once, from `MaterialService` and `ReplicatedStorage.Assets.BlockFaces`, when `Meta.Textures.Enabled`. Missing entries warn once.
  2. In `SetBlock`, when `def.Variant` and `_variantOk[def.Variant]` are both set:
     - Set `part.MaterialVariant = def.Variant`.
     - Set `part.Color = o.Color or def.Tint or WHITE`.
     - If `def.TopFace`, `GrassTopOverlay` and the template exist: clone the template (`Face = Top`), name it `TopFace`, and parent it to the part before the part is parented.
     - Otherwise, today's two lines exactly.
  3. `Remove` is unchanged: destroying the part destroys its Texture.
- READS: Meta.Textures.*
- EDGE CASES:
  - Team Wool and Bed keep `o.Color`, which now acts as a tint.
  - Breaking-progress visuals, if any read `part.Color`, get the tint value; nothing in the mirror reads it back.
- INTERACTION: the arena builders (`Match.SetBlock`, `Match.Fill`, `Kit.*`) all route through `VoxelService.SetBlock`, so **every mode is textured with no Mode edits**.

**MetaHarness:** add check C38 (below) and `C38` to its `checkIds`.

**Unchanged:** Items, the Modes, Kit, and the bots code.

## World Layout (amendment)
- **Hub texturing.** world-builder's replay chunks apply the HubPalette table to every part whose palette key is listed:
  - `Material = Blocks[block].Material`.
  - `MaterialVariant = Blocks[block].Variant`.
  - `Color = row tint`.
  - The single `HubIsland.GrassTop` slab also gets one `Texture` cloned from `ReplicatedStorage.Assets.BlockFaces.GrassTop`, with Face Top and tint `Color3 = #B8D27A`.
  - Each textured part carries the attribute `BlockType: string = <block id>`, which C38 reads.
- **New tag:** none. The `BlockType` attribute is the hook.
- **Part counts:** unchanged. A variant is a property, and a Texture is not a BasePart.
- **Instance cost added:** hub ≈ 1 Texture. Arenas ≈ 1 Texture per Grass block, at most about 1,000 per arena (measured in roblox-playtester Test 7).

## Build Order (amendment, with owners)
The steps join the parallel tracks of revision 2. Nothing blocks on them, because of graceful absence.

| Step | Owner | Work |
|---|---|---|
| T1 | experience-designer | Draw the 21 PNGs: 16×16 originals plus 512 px nearest-upscaled exports, in `T-Interactive/games/voxelwars/art/textures/`. Add `art/textures/manifest.json`: `{asset, block, baseMaterial, role: "variant"|"face", file}`. Wool, Bed and Leaves are drawn light and grayscale for tinting. |
| T2 | Game Master | `upload_image` each PNG. Record the ids in `art/uploaded.json` and add each to `content/assets.json` `verified` (content-lint C3). Preload-check each with `ContentProvider:PreloadAsync`. |
| T3 | experience-designer | Write the replay chunk `art/textures/apply-materials.luau` and run it with `execute_luau` (Edit). It is idempotent: create or update `MaterialService.VW_<id>` (BaseMaterial, ColorMap, StudsPerTile 3, MaterialPattern Regular) and `ReplicatedStorage.Assets.BlockFaces.GrassTop` (Texture, Face Top, StudsPerTileU/V 3). It returns a count. These are instances, not scripts, so there is no ownership overlap with luau-scripter. |
| T4 | luau-scripter | `Blocks` fields, `VoxelService` Init and SetBlock changes, `Meta.Textures` rows, MetaHarness C38. Order: after S1 in revision 2's scripter track. |
| T5 | world-builder | Apply HubPalette variants, tints and the `BlockType` attributes in the hub replay chunks. The material names can be set before T3 lands; parts render their base material until then. |
| T6 | Game Master / roblox-playtester | Run C38. Test 7 adds texture memory (Stats `GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)`) and the instance count during one Bed Wars match with GrassTopOverlay on. The experience-designer `look` pass judges seams and pixel crispness from screenshots. |

## PLAY-TEST WALKTHROUGH (amendment)
Proof changes to `ChecksPassed` expected **40** (`ChecksFailed` 0): revision 2's 39 (C01-C19, C128, C129 and C20-C37) plus C38, read the same way.

Insert as **step 36a**, before revision 2's step 36 (`reset`):
- `H("start", {mode="BedWars", bots=1, brains="idle"})`; wait 3 s; `H("check", {id="C38"})`; then `H("stop", {})`.
- **C38**, all must hold:
  1. Every `Blocks` row with a `Variant` resolves `MaterialService:FindFirstChild(Variant)`, and that is a `MaterialVariant` with `ColorMap ~= ""`, `BaseMaterial == def.Material`, `StudsPerTile == Meta.Textures.StudsPerTile` and `MaterialPattern == Regular`.
  2. Every `TopFace` resolves to `ReplicatedStorage.Assets.BlockFaces.<name>`, a `Texture` with `Texture ~= ""`.
  3. In the live Bed Wars arena, a sampled block of each type present has `MaterialVariant == def.Variant`. Every Grass block has exactly one `TopFace` child while GrassTopOverlay is on. The Wool shell from earlier checks is tinted with the team colour.
  4. Every hub part with a `BlockType` attribute has the matching `MaterialVariant`, and `Workspace.Map.HubIsland.GrassTop` has its Top Texture.
  5. No `[Voxel] texture variant missing` line appears in LogService.
  - The evidence lists any unresolved names.

Step 37 then reads `ChecksPassed` = 40.

**Abort note:** if MaterialService has no `VW_*` variants (T3 not run), C38 fails by design. That is a texture-track gap, not broken game code; the rest of the walkthrough is unaffected.

roblox-playtester also gets the C38 rules 1-2 as a structural Edit-mode item under Test 6 (tags and config wiring).

## Risk Areas (additions)
- **[MEDIUM] Texture memory on phones** (about 21 MB at 512 px). Mitigation: measure in Test 7; a 256 px re-export is an asset-only swap.
- **[MEDIUM] Grass top Texture instance count in big arenas.** Mitigation: `Meta.Textures.GrassTopOverlay` toggle; measured in Test 7.
- **[MEDIUM] Hub tile seams on the 8-stud grid.** Mitigation: the experience-designer `look` pass; round flagged boxes to multiples of 3.
- **[LOW] Tint changes visible colour.** Gameplay-relevant colours (team Wool, Bed) still come from `o.Color`, now a tint over light art. C38 checks the Wool team tint. The bot brains read block types, not colours.
- **[LOW] content-lint C3.** Texture ids live only in instances and art json, not in Luau, so C3 scans nothing new. The Game Master still verifies every id in assets.json (T2).

## WAITING ON AIDEN
- None new. Revision 2's four entries stand (pricing, questionnaire, and two studio_ui). The texture change was Aiden's own decision (2026-10-29), so it opens no gate. The Gems rename, the class list, seasons, lighting preset, hub bots and originality RISK remain decisions for him to confirm or veto.

ARCHITECTURE COMPLETE
