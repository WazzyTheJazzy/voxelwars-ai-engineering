# Giant Pumpkin — design brief (fixed input for roblox-architect)

Decided by Aiden on 2026-10-10. This is a one-shot game: designed, built, reviewed, tested and made
**Public** in one session. The concept, the numbers below, the purchases and the public release are
decided. The architect turns this into the blueprint, at the precision its format demands; it does not
re-open these decisions. Where this brief is silent, design the smallest thing that works.

## Hook and loop

*Your pumpkin keeps growing while you're away.* Each patch slot holds one giant pumpkin that never
stops growing; it slows down instead. Harvest any time: it thuds onto the fair scale and sells for
coins. Keeping it for the record costs that slot's income, and that trade-off is the core choice.

Loop: buy a seed (the shop restocks every 5 min, same stock on every server) → plant → it grows online
and offline (8 h cap) → water it → harvest once ripe → weigh: lbs × coins/lb × mutation → seeds,
slots, index, records.

## Crops

The code says "crop", never "pumpkin". Every crop is one data row, so a giant watermelon after Oct 31 is
a new row and a new model key:
`id, displayName, family, rarity, seedPrice, shopChance, stockMin, stockMax, shopSeed, growthK, valuePerLb, modelKey, palette, availableFrom, availableUntil`.

| id | Name | Tier | Seed (coins) | Shop chance per restock | Stock | K | V (coins/lb) | Look |
|---|---|---|---|---|---|---|---|---|
| patch | Patch Pumpkin | Common | 20 | always | 6 | 40 | 1 | classic orange |
| sugarpie | Sugar Pie | Common | 150 | 85% | 3-5 | 25 | 6 | small, glossy deep orange |
| lumina | Lumina | Uncommon | 750 | 55% | 2-3 | 45 | 10 | cream-white |
| jarrahdale | Jarrahdale | Rare | 3,000 | 30% | 1-2 | 55 | 20 | slate blue, flat |
| cinderella | Cinderella | Rare | 10,000 | 15% | 1-2 | 60 | 35 | flat scarlet |
| peanut | Peanut Pumpkin | Epic | 30,000 | 7% | 1 | 75 | 50 | peach-pink, bumpy |
| atlantic | Atlantic Giant | Legendary | 80,000 | 3% plus pity | 1 | 120 | 60 | pale orange, lumpy |

## Growth, ripeness, value

- Weight W = K · √(growth minutes) lbs, floored to whole lbs.
- Sale coins = floor(W × V × mutation multiplier).
- **Ripe:** growth minutes ≥ (C / (K·V))², the break-even point where C is the seed price, **and** real
  age ≥ 30 s. A harvest can never lose coins.
- The sweet spot T* = (2C / (K·V))² sells for 2× the seed price. Profit per slot-minute rises with
  tier, which makes rare seeds the overnight crops.
- Growth rate: 1× online (2× with the 2x Growth pass); offline at full rate (2× with the pass), capped
  at 8 h of credit per absence.
- **Water:** +60 growth-seconds, 60 s cooldown per slot (replanting does not reset it). The Brass
  Watering Can pass gives +120.
- **Instant Grow:** a token (`growTokens`). Using one adds +3600 growth-seconds to one planted
  pumpkin, at most 3 per planting. Buying it never targets a pumpkin, so a purchase is never wasted.
- Server time only (`os.time()`). All growth is computed on the server; the client only renders.

## Visuals

- Each slot is 14×14 studs. Diameter D = clamp(∛W, 1, 12) studs: 125 lbs is avatar height and
  1,728 lbs fills the slot.
- `Model:ScaleTo` runs only when the size step changes (at least 1%). Past the cap the weight keeps
  rising, shown by the weight tag and by stem rosettes at 2,000 and 3,000 lbs.
- Every growing pumpkin carries a weight tag (BillboardGui) that every player can see. This is the
  flex.
