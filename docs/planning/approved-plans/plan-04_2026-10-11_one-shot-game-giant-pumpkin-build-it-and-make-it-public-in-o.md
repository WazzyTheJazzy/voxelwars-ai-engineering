# One-shot game "Giant Pumpkin": build it and make it Public in one session

## Context

The studio has run 19 cycles on Hold Fast and nothing is public. The scope is large and the process is
heavy (about 10M tokens a cycle). Aiden wants to switch it up: one small game with a solid,
high-retention concept, built and released inside this session.

Decided with Aiden on 2026-10-10:
- **Concept:** Giant Pumpkin.
- **Finish line:** Public on Roblox this session.
- **Purchases:** game passes and developer products at launch; Aiden sets the prices.
- **Setup:** Aiden opens the Baseplate himself.

Hold Fast stays paused exactly where it is (cycle 19, waiting on Alt+P #42). Nothing in `gamemaster/`
changes, and the HOLD FAST place is never touched.

**Outcome:** a kid-safe (Minimal), voxel-style Roblox experience that:
- is built in a fresh Studio place by the existing agent team in one lean pass;
- passes the real gates: review, Foreman mirror-gate, playtester, drills and a play-through;
- is made Public by Aiden. He does only the clicks the MCP cannot do: publish, Creator Hub
  products, the questionnaire, and setting it Public.

**Why this concept** (trend research, 2026-10-10):
- No standalone giant-pumpkin game exists. Grow a Garden 2's Legendary "Atlantic Giant that grows
  forever" shows the idea already lands with players.
- The loop is the proven Grow a Garden shape: offline growth, restocks that are identical on every
  server, free mutations.
- It is pumpkin season now, and new giant crops are data rows later.
- The launch audience is age-checked 16+ only, until the game has 250 highly engaged players in
  60 days. So the look is a cosy fair that works for all ages, not babyish.

## Design brief (fixed; becomes `T-Interactive/games/giant-pumpkin/design-brief.md` and the architect's input)

**Hook:** *your pumpkin keeps growing while you're away.* Each patch slot holds one giant that never
stops growing; it slows down instead. Harvest any time: it thuds onto the fair scale and sells.
Keeping it for the record costs that slot's income, and that trade-off is the core choice.

**Crops** (code says "crop", never "pumpkin"; each crop is a data row with `availableFrom/Until`):

| id | Tier | Seed price (coins) | Shop chance per restock | Stock | K | V | Look |
|---|---|---|---|---|---|---|---|
| patch | Common | 20 | always | 6 | 40 | 1 | classic orange |
| sugarpie | Common | 150 | 85% | 3-5 | 25 | 6 | small, glossy |
| lumina | Uncommon | 750 | 55% | 2-3 | 45 | 10 | cream-white |
| jarrahdale | Rare | 3,000 | 30% | 1-2 | 55 | 20 | slate blue, flat |
| cinderella | Rare | 10,000 | 15% | 1-2 | 60 | 35 | flat scarlet |
| peanut | Epic | 30,000 | 7% | 1 | 75 | 50 | peach, bumpy |
| atlantic | Legendary | 80,000 | 3% plus pity | 1 | 120 | 60 | pale, lumpy |

**Growth and selling**
- Weight: W = K·√(growth minutes) lbs, floored to whole lbs.
- Sale coins = floor(W × V × mutation multiplier).
- Ripe once growth reaches break-even, (C/KV)² minutes where C is the seed price, and the plant is at
  least 30 s old in real time. A harvest can never lose coins.
- Online growth runs at 1×, or 2× with the pass. Offline growth runs at full rate, capped at 8 h per
  absence.
- Water adds +60 growth-seconds, with a 60 s cooldown per slot. The Brass Watering Can pass makes it
  +120.
- Instant Grow is a token: +3600 growth-seconds on one pumpkin, at most 3 per planting.
- Visual size: each slot is 14×14 studs, and diameter = clamp(∛W, 1, 12) studs. `ScaleTo` runs only
  when the size step changes. Every pumpkin carries a weight tag that everyone can see.
- The voxel template has at most 6 named single-colour parts (Body, Ribs, Stem, Leaf, Face) and is
  recoloured per crop and mutation.

**Mutations (free random, never paid)**
- Chance = 30% × (1 − e^(−real age / 2 h)). Real age is never growth time, so no pass, water or
  purchase can change the odds.
- Frosted ×2, Golden ×3, Moonlit ×5, plus Jack-o'-Lantern ×4 (a friendly smile) until
  2026-11-01 00:00 UTC.
- At most one mutation per pumpkin.
- The 4th harvest on an account is always Golden, once: the first "wow" at about 4 minutes.

**Shop**
- Restock window w = `os.time() // 300`, the same on every server.
- Stock per crop comes from `Random.new(w*1000003 + crop.shopSeed + SALT)`. One Atlantic is
  guaranteed every 36 windows (3 h).
- The salt and the pity offset live in **server-only** config; clients get only the current list and
  a "Next delivery m:ss" clock.
- Per-player buy limits are saved (`shopWindow`, `shopBought`), so hopping servers can't refill a
  window.
- Patch seeds are always in stock. A player under 20 coins with an empty bag and nothing planted
  gets a free Patch seed.

**Progression**
- Slots: slot 1 free, slot 2 costs 300, slot 3 costs 3,000, slot 4 costs 50,000; slot 5 comes only
  from the pass.
- Daily gift, one tile per UTC day played (a missed day pauses the calendar, never resets it; it loops
  after day 7): 150 coins → 2 Lumina → 2,500 → 2 Jarrahdale → 10,000 → 1 Peanut → 1 Atlantic.
- Index: 7 crops × {Plain, Frosted, Golden, Moonlit} = 28 cells, shown as a %. A completed row pays
  5× that seed's price. A festival column sits outside the %.
- Records: personal heaviest (saved) and the server's top 3 on the Records Board. leaderstats show
  Coins and Heaviest.
- Server shouts use the DisplayName and fixed template text, at least 15 s apart. They fire on a
  server record of 500 lbs or more, any Moonlit, any mutation on Cinderella or rarer, and any harvest
  of 2,000 lbs or more.

**First 60 s** (one cue at a time):
1. The player spawns at their own patch facing slot 1, with a free Patch seed.
2. Plant → Water → Harvest at about 40 s → the scale shows "49 lbs!".
3. Buy 2 Patch seeds at about 55 s → replant → done: "Pumpkins keep growing while you're away 🌙".
4. Slot 2's sign glows once it is affordable.
5. After 10 minutes, a cue to bring them back tomorrow: "Plant a 🌙 seed before you go".

**Purchases** (suggested R$; Aiden sets the final prices):

| Item | Kind | Effect | Suggested R$ |
|---|---|---|---|
| 2x Growth | game pass | doubles growth | 299 |
| +1 Patch Slot | game pass | adds slot 5 | 249 |
| Brass Watering Can | game pass | water gives +120 s | 149 |
| Coins S / M / L | developer product | 3k / 15k / 60k coins | 49 / 149 / 399 |
| Instant Grow | developer product | one token | 39 |

Never sold: restock skips, rerolls, seed packs or luck. So there are no paid random items and no
PolicyService declaration is needed.

**World**
- A cosy autumn fairground hub with a seed stall, a weigh-scale stage and the Records Board.
- 6 patches of 5 slots each around the hub.
- Warm late-afternoon light that stays daylight-safe.
- `SeasonalDecor` until Nov 1: hay, lanterns, bunting, a friendly scarecrow.
- Max players 6, avatar R15 only.
- Voxel art direction (decision of 2026-09-24): blocky props from boxes on the grid, SmoothPlastic,
  Neon only for lights.

**Copy and kid safety**
- Positive copy: no "?" teasers, no reveal delays, no "hurry".
- The coin glyph is 🟡, because 🪙 renders as an empty box.
- No free text, no gambling look (no reels, wheels or slot sounds), no odds display, nothing scary.

**Title:** the architect proposes 3 titles that are not "Grow a ___" and lead with the giant /
weigh-off fantasy, to set us apart from Grow a Garden. Aiden picks at release.

**Not in v1:** trading, stealing, pets, rebirth, weather, a global leaderboard, codes, quests.

## Where it lives (isolation from Hold Fast)

**Studio**
- A new Baseplate in its own window, published once as a **Private** experience.
- Collaborate is on: the cloud autosaves about every 4 min, since the MCP cannot save.
- Studio API access is on.
- Local Play only (never Team Test).
- Every write chunk starts with `assert(game.GameId == U and game.PlaceId == P)`.
- Every agent prompt opens with: "Every `gamemaster/` path in your agent file means
  `T-Interactive/games/giant-pumpkin/` for this run. Never read, write or grep `gamemaster/`.
  Studio: <id> (place <name>, placeId P, universe U). Stop if the place is HOLD FAST."
- Per-agent extras:
  - scripter: the schema path goes in this game's `foreman.json`;
  - reviewer: grep only this game's `src-mirror/`;
  - architect: new game, `KITS USED: none`.

**Repo: `T-Interactive/games/giant-pumpkin/`**

| Path | Contents |
|---|---|
| `README.md` | isolation rules and exact commands |
| `state.json` | one-shot schema: status, place ids, products, verdicts, commits, cuts, `waiting_on_aiden`, measured |
| `design-brief.md`, `architecture.md`, `buglist.md` | design input, blueprint, bug list |
| `src-mirror/` | the script mirror |
| `reports/` | agent reports, `gate-*.json`, `drills.md` |
| `releases/` | named for Foreman's `.schema-snapshot.json`; also holds the icon, thumbnails, description, questionnaire sheet and checklist |
| `world/` | every world-builder chunk, saved so the world can be rebuilt |
| `drills/` | drill chunks |
| `tools/front.ps1`, `tools/capture.ps1` | copies of `studio-front2.ps1` / `capture-studio.ps1` with a `-Title` parameter, UTF-8 **with BOM** |
| `foreman.json` | `{"srcDir":"src-mirror","blockOn":["critical","high"],"dataSchemaFile":"src-mirror/ServerScriptService/Services/PlayerSchema.luau"}` |
| `selene.toml`, `stylua.toml` | copies |

**Tool flags are mandatory; the defaults point at Hold Fast**
- `node T-Interactive/tools/mirror/write-mirror.mjs <manifest> <pages...> --out T-Interactive/games/giant-pumpkin/src-mirror --prune`
- `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/giant-pumpkin`
- Before every commit, `git status --porcelain -- gamemaster/` must be empty.

## Engineering constraints (for the architect and scripter)

**Scripts: about 12-14**
- `ServerScriptService.Main`.
- Services:
  - `PlayerData`: the Hold Fast port.
  - `PlayerSchema`: v1.
  - `RateLimiter`: copied as is.
  - `GardenService`: plant, water, boost, harvest, growth tick and offline credit, mutation, sale,
    records, index, shouts, stepped `ScaleTo`, tutorial.
  - `ShopService`: restock, seeds, slots, daily gift.
  - Server-only shop secrets.
  - `MonetizationService`.
- `ReplicatedStorage.Shared.Config.Balance`, `.Content`, `.Products`.
- `StarterGui.GardenGui` controller(s).
- `UIAnimations`.

**Reuse**
- Copy verbatim from `gamemaster/src-mirror/`:
  - `Services/RateLimiter.luau` (needs `Balance.RemoteCooldowns.Default`);
  - `ReplicatedStorage/Shared/DayMath.luau`;
  - `StarterGui/CrewGui/UIAnimations.client.luau` (rename its hard-coded `"FriendTemplate"` and the
    assert text).
- Port `Services/PlayerData.luau` (1752 lines).
  - Keep: session lock, retries, autosave, BindToClose, the Studio memory store and
    `DevDataMode="Store"`, migrations, reconcile, receipts ledger, dev ops.
  - Strip: the handoff, loadout, wallet-attribute and Hold Fast field-list ranges listed in the survey
    (96-100, 103-105, 118-122, 194-219, 364-374, 394-455, 572-616, 1222-1243, 1326-1413,
    1600-1636, 1742-1747).
  - It needs `Remotes.Ui_Notify` to exist at load.
- Patterns:
  - Main: `init`/`clear`/`dev`; join = `load` → `markReady`; leave = `RateLimiter.clear` first and
    `release` last.
  - `BankService.grantGift` (552-616): claim and streak in one update.
  - The ProcessReceipt ledger in `luau-notes.md` 279-308.

**Data**
- Store `GiantPumpkinPlayer_v1`, checked by an assert at startup. Studio drills use only the
  `_Studio_<tag>` store.
- Schema v1 holds **whole numbers only**, because PlayerData floors numbers.
- Slot keys are fixed: `s1..s5`. Each holds
  `{crop, plantedAt, growthSec, accruedAt, waterReadyAt, instantGrows}`.
- Other fields: `coins`, `slotsBought`, `growTokens`, `tutorialStep`, `lastSeen`, `seeds{}`,
  `shopWindow`, `shopBought{}`, `index{}`, records, `daily{lastDay, tile}`, `goldenDone`, and
  `receipts{}` (newest 100).
- `MIGRATIONS = {}`.

**Remotes** (payload is indexes only; RateLimiter runs first; the client calls each by its exact name
for gate R1):
- `Garden_Plant(slot, seedIndex)`
- `Garden_Water(slot)`
- `Garden_Harvest(slot)`
- `Garden_Boost(slot)`
- `Shop_BuySeed(stockIndex)`
- `Shop_BuySlot()`
- `Gift_Claim()`, if the gift is claimed with a button
- `Ui_Notify`, server to client

**Purchases**
- `Products` config holds the real ids. A row whose id is 0 or missing is hidden, but gate C1 flags 0
  as HIGH, **so all ids must be real before step 6**, or that row is removed.
- There is one `ProcessReceipt`, a module function inside `MonetizationService`. Grant and ledger
  entry land in one update followed by an immediate save. It answers `NotProcessedYet` until the
  profile is Ready.
- Game passes: `UserOwnsGamePassAsync` in a pcall, cached, plus the server-side
  `PromptGamePassPurchaseFinished`.

**Studio-only DevHooks**
- A BindableFunction in ServerStorage, guarded by `IsStudio()`.
- Operations: Rejoin, Seed, SaveNow, PeekStore, FailNext, Receipt, PassGrant, Stock, Showcase.
- The `DevDayOffset` and `DevOwnedPasses` attributes are read only in Studio.

**Walkthrough win signal:** `TutorialStep = 6`, which is set only after a sale, a shop purchase and a
replant, with `PumpkinsSold ≥ 1` as backup.

## Pipeline (one long run that ends in release; the TASK / RESULT / VERIFICATION / DECISION block every call)

| # | Step | Who | Alongside | Done when |
|---|---|---|---|---|
| 0 | Game folder, configs, tool copies, `node T-Interactive/pipeline/tests/gates.test.mjs`, keep-awake (app `request_keep_awake` plus the display hold); record the start time | Game Master | A1 | new place listed, `GameId ≠ 0`, not HOLD FAST |
| 1 | Architecture (TYPE A, short) from the brief | roblox-architect | 1b, A2 | markers, PART BUDGET within the cap, win signal, ORIGINALITY PASS (RISK goes to Aiden with the 3 titles) |
| 1b | Voxel pumpkin: `T-Interactive/shared-assets/voxel/src/giant-pumpkin/Pumpkin.mjs` → `models/giant-pumpkin/Pumpkin.json` → `tools/render_iso.py` render | Game Master (voxel kit is Game Master tooling) | 1 | render reviewed, ≤6 named parts |
| 2a | Core: configs, schema, PlayerData port, RateLimiter, MonetizationService, Main, all remotes | luau-scripter | 2w | verified through the MCP (CLAUDE.md step 3 checks) |
| 2w | World: hub, 6×5 slots, stall, scale, board, spawn, lighting, tags, CameraPoints, `ServerStorage.Templates.Pumpkin` | world-builder | 2a | budget, folders, spawn, lighting, tags |
| 2b | Gameplay and UI: GardenService, ShopService, client controllers | luau-scripter | reviewer lens "data + money" on the core | verified through the MCP |
| 3 | Mirror (through a helper agent, so the source stays out of the Game Master's context) + mirror-gate | Game Master | release captures in Edit mode | gate report |
| 4 | 3 review lenses (exploits + money + kid safety; gameplay + performance + restock determinism; client/UI) → scripter fixes → focused re-review until PASS | luau-reviewer ×3, luau-scripter | release text | every lens PASS |
| 5 | UI polish | ui-designer | — | UI report checked through the MCP |
| 6 | Mirror + gate PASS with C1 clean (real ids) → playtester 8 tests (Test 7 on 24 Showcase pumpkins) | Game Master, roblox-playtester | — | 8/8 |
| 7 | Helpers in; drills D1-D6 | Game Master | — | 6/6 |
| 8 | Play-through from the walkthrough (30 rounds) | computer-player | — | `Level completed: yes` citing TutorialStep 6; play stopped |
| 9 | Record, commit, push; **code freeze** | Game Master | — | hash |
| 10 | Release prep: helpers out, preflight, parity with the mirror, ids checked with `GetProductInfo`, assets and text | Game Master | — | `releases/` complete |
| 11 | Release clicks | Aiden (A3) | — | game is Public |
| 12 | Live checks (A4 rejoin), `foreman.mjs schema-snapshot T-Interactive/games/giant-pumpkin --stage-version <n> --staged-commit <sha>`, final commit, report | Game Master + Aiden | — | proofs recorded |

**Timing:** honest estimate 7-9 h of wall clock, most of it unattended. Aiden is needed for about
45 min in total.

**Critical path:** A1 → 1 → 2a → 2b → 3 → 4 → 6 → 7 → 8 → 9 → 10 → 11 → 12.

**Drills** (one Server chunk each, through DevHooks):

| Drill | What it does | Pass when |
|---|---|---|
| D1 persistence | Store mode with tag `d1`: plant, harvest and buy; SaveNow; stop/start Play | PeekStore and the attributes match |
| D2 offline | seed `lastSeen` and `plantedAt` about 10 h back, then Rejoin | credit capped at 8 h, weight on the curve, a future `plantedAt` clamped |
| D3 daily | `DevDayOffset` 0, 1, 1, 3, then +7 | tiles advance, no double claim, the calendar pauses and then loops |
| D4 receipts | the same PurchaseId twice, then stop/start, then once more; FailNext | a single grant and ledger entry; FailNext gives `NotProcessedYet` |
| D5 game pass | PassGrant | the slot or effect applies at once and survives a rejoin |
| D6 restock | Stock(w..w+2) in two separate Play sessions | identical stock |

## Aiden's touchpoints

**A1, now (about 5 min)**
1. Studio → New → Baseplate.
2. File > Publish to Roblox, as a **new experience** (working name "Giant Pumpkin", your usual
   creator). It stays Private.
3. Turn Collaborate on.
4. File > Experience Settings > Security > Enable Studio Access to API Services, then Save.
5. Assistant > Manage MCP Servers: MCP server on.
6. Keep HOLD FAST closed, then say "studio is open".

**A2, any time before step 6 (about 15 min)**
- In Creator Hub > the new experience > Monetization, create the 3 passes and 4 products at your
  prices.
- Paste the 7 ids into chat. The Game Master writes them into the config and verifies each with
  `GetProductInfo`.

**A3, at release (about 20 min)**
1. Alt+P, and wait for "Successfully published".
2. In Creator Hub:
   - pick the title, and paste the description from `releases/description.md`;
   - upload the icon (512×512) and thumbnails (1920×1080) from `releases/`;
   - genre Simulation, Max players 6, Avatar R15;
   - answer the maturity questionnaire from `releases/questionnaire.md` (all No; expected label
     Minimal);
   - set it **Public**.

**A4 (about 3 min)**
- Join the live game, plant and harvest, leave, then rejoin. The coins, plots and seeds must be the
  same.
- Passive during steps 7-8: keep the screen on and Studio visible. Studio stops rendering when the
  display sleeps.

## Release gate (all must PASS before A3)

- **Reviewer PASS on the final tree.** It is re-reviewed after any change, including the id edit, and
  the Game Master reads `processReceipt` back.
- **mirror-gate PASS.** No CRITICAL or HIGH findings, C1 clean. Studio matches the mirror by rows hash,
  and the mirror is committed.
- **Playtester 8/8.**
- **Drills D1-D6 PASS.**
- **computer-player** `Level completed: yes` with goal evidence, and `get_studio_state` back in Edit.
- **No CRITICAL or HIGH bug open.**
- **Preflight, as one Edit-mode chunk:**
  - helpers absent, no `Dev*` attributes, exactly one `ProcessReceipt`, no TextBox;
  - at least one spawn, lighting on, parts under budget;
  - the store name is not Hold Fast's.
- **Every pass and product id resolves** with `GetProductInfo` (name, price, for sale).

## Live verification (read-only, after A3)

- `games.roblox.com/v1/games?universeIds=U` shows the name, maxPlayers 6 and an updated time, and
  playing/visits move after A4.
- `apis.roblox.com/universes/v1/places/P/universe` matches U.
- The icon thumbnail reports Completed.
- The game-pass list shows the ids and prices.
- The logged-out page `roblox.com/games/P` in the built-in browser shows Play.
- Creator Hub Version History, read-only, marks the version Published.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| An agent touches Hold Fast | Prompt opening lines; `--out` and the folder argument on every tool; the `gamemaster/` clean check before each commit |
| Wrong Studio | GameId/PlaceId assert in every write chunk; Aiden keeps HOLD FAST closed |
| Studio crash or Team Create drop | Cloud autosave; mirror after each scripter call; world chunks kept on disk; rows-hash parity after a reconnect |
| Display sleeps | Display hold; `tools/front.ps1`; check `RenderStepped > 0` before any prompt-driven step |
| `ScaleTo` cost | ≤6-part template; rescale only when the size step changes; 5 s tick; playtester Test 7 |
| DataStore budget | Autosave about every 120 s; batched, rate-limited "save soon"; only receipts force a save |
| Clock exploits | Server `os.time()` only; offline credit clamped to 0-8 h; minimum harvest age |
| Predictable or divergent restock | Server-only salt; array iteration only; D6 |
| Receipt before the profile has loaded | `NotProcessedYet` until Ready; grant and ledger in one write |
| Ids missing at release | C1 blocks; get A2 early, or cut that row with a focused re-review |
| Originality RISK against Grow a Garden | Weigh-off framing; 3 titles; Aiden decides |
| A 7th player | Max players 6; a waiting state for anyone without a patch |

## Cut list (in this order if time runs short)

1. Index row rewards
2. Records Board top 3 (keep one line)
3. Atlantic pity
4. Harvest flight animation
5. Brass Can pass (its row removed on both sides)
6. Second and third thumbnail
7. The web originality search

**Never cut:** offline growth, synced restock, daily gift, mutations, shouts, ProcessReceipt and drills
D1/D4/D5, gate, reviewer PASS, playtester, the play-through win, the live rejoin.

## Deliberate deviations from CLAUDE.md's cycle

- **Step 8 staging is skipped.** roblox-publisher, probe and stage-diff are all wired to `gamemaster/`
  and to the stage-target list. The CI key must never cover a universe that will go public.
  Release is Aiden's Alt+P plus the read-only live checks.
- **One architect call** instead of design rounds, because the concept and numbers are fixed.
- **3 parallel review lenses**, then focused re-reviews.
- **The run does not stop after one cycle;** it ends at release, because that is the brief.
- **Verification blocks, gates and drills stay at full strength.**
- **The record at the end:**
  - `T-Interactive/docs/decisions.md`: the one-shot exception, the folder, the concept, purchases;
  - one `session-log.md` entry;
  - STUDIO.md "Now" and Games (Hold Fast paused at #42);
  - a project memory about the one-shot release strategy;
  - commit and push to the private remote.