- **The template** is one voxel model made by the Game Master with the voxel kit
  (`T-Interactive/shared-assets/voxel/models/giant-pumpkin/Pumpkin.json`, 0.5-stud voxels, rendered
  in `renders/giant-pumpkin/Pumpkin.png`).
  - **Native size:** 7 × 7 × 7 studs. The body is 7 studs wide and 5 tall; the stem tops out at 7.
    So the server scales the clone by **D / 7**.
  - **Named parts** (each is one colour key):

    | Part | Key | Voxel boxes | Colour and role |
    |---|---|---|---|
    | Body | B | 67 | #f0841c, recoloured per crop and mutation |
    | Ribs | b | 48 | one OKLab step darker, recoloured with Body |
    | Face | F | 11 | see below |
    | Stem | S | 2 | #7a6232 |
    | Leaf | L | 3 | #5c9a3c |

  - **The Face replaces body voxels** (a carved smile and eyes on the front, -Z). The server keeps it
    the body colour and SmoothPlastic, and switches it to Neon #ffd35c only for the Jack-o'-Lantern
    mutation. That way there are no holes and no protrusion.
  - **Build:** VoxelBuilder **union mode**. Each named part becomes one single-colour union or Part,
    so each pumpkin is 5 parts. Set `UsePartColor = true` before recolouring a union.
  - The world-builder builds it once into `ServerStorage.Templates.Pumpkin`, pivot at the centre of
    the base, and the server clones it.

## Mutations (free random; never paid)

- Chance at harvest = 30% × (1 − e^(−age / 2 h)). Age is **real time since planting**, never growth
  time, so no pass, water or purchase can change the odds.
- That gives about 0.25% at 1 min, 2.4% at 10 min, 11.8% at 1 h and 29.5% at 8 h.

| Mutation | Share Oct 10-31 (from Nov 1) | Multiplier | Look |
|---|---|---|---|
| Frosted | 40% (50%) | ×2 | ice-blue cap, frost flecks |
| Golden | 25% (30%) | ×3 | warm gold, sparkles |
| Moonlit | 15% (20%) | ×5 | lavender, softly glowing ribs |
| Jack-o'-Lantern | 20% (0%, available until 2026-11-01 00:00 UTC) | ×4 | friendly carved smile, warm glow, no teeth |

- At most one mutation per pumpkin.
- The account's **4th harvest is always Golden**, once (`goldenDone`). It is the first "wow" at about
  4 minutes, with no server shout.
- Shown at once: the pumpkin is already recoloured as it lifts to the scale, with a chime, leaf
  confetti and "Golden! ×3 ✨". No reveal delay, no reveal animation, no odds display.

## Seed shop

- Window w = `os.time() // 300`, the same on every server.
- For each active crop (array order, never `pairs`):
  `rng = Random.new(w * 1000003 + crop.shopSeed + SALT)`; it appears if `crop.always` or
  `rng:NextNumber() < shopChance`; its stock is `rng:NextInteger(stockMin, stockMax)`.
- **Atlantic pity:** if `w % 36 == PITY_OFFSET`, stock.atlantic = 1 (at least one every 3 h).
- If only Patch rolled, add sugarpie = 3.
- **SALT and PITY_OFFSET live in server-only config** (ServerScriptService), never in ReplicatedStorage.
  Clients get only the current list and a calm "Next delivery m:ss" clock.
- **Shared list, per-player limits.** Each player can buy up to the listed stock. `shopWindow` and
  `shopBought` are saved, so hopping servers can't refill a window.
- **Never stuck:** Patch is always in stock (6). A player with fewer than 20 coins, an empty bag and
  nothing planted gets a free Patch seed.
- Toasts:
  - every restock: "Fresh seeds at the stall 🌱";
  - Rare or better in stock: "<Name> seeds at the stall 🌟". Every server shows it at the same moment.

## Slots, gift, index, records, shouts

- **Slots:**
  - Slot 1 is free; slot 2 costs 300, slot 3 3,000, slot 4 50,000.
  - **Slot 5 comes only from the +1 Patch Slot pass.**
  - A locked slot's sign shows its price and glows once it is affordable.
- **Daily gift**, 7 tiles; the calendar moves one tile per UTC day played (DayMath). A missed day pauses
  it and never resets to Day 1; it loops after Day 7. Recorded when granted (Hold Fast's daily-claim
  pattern).

  | Day | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
  |---|---|---|---|---|---|---|---|
  | Gift | 150 coins | 2 Lumina seeds | 2,500 coins | 2 Jarrahdale seeds | 10,000 coins | 1 Peanut seed | 1 Atlantic Giant seed |

- **Index:**
  - 7 crops × {Plain, Frosted, Golden, Moonlit} = 28 cells, shown as a completion %. Each cell keeps
    your heaviest of that kind.
  - Completing a crop's row pays 5× that seed's price, once.
  - Jack-o'-Lantern is a bonus "Harvest Festival 2026" column outside the %.
  - Every card shows the real art: no silhouettes, no "???".
- **Records:** your personal heaviest (saved, with crop and mutation) and the server's top 3 on the
  Records Board at the hub. leaderstats show **Coins** and **Heaviest**.
- **Server shouts:** a banner with the DisplayName and fixed template text, at least 15 s apart,
  queue of 3. They fire on:
  - a new server record of 500 lbs or more;
  - any Moonlit;
  - any mutation on Cinderella or rarer;
  - any harvest of 2,000 lbs or more.

## First 10 minutes (one guide cue at a time)

| Time | What happens | Cue |
|---|---|---|
| 0:00 | The server places you at your own patch gate, facing glowing slot 1, with a free Patch seed | arrow on slot 1: "Plant 🌱" |
| 0:08 | Plant: a sprout pops and swells | arrow on pumpkin: "Water 💧" |
| 0:15 | Water: a puff; weight jumps | — |
| 0:38 | Ripe ring full | "Harvest 🎃" |
| 0:40 | It bounces to the scale: "49 lbs!", +49 🟡 | arrow to the seed stall |
| 0:55 | Buy 2 Patch seeds, then replant | done: "Pumpkins keep growing while you're away 🌙" |
| ~2:00 | Gift Day 1 | gift button pulses |
| ~4:00 | 4th harvest is Golden | index button pulses |
| 5-7:00 | Slot 2 (300) affordable | sign glows |
| 10:00 | Cue to come back tomorrow | "Plant a 🌙 seed before you go" (🌙 tags rare, overnight seeds) |

- Tutorial steps: TutorialStep 0 → 6 (1 planted, 2 watered, 3 harvested and sold, 4 bought a seed,
  5 replanted, 6 done).
- **Walkthrough win signal: player attribute `TutorialStep = 6`**, with `PumpkinsSold ≥ 1` as backup.

## Purchases (decided: passes and developer products; Aiden sets the final prices)

| Item | Kind | Effect | Suggested R$ |
|---|---|---|---|
| 2x Growth | game pass | doubles growth, online and offline | 299 |
| +1 Patch Slot | game pass | adds slot 5 | 249 |
| Brass Watering Can | game pass | water gives +120 s | 149 |
| Coins S | developer product | 3,000 coins | 49 |
| Coins M | developer product | 15,000 coins | 149 |
| Coins L | developer product | 60,000 coins | 399 |
| Instant Grow | developer product | +1 growToken | 39 |

- Never sold: restock skips, rerolls, seed packs or luck.
- Coins buy known seeds, and mutation odds depend only on real age, so **no Robux path touches
  randomness**: no paid random items and no PolicyService declaration.
- All developer-product grants go through the single ProcessReceipt with the ledger.
- A Store panel lists the items with prices read from `GetProductInfo` (a row with id 0 or missing is
  hidden).

## World

- A cosy autumn fairground on flat ground:
  - **Hub:** seed stall, weigh-scale stage, Records Board, gift kiosk optional.
  - **6 patches of 5 slots each** around the hub (14×14 slots). Every patch has a gate (the player's
    arrival point), a small sign with the owner's DisplayName (SurfaceGui text from the server,
    never player-typed) and the slot price signs.
  - Fences, hay bales, lanterns, bunting, corn stalks and a friendly scarecrow are tagged
    `SeasonalDecor`.
- Warm late-afternoon light that stays daylight-safe (ClockTime about 16.5, Brightness above 1).
  Nothing dark or scary.
- **Voxel art direction** (Aiden, 2026-09-24; `T-Interactive/shared-assets/voxel/README.md`): blocky
  props from boxes on the grid (1-stud world pieces, 0.5-stud props), SmoothPlastic in the palette,
  Neon only for lights, no rotation inside a piece.
- 6 players per server, avatar R15 only.
- A 7th player, should one ever arrive, gets a friendly waiting state with no patch.

## UI (one ScreenGui `GardenGui`; Scale sizing; 44 px touch targets)

- **HUD:** coins 🟡, the seed bag, and buttons for Shop, Index, Gift and Store.
- **Seed picker:** opens when planting an empty slot.
- **Shop panel:** current stock, a buy button per crop, and the "Next delivery m:ss" clock.
- **Harvest card:** weight, mutation, coins.
- **Gift panel:** 7 tiles.
- **Index panel:** 28 cells plus the festival column.
- **Store panel:** passes and products.
- **Toasts and the shout banner.**
- **Copy rules:**
  - Positive copy: no "?" teasers, no reveal delays, no "hurry".
  - The coin glyph is 🟡, because 🪙 renders as an empty box in the Roblox font. No Emoji 13+ glyphs.
  - No TextBox anywhere: no free text.
  - No gambling look: no reels, wheels or slot sounds.

## Engineering constraints (from the studio's survey)

- **About 12-14 scripts.**
  - `ServerScriptService.Main` (Script).
  - Services:
    - `PlayerData`: port of Hold Fast's (see below).
    - `PlayerSchema`: v1.
    - `RateLimiter`: copied as is.
    - `GardenService`: plant, water, boost, harvest, growth tick and offline credit, mutation, sale,
      records, index, shouts, stepped ScaleTo, tutorial.
    - `ShopService`: restock, seeds, slots, daily gift.
    - Server-only shop secrets.
    - `MonetizationService`.
  - `ReplicatedStorage.Shared.Config.Balance` / `.Content` / `.Products`, plus `Shared.DayMath`.
  - `StarterGui.GardenGui` controller(s).
  - `GardenGui.UIAnimations`.
- **Reuse from `gamemaster/src-mirror/`** (read-only source):
  - `Services/RateLimiter.luau` verbatim; it needs `Balance.RemoteCooldowns.Default`.
  - `ReplicatedStorage/Shared/DayMath.luau` verbatim.
  - `StarterGui/CrewGui/UIAnimations.client.luau`; rename its `"FriendTemplate"`.
  - `Services/PlayerData.luau` (1752 lines):
    - **Keep:** session lock, retries, autosave, BindToClose, the Studio memory store and
      `DevDataMode = "Store"` + `DevStoreTag`, migrations, reconcile, receipts ledger, dev ops.
    - **Strip:** handoff (96-100, 1326-1413), loadout (194-219, 364-374, 572-579, 1222-1230,
      1742-1747), wallet attributes (103-105, 583-590, 1231-1237), economyChanged list (595-616),
      milestone save (1238-1243), field lists (118-122, 394-455, 1600-1623, 1636).
    - It requires `ReplicatedStorage.Remotes.Ui_Notify` to exist at load.
  - Patterns: Main bootstrap (services expose `init`, `clear`, `dev`; join = load → markReady; leave
    = `RateLimiter.clear` first, then `PlayerData.release` last); `BankService.grantGift` 552-616
    (claim and streak in one update); the ProcessReceipt ledger in `.claude/agents/luau-notes.md`
    279-308.
- **Data:**
  - Store `GiantPumpkinPlayer_v1`, checked by an assert at startup. Studio uses the memory store, or
    `_Studio_<tag>` in Store mode, never the live store.
  - Schema v1 holds **whole numbers only**: PlayerData floors every number and refuses a draft it
    would clamp. Weights are whole lbs, times are `os.time()`.
  - **Fixed slot keys `s1..s5`**, each
    `{crop = "", plantedAt, growthSec, accruedAt, waterReadyAt, instantGrows}` (an empty crop means
    an empty slot).
  - Other fields: `coins`, `slotsBought`, `growTokens`, `tutorialStep`, `lastSeen`, `seeds{crop→n}`,
    `shopWindow`, `shopBought{crop→n}`, `index{"crop:mutation"→heaviest lbs}`,
    `records{heaviestLbs, heaviestCrop, heaviestMutation, harvests, coinsEarned}`,
    `daily{lastDay, tile}`, `goldenDone`, `rowsPaid{}`, and `receipts{purchaseId→time}` (keep the
    newest 100).
  - `MIGRATIONS = {}`.
- **Remotes** (Domain_Action; payload is indexes only; RateLimiter is the first call in every handler):
  - `Garden_Plant(slotIndex, seedIndex)`
  - `Garden_Water(slotIndex)`
  - `Garden_Harvest(slotIndex)`
  - `Garden_Boost(slotIndex)`
  - `Shop_BuySeed(stockIndex)`
  - `Shop_BuySlot()`
  - `Gift_Claim()`
  - `Ui_Notify`: server to client; numbers and indexes only, plus the DisplayName in shouts.

  Remotes are created at edit time and asserted by Main. Clients call them by the exact path
  (`Remotes.Garden_Plant:FireServer(...)`); a local alias makes gate R1 report a handler with no
  caller. Every handler checks: whole numbers in range, the slot unlocked and in the right state, the
  character within reach of its own slot, and the data writable.
- **Purchases:**
  - `ReplicatedStorage.Shared.Config.Products` keeps real field names (`productId`, `gamePassId`).
    A row whose id is 0 or missing is hidden in the code. Foreman's C1 flags 0 ids as HIGH, so real
    ids replace them before the final gate (the Game Master writes them when Aiden sends them).
  - Exactly one `MarketplaceService.ProcessReceipt`, set to the module function
    `MonetizationService.processReceipt`. It returns `NotProcessedYet` until the profile is Ready;
    grant and ledger entry land in one `PlayerData.update`, followed by an immediate save; it returns
    `PurchaseGranted` only after the write lands.
  - Game passes: `UserOwnsGamePassAsync` in a pcall at join (with retry, cached), plus the
    server-side `PromptGamePassPurchaseFinished`. `Price_<Key>` ReplicatedStorage attributes come
    from `GetProductInfo`.
- **Studio-only DevHooks:** a BindableFunction under ServerStorage, created only when
  `RunService:IsStudio()`, so it is unreachable from clients.
  - Operations: Rejoin, Seed, SaveNow, PeekStore, FailNext, Receipt(key, purchaseId),
    PassGrant(key), Stock(window), Showcase(lbs).
  - The `DevDayOffset` and `DevOwnedPasses` attributes are read only in Studio.
- **Performance:** one 5 s growth tick per server, a stepped ScaleTo, and the playtester's Test 7 runs
  on 24 Showcase pumpkins.
- **Budgets:**
  - **PART BUDGET at most 1,200 static parts** (voxel props are part-hungry; merge boxes, and use
    unions for decor that scripts never touch);
  - runtime pumpkins at most 6 parts × 30 slots;
  - at most 14 scripts.

## Titles and metadata

Propose 3 titles that are **not** "Grow a ___" and lead with the giant / weigh-off fantasy. Roblox
deprioritizes metadata that closely resembles existing games, and Grow a Garden is the comparison.
Aiden picks one at release. Give one icon concept and one thumbnail concept per title.

## Not in v1

Trading, stealing, pets, rebirth, weather events, a global (cross-server) leaderboard, codes, quests,
friend visits.
