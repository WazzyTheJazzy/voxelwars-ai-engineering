<!-- Filed verbatim by the Game Master from roblox-architect's returned document (the architect has no Write tool). 2026-11-18. Game Master verification at the end. -->

# VOXELWARS R2 PRICING PASS — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), R2-PRICING-PASS, 2026-11-18 | Studio: not provided (read-only run, no MCP calls; the src-mirror equals Studio per state.json: 155 scripts, digest 2611656116, saved by Aiden 2026-11-18 18:06:42Z; live is v620) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-pricing-pass.md
Architecture: on disk, from the prompt's Read list: T-Interactive/games/voxelwars/state.json; src-mirror/ReplicatedStorage/Shared/MetaConfig.luau; reports/v1/roblox-architect-class-kits.md with game-master-class-kits-amendments.md (A4) and roblox-architect-class-kits-k3.md (K3b); reports/v1/roblox-architect-slice12-loot.md; reports/v1/experience-designer-s12-pool-board.md | Task: TYPE C (feature spec / proposal): the Release 2 pricing and Gem balancing pass around the Class Kits and the Starter Pack. Every price, amount and odds change is Aiden's pricing gate.
Task type: C-SYSTEMIC | Genre: VoxelWars (the live game: block-building team PvP with a town hub, classes, chests and cosmetics; universe 10773531246)
Feature: R2 pricing and Gem balancing pass (Gem packs, Starter Pack, Champion Bundle, Class Kits, chests, Workshop)
HOOK: The R$49 Starter Pack now leaves you exactly one Gem Pouch short of a Class Kit, and every other price stays where players already know it.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle Slice 12 (roblox-architect-slice12-loot.md, which carried it from Slices 11 and 10). A price ladder changes no loop, store metadata or place structure. Gem-pack ladders and starter packs are standard Roblox monetization patterns, not original content, so they neither add to nor take away from the game's originality. The game-level Easy.gg BedWars note is still Aiden's call. This pass edits at most one developer-product description and never touches the experience page.
CONTENT LABEL TARGET: Mild (as declared: Violence Repeated/Mild; 16+ audience intended; paid random items declared, with ArePaidRandomItemsRestricted respected; this pass adds no descriptor)
KITS USED: none (T-Interactive/kits/README.md read: petsim does not fit a voxel PvP hub. "Class Kits" is a product name in this game, not a T-Interactive kit)
PART BUDGET: 2012 Workspace BaseParts, unchanged (+0; hard limit 5000; actual before this cycle 2012 per state.json and the Slice 12 spec; no world change)

Paths are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`. Find code by string, never by line number.

## Overview

### Decide in one minute (phone)
- **The Starter Pack already gives 100 Gems**, plus the Starter Cape and the Pioneer title. Your note listed only the cape and title. It has done this since you approved it on 2026-11-03 (MetaConfig `Packs.Starter.Gems = 100`, granted by ReceiptService).
- **The one real defect is on the path every new payer walks.** Starter (100) plus Gem Pouch (115) is 215 Gems, 5 short of a 220-Gem Kit. After buying the Starter, the Kit button says "120 more Gems needed", and the R$99 Pouch cannot cover that.
- **Recommended, option A: the Starter Pack gives 120 Gems.** Starter plus Pouch (R$148) then buys a Kit with 15 Gems left. These all stay as they are: every Robux price, all four Gem packs, the Kits at 220, the Champion Bundle, both chests, their odds and the Workshop.
- **Alternatives:**
  - B: Kits 240 and Starter 140. One Gem Sack buys exactly one Kit, and collectors pay about 9% more.
  - C: Kits 200. Everything gets about 9% cheaper per Kit, and no product edit is needed.
- **There is no sales data yet**, so A is the smallest change we can measure after Release 2.
- **Your answers:** P1 A / B / C / keep · P2 keep / soften · P3 yes / make-good · P4 yes / no · P5 yes.

### What this pass is
This is a proposal only. All of it is config rows in `ReplicatedStorage.Shared.MetaConfig`, plus at most one developer-product description edit on Creator Hub:
- no new system;
- no new remote;
- no ProcessReceipt change;
- no schema change.

The recommended change sits behind `Theme.KitArt.Enabled`, so it ships with the Release 2 flip (K3b), never before.

## Feature Scope
- **Flavour:** C-SYSTEMIC. Config values only. World changes: no.
- **Agents:**
  - luau-scripter: one MetaConfig edit, plus an optional one-line C46 guard.
  - luau-reviewer: diff-only review.
  - Game Master:
    - Creator Hub read-only reads;
    - the one description edit, with Aiden's OK on the save;
    - mirror, mirror-gate and the preflight lines;
    - the walkthrough session.
  - Not needed: world-builder, ui-designer (no UI change), experience-designer.
- **Current actuals:**
  - 155 scripts; schema v3, hash ac396a5502ad4479; Workspace 2012 BaseParts.
  - Live v620 (BOT-RUSH-PACE, 2026-11-15 01:35 UTC). No publish since.
  - Kits: `GemEnabled = false` on all 8. The Champion row is `Enabled = false`.
  - Never on sale live: no Kit has ever been for sale on a live server, so no player owns a live Kit. The Champion Bundle has only Aiden's Studio test purchase (ask 45).
  - On sale live: the four Gem packs and the Starter Pack are developer products with managed pricing ON. VIP and 2x Gold are passes with managed pricing off.
- **Spending data:** none. I searched games/voxelwars and T-Interactive/docs for analytics, retention, revenue, sales, conversion and payer. There is no sales count, revenue or conversion number anywhere in the repo. The only purchases on record are Aiden's own Studio test purchases. The only reference figures are benchmarks in docs/research/market-2026-09.md (GameAnalytics 2026, big games, so ceilings):
  - 3.8% of players pay;
  - median ARPPU is $0.70 per game, about R$56, which is roughly one Starter Pack per payer.

## Feature Design

### 1. Today's ladder

**T1. Robux products, at base price.**
- The six developer products have managed pricing ON, so a player sees 30-100% of the base price by region.
- Your Roblox Plus view shows about 80% (40 / 80 / 160 / 320 for the four packs, as computer-player-livepath.md recorded).

| Product | R$ | Gems | Gems per R$ | Also | Limit |
|---|---|---|---|---|---|
| Gem Handful | 49 | 55 | 1.12 | | repeat |
| Gem Pouch | 99 | 115 | 1.16 | | repeat |
| Gem Sack | 199 | 240 | 1.21 | | repeat |
| Gem Vault | 399 | 500 | 1.25 | | repeat |
| Starter Pack | 49 | 100 | 2.04 | Starter Cape + Pioneer title (both Epic) | once |
| Champion Bundle | 199 | 250 | 1.26 | Champion Hat + Champion Cape (Epic, no other source) | once; shown from Level 10 or after any purchase; on sale at K3b |
| VIP (pass) | 99 | | | VIP tag, +10% match XP | once |
| 2x Gold (pass) | 149 | | | doubles match Gold | once |

Code keys differ from player names: `GemPouch` is "Gem Handful", `GemSack` is "Gem Pouch", `GemChest` is "Gem Sack", `GemVault` is "Gem Vault".

**T2. Everything priced in Gems.**

| What | Gems | Note |
|---|---|---|
| Gem Chest, one open | 100 | paid random; closed where PolicyService restricts paid random items |
| Class Kit, each of 8 | 220 | Gems only; on sale at K3b; the Tank Kit needs the Tank |
| Tank class | 500 | the only class sold for Gems. The others cost Gold (Builder 1,000, Miner 2,000, Scout 3,000, Knight 4,500, Medic 6,000) or Level 10 (Forager) |
| Weekly Shop offer | 150 / 200 / 300 | in 3 of every 8 weeks: Sparks trail (Rare), Knight Cape (Rare), Emerald name (Epic). The other 5 weeks cost Gold (500 / 900) |
| Workshop (only where chests are closed for the player) | Epic 300, Legendary 400, Mythic 500 | at K3b. Uncommon 100 and Rare 150 are set but unused |

Gold side, for scale: Wood Chest 250 Gold; Workshop Gold 500 / 900 / 1,500 / 3,000; Upgrades 500-12,800.

**T3. What each Robux product buys today** (Kit 220, chest 100).

| Product | Gems | Buys |
|---|---|---|
| Handful R$49 | 55 | nothing on its own (the cheapest Gem price is 100). 4 Handfuls (R$196) are exactly one Kit |
| Pouch R$99 | 115 | 1 Gem Chest + 15 |
| Sack R$199 | 240 | 1 Kit + 20, or 2 chests + 40, or the 200 weekly offer + 40 |
| Vault R$399 | 500 | 2 Kits + 60, or the Tank exactly, or 5 chests |
| Starter R$49 | 100 | 1 chest + cape + title. With a Pouch: 215, which is 5 short of a Kit |
| Champion R$199 | 250 | 1 Kit + 30 + hat + cape |

**Free Gems: where they come from.** I read every `Path = "Gems"` Add op in `src-mirror/ServerScriptService`.
- **Level-ups** (RewardService → `Progression.LevelReward`): 5 Gems a level, plus 20 at every fifth level, so 45 per 5 levels.
- **Index claims** (IndexService): 10 Gems at half and 40 at all for each page. The Classes page pays 20 and 100.
  - After Slice 12 there are 11 paying pages, worth at most 620 Gems, once.
  - Most tier-1 claims need a specific Wood Rare (0.69% per open) or a Gem item.
  - The easy ones are Frame (Oak + Iron) and Classes (4 classes, about 3,000-6,000 Gold of unlocks).
- **Gem Chest duplicate refunds** (10-250) only recycle Gems a player has already spent.
- **Nothing else:** there are no daily, quest or playtime Gems (your 2026-10-29 decision).

**Free Gems: how much, and how I derived it.**
- **Level cost:** a level L→L+1 costs 100 × (L+1) XP, so reaching level L costs 50 × (L−1) × (L+2) XP in total.
- **Gems at level L** = 5 × (L−1) + 20 × floor(L/5). So:
  - Level 13 = 100;
  - Level 21 = 180;
  - Level 25 = 220.
- **Match XP** (`RewardService.Compute`):
  - In a bot-filled match (fewer than 2 real players at the start): (30 + 40 for a win + 3 per bot kill) × mode.
  - Against a real opponent: (30 + 15 per real kill + 100 for a counted win) × mode, plus bot kills.
  - Mode multipliers: Bed Wars 1.5, Sky Wars 1.25, Duels 0.75, the rest 1.
  - VIP adds ×1.1.
- **Assumption (no telemetry):** about 12-17 XP per minute including lobby time, so 700-1,000 XP an hour. For example, a bot Bed Wars match of about 8 minutes gives about 87 XP, and a Duel of about 2.5 minutes about 39 XP.
- **Play time:**
  - "Median": about 15 minutes a day (9.8-minute sessions × 1.56 a day, from market-2026-09.md).
  - "Engaged": 1 hour a day.

**T4. Free Gems by player type.**

| Player | Week 1 | Month 1 | First Gem Chest (100) | First Kit (220) |
|---|---|---|---|---|
| Median, ~15 min a day | 15-40 | 60-90 | 5-7 weeks (Level 13) | 3-6 months |
| Engaged, 1 h a day | 60-90 | 175-195 | 9-13 days | 3-6 weeks |

- Both rows assume about 20-40 Index Gems in month 1.
- The first-Kit range runs from Level 21 (with 40 Index Gems) to Level 25 (levels only).
- After the first week, Gems come in lumps at every fifth level: about 5-30 a week for a median player and 30-50 for an engaged one.

**Problems, with numbers:**
- #1 [MEDIUM] **Premise:** the Starter Pack already gives 100 Gems. Adding Gems to it is a top-up, not a new feature.
- #2 [HIGH] **The near-miss after the Starter:**
  - Starter + Pouch (R$148) is 215, 5 short of a Kit.
  - Starter + 2 Handfuls (R$147) is 210, 10 short.
  - A Starter buyer who wants a Kit must spend R$148 more (Pouch + Handful) or R$199 (Sack or Champion).
  - Today the cheapest first Kit costs R$196-197 (4 Handfuls, Starter + 3 Handfuls, or Starter + Pouch + Handful).
- #3 [LOW] **The Handful buys nothing alone.** It only closes gaps. Two Handfuls (110 for R$98) are worse than one Pouch (115 for R$99).
- #4 [LOW] **R$99 cannot reach a Kit.** The Kit step jumps from R$99 to R$199.
- #5 [LOW] **The volume bonus is thin:** 1.12 → 1.25 Gems per Robux (+3.5%, +7.4%, +11.6% over the Handful). The Vault gives 20 more Gems than two Sacks for 1 more Robux.
- #6 [LOW] **Leftovers under 100 wait for free Gems:** Sack → Kit leaves 20, Champion → Kit 30, Vault → 2 Kits 60, Pouch → chest 15. Nothing costs under 100.
- #7 [LOW] **Kits are effectively paid.** The free path takes 3-6 months for a median player. That is fine for an outfit + title + an earnable class with the same stats. It also means the Starter → Kit path is how most players will ever get a Kit.
- #8 [LOW] **Sack + Handful (295, R$248) is 5 short of the weekly Emerald name or a Workshop Epic (both 300).** Near-misses cannot all be removed. This pass fixes the one on the first-payer path.
- #9 [MEDIUM] **No sales data.** Every effect on spending below is a hypothesis.

Not a defect: a Kit (an Epic outfit, an Epic title and the class) at 220 costs less than one Epic in the weekly Shop or the Workshop (300). That is what makes it a good anchor.

### 2. Options

**The rule behind all three.** Starter Gems = Kit price − 100. So after the Starter, the Kit button says "100 more Gems needed", and one Pouch (or about 9-13 days of engaged play) covers it. All three keep every Robux price, and none touches the Champion Bundle (its description is checked by C151).

| | Today | A (recommended) | B | C |
|---|---|---|---|---|
| Kit price | 220 | 220 | 240 | 200 |
| Starter Gems | 100 | 120 | 140 | 100 |
| Gem packs, Champion, Robux prices | | unchanged | unchanged | unchanged |
| After the Starter, the Kit button says | 120 more | 100 more | 100 more | 100 more |
| Starter + Pouch (R$148) | 5 short | Kit + 15 | Kit + 15 | Kit + 15 |
| One Sack (R$199) | Kit + 20 | Kit + 20 | Kit, 0 left | Kit + 40 |
| One Vault (R$399) | 2 Kits + 60 | 2 Kits + 60 | 2 Kits + 20 | 2 Kits + a chest, 0 left |
| Champion (R$199) | Kit + 30 | Kit + 30 | Kit + 10 | Kit + 50 |
| All 8 Kits, at the Vault rate | 1,760 Gems ≈ R$1,400 | same | 1,920 ≈ R$1,530 | 1,600 ≈ R$1,280 |
| Free first Kit, engaged / median | 3-6 wk / 3-6 mo | same | 4.5-9 wk / 4-8 mo | 3-6 wk / 3-6 mo (about 10% sooner with Index Gems) |
| Starter + play to a Kit, engaged / median | 12-17 / 48-68 days | 9-13 / 36-51 days | 9-13 / 36-51 days | 9-13 / 36-51 days |
| Creator Hub edits | | Starter description | Starter description | none |
| Earlier buyers | | Starter buyers got 20 fewer | Starter buyers got 40 fewer; no Kit buyer exists | none |

**Option A: Starter top-up (recommended).**

| Product | R$ | Gems | Buys |
|---|---|---|---|
| Handful | 49 | 55 | nothing alone; closes a gap of up to 55 |
| Pouch | 99 | 115 | 1 chest + 15. With the Starter: 1 Kit + 15 |
| Sack | 199 | 240 | 1 Kit + 20, or 2 chests + 40 |
| Vault | 399 | 500 | 2 Kits + 60, or the Tank, or 5 chests |
| Starter (once) | 49 | **120** | 1 chest + 20, cape, title. With 2 Handfuls: 1 Kit + 10 |
| Champion (once) | 199 | 250 | 1 Kit + 30, hat, cape. With the Starter: 1 Kit + 1 chest + 50 |

- **Free time-to-Kit:** unchanged. A Starter buyer reaches a Kit by play in 9-13 days (engaged), down from 12-17.
- **Risks:**
  - Earlier Starter buyers got 100 Gems, 20 fewer than new buyers (about R$17 at Pouch rates). There is no make-good tool: ClassKitService.Reconcile never adds Gems, by rule. The buyer count is unknown, and the Game Master reads it on Creator Hub before you answer P3.
  - The cheapest first Kit drops from R$196-197 to R$148. That is a bet that more Starter buyers make a second purchase.
  - Managed pricing: no Robux price changes, so there is no interplay with it.

**Option B: one Sack is one Kit.**

| Product | R$ | Gems | Buys |
|---|---|---|---|
| Handful | 49 | 55 | nothing alone |
| Pouch | 99 | 115 | 1 chest + 15. With the Starter: 1 Kit + 15 |
| Sack | 199 | 240 | exactly 1 Kit, or 2 chests + 40 |
| Vault | 399 | 500 | 2 Kits + 20, or the Tank, or 5 chests |
| Starter (once) | 49 | **140** | 1 chest + 40, cape, title. With 2 Handfuls: 1 Kit + 10 |
| Champion (once) | 199 | 250 | 1 Kit + 10, hat, cape. With the Starter: 1 Kit + 1 chest + 50 |

- **Gain:** this is the cleanest phone story: "Gem Sack = a Kit". Kit buyers who come back pay about 9% more.
- **Risks:**
  - It overrides your 2026-11-11 "220 gems per kit". No live buyer is affected, because no Kit has ever been on sale.
  - Free players wait longer for a Kit (a free Kit costs 240 instead of 220; it comes at Level 25 with 40 Index Gems, or Level 29 from levels alone).
  - Earlier Starter buyers get 40 fewer Gems than new buyers.
  - The 220-dependent texts change to 240 (section 4).

**Option C: cheaper Kits.**

| Product | R$ | Gems | Buys |
|---|---|---|---|
| Handful | 49 | 55 | nothing alone |
| Pouch | 99 | 115 | 1 chest + 15. With the Starter: 1 Kit + 15 |
| Sack | 199 | 240 | 1 Kit + 40, or 2 chests + 40 |
| Vault | 399 | 500 | 2 Kits + 1 chest exactly, or the Tank. With the Starter: 3 Kits exactly |
| Starter (once) | 49 | 100 | 1 chest, cape, title. With 2 Handfuls: 1 Kit + 10 |
| Champion (once) | 199 | 250 | 1 Kit + 50 |

- **Gain:** no product edit and no earlier buyer affected.
- **Risks:**
  - Each Kit brings in 9% fewer Gems; buying all 8 costs about R$120 less.
  - A whole Kit costs the same as the weekly Knight Cape (200).
  - Levels alone still take until Level 25, because Level 24 gives 195 Gems.

**Considered and not proposed:**
- **A Starter that alone buys a Kit** (220+ Gems for R$49, 4.5 Gems per Robux). It would make every new player's first Kit cost R$49 and undercut the Sack. That is too large a cut with no data.
- **Bigger repeatable packs** (for example a Vault of 540, which is 2 Kits + a chest). That is a permanent price cut on repeat buys; all 8 Kits would cost about R$100 less.
- **Any new Robux price.** You set R$399 as the ceiling and said "cheaper", and managed pricing already tunes regional prices.
- **More Gems in the Champion Bundle.** It is already the best per-Robux deal at a repeat price.

**Recommendation: A.**
1. It is your own example, done at the exact size that removes defect #2.
2. It keeps your 220 Kit and every repeatable price, so it is not a hidden cut for repeat buyers or collectors (all 8 Kits stay at about R$1,400).
3. The Starter sits at the typical payer's whole spend (median ARPPU is about R$56). The step after it is where a second purchase is won or lost. A makes that step one Pouch.
4. It is one gated config change and one description edit, and no check constant changes.
5. With no sales data, the smallest change is the one we can read cleanly. After Release 2, read Creator Hub's developer-product sales at 2 and 4 weeks. The number to watch is how often a Pouch follows a Starter. If it rarely does, B is the next step.

### 3. Odds

**Recommendation O1: leave the chests exactly as approved on 2026-11-16 (ask 67).** That covers prices, rarity weights, pity, duplicate refunds and the Workshop prices.
- The numbers on each chest card (its tier odds and pity) do not change. The thinning of single items (Slice 12 R1) is the honest result of more items, and the every-item sheet shows it exactly.
- The new spend in Release 2 (the Kits and the Champion Bundle) is fixed-price and does not depend on chest odds.
- Raising odds later is easy. Lowering them after players have bought is not.
- No check changes.

| Chest | Most likely single item | Least likely single item | Tier line on the card | Pity |
|---|---|---|---|---|
| Wood, 250 Gold | each Common 5.1667% | each Epic 0.6000% | C 62 / U 26 / R 9 / E 3 | Epic or better within 40 |
| Gem, 100 Gems | each Uncommon 7.0000% | each Mythic 0.1667% | U 35 / R 38 / E 19 / L 6.5 / M 1.5 | Legendary or better within 50 (at the pity open: L 81.25%, M 18.75%) |

**Alternative O2: soften the Gem Chest top.** Only if you answer "soften" to P2. The Wood Chest is unchanged.
- `Crates.Rows.Gem.Odds = { Uncommon = 32, Rare = 38, Epic = 19, Legendary = 8.5, Mythic = 2.5 }` (sums to 100).
- Per item:
  - Uncommon 6.4000%
  - Rare 2.9231%
  - Epic 1.4615%
  - Legendary 0.6538% (0.5000 today; 0.9286 at v620)
  - Mythic 0.2778% (0.1667 today; 0.3750 at v620)
- Per-item odds still fall with rarity.
- Legendary or better rises from 8.0% to 11.0%. At the pity open: L 77.27%, M 22.73%.
- Refunds for a full collector go from 28.95 to 33.15 Gems per 100-Gem open.
- Where it goes: one line in the SLICE12_LOOT block (`crates.Rows.Gem.Odds = …`). The live chest then keeps today's odds until K3b.
- Checks that change:
  - C135 APPROVED_ODDS: 27 Gem rows (5 Uncommon 7.0000 → 6.4000, 13 Legendary 0.5000 → 0.6538, 9 Mythic 0.1667 → 0.2778);
  - rerun C135 12/12 and C28 (it reads config; no constant change);
  - tools/kit/check_pool_board.py frozen table, and the s12 pool board page if it is reused.
- Unchanged: C27 (Wood), C29 (price 100), LiveParity (it runs on its frozen V620_CRATES copy).

### 4. Changes

#### 4a. Config rows (MetaConfig, `ReplicatedStorage.Shared.MetaConfig`)

**Option A** (with P2 = keep):
1. **New block** `R2_PRICING`, placed after the SLICE12_LOOT block's closing `end` and before `for _, row in COSMETICS do`:
```lua
-- R2_PRICING (reports/v1/roblox-architect-pricing-pass.md, option A; Aiden <date>, P1 "A"): Release 2's Starter Pack
-- amount, Studio only until K3b (Theme.KitArt), so live keeps 100 Gems until the Release 2 publish. Desc, Gems and
-- the Creator Hub description of developer product 3727584925 must name the same number.
if Theme.KitArt.Enabled then
	local starter = Meta.Products.Packs.Starter
	starter.Gems = 120
	starter.Desc = "120 Gems, a cape and a title. One per account."
end
```
2. **In SLICE12_LOOT:** `Meta.Workshop` `Placeholder = true` → `false`. This is bookkeeping: nothing reads it. The values are your ask-70 answer, confirmed unchanged.
3. **Header PRICING comment:** add one line, "R2 pricing pass (Aiden <date>): Starter Pack 120 Gems from Release 2; Kits 220, Gem packs, Champion Bundle, chests, odds and Workshop unchanged". Also change "flagged Placeholder until the R2 pricing pass" to "confirmed in the R2 pricing pass".
4. **Everything else in MetaConfig is unchanged.** The Starter row itself keeps `Gems = 100`, so a switch-off boot and the live game read today's value.

**Option B:**
- In R2_PRICING: `starter.Gems = 140` and `starter.Desc = "140 Gems, a cape and a title. One per account."`.
- The 8 literals `GemPrice = 220` → `GemPrice = 240`, one per `ClassKit_<Class>` row. They are ungated because they are inert until GemEnabled turns on at K3b.
- The header and Kit-row comments change "220 Gems each" to 240.

**Option C:**
- The 8 literals `GemPrice = 220` → `GemPrice = 200`.
- No Starter lines and no R2_PRICING block.
- Comments as in B.

**With P2 = soften:** add `crates.Rows.Gem.Odds = { Uncommon = 32, Rare = 38, Epic = 19, Legendary = 8.5, Mythic = 2.5 }` inside SLICE12_LOOT, and leave `Workshop.Placeholder` as is.

**Optional (recommended), MetaHarness C46** (`ServerStorage.VoxelTest.MetaHarness`, Studio only). Add one guard after part (a), so the row's text and its grant can never drift:
```lua
-- (e) The row says what it gives: its Desc starts with its Gems.
if type(pack.Desc) ~= "string" or pack.Desc:find(string.format("%d Gems", pack.Gems), 1, true) ~= 1 then
	fail("desc " .. tostring(pack.Desc))
end
```

**Unchanged in every option:** ReceiptService (it reads `pack.Gems` at grant time), StoreService, ClassKitService, MetaUI, Wardrobe, KitHarness code, LootHarness, CrateService, PolicyGate, IndexService, RewardService and Progression. There is no new remote.

**Schema impact: none.**
- Gems is an existing number field. Prices and grant amounts live in config.
- No new profile field or Owned id.
- Schema v3 hash ac396a5502ad4479 is unchanged, so S2 stays quiet.

#### 4b. Developer products on Creator Hub (your Chrome; Claude only with your OK on each save)

**Read-only, before any write (Game Master):**
- the current descriptions of all six developer products;
- the Starter Pack's sales count (this is what P3 depends on);
- the Managed Pricing tab, for any scheduled price test on the Starter. Roblox gives at least 7 days' notice, and low-traffic items may be below the test threshold. If a test is scheduled, hold the description edit until it ends.

**Option A edit:** Starter Pack 3727584925, description → "120 Gems, a cape and a title. One per account."
- Unchanged: price R$49, name, icon and managed pricing.
- Timing: after the Release 2 publish is verified (published-versions). The description must never promise more than the live game grants.
- Until the edit, it says 100 while new servers grant 120. That understates the grant, which is harmless. Old servers keep granting 100 and show "100 Gems" in their own Shop row.
- Read the result back through the developer-products v2 creator API, as for the Champion (ask 44).

**Option B:** the same edit, with 140.

**Option C:** no edit.

**Never in this pass:** the Champion Bundle description. C151 Price compares GetProductInfo's Description with the row's Desc.

#### 4c. Checks, harness constants and texts

| Item | A | B | C |
|---|---|---|---|
| C46 Starter (MetaHarness) | evidence reads "live +120 race +240"; no constant; optional guard (e) | +140 / +280 | unchanged |
| C150 Kits (KitHarness) | unchanged | no constant (it reads GemPrice; FUNDS_GEMS 100 and START_GEMS 1000 still valid); comment "short 120" → 140 | same, with 100 |
| K3 walkthrough expectations used at K3b | unchanged | GemButton "240 Gems", Gems 760 after the Builder buy, "140 more Gems needed", kitGemPath "bought ClassKit_Knight for 240 Gems" | 200 / 800 / "100 more" / "for 200 Gems" |
| C151 Champion (KitHarness) | unchanged | unchanged | unchanged |
| C135 APPROVED_POOLS / ODDS / WORKSHOP (LootHarness) | unchanged (O1) | unchanged | unchanged |
| C27 / C28 / C29 / C31 / C47 (MetaHarness) | unchanged | unchanged | unchanged |
| K3b preflight text assertion (Game Master, on the mirror) | adds the two R2_PRICING Starter lines, `GemPrice = 220` ×8, Champion `Gems = 250` | `GemPrice = 240` ×8, Starter 140 | `GemPrice = 200` ×8 |
| Release 2 live_publish ask text ("220 Gems each") | unchanged | 240 | 200 |

With O2: also C135 APPROVED_ODDS (27 Gem rows), a C28 rerun and check_pool_board.py (section 3).

### 5. K3b interplay and the Release 2 board

**What must be true at the K3b flip:**
1. **Asks answered and the change saved.** P1-P4 are answered. The answered change is applied, reviewed, mirrored, mirror-gate PASS and saved by you before the K3b change starts.
   - R2_PRICING is inert live (Theme.KitArt off), and the B/C Kit literals are inert until GemEnabled turns on.
   - So K3b's own diff stays exactly what the K3 spec asserts: the 9 sale values plus the two Theme lines.
2. **One Kit price for all eight.** The preflight text assertion gains `GemPrice = <P>` ×8 and, for A or B, the two Starter lines. Any other combination: STOP.
3. **The Champion row is unchanged:**
   - Gems 250;
   - Desc "250 Gems, the Champion Hat and the Champion Cape. One per account.";
   - ProductId 3730470072.
4. **C150 uses the answered price.** The K3b chain's C150 run takes its labels, Gems after buys, "N more Gems needed" and kitGemPath evidence from the answered price.
5. **If P2 = soften:** the new weights are in SLICE12_LOOT, APPROVED_ODDS is updated, and C135 12/12 and C28 pass before K3b.
6. **The Release 2 live_publish ask** names the final prices.
7. **After your Release 2 Alt+P and the published-versions check:** the P4 description edit, then the read-back.

**What the Release 2 board must show** (one phone screen, read from MetaConfig in Studio after the change, not copied from this document):
- the six Robux products, each with base Robux, Gems and the "buys" line from the chosen option's table;
- "Class Kits: <P> Gems each, Gems only; the Tank Kit needs the Tank (500 Gems)";
- the Champion Bundle line;
- both chests, each with:
  - its price, tier odds and pity as on the card;
  - the most and least likely single item (Wood 5.17% / 0.60%; Gem 7.00% / 0.17%);
  - "odds unchanged in Release 2", or O2's numbers;
- the weekly Gem offers (150 / 200 / 300) and one Workshop line (only where chests are closed);
- one line "What changed in the pricing pass: Starter Pack 100 → 120 Gems; nothing else" (or B / C);
- one line for free Gems: "5 a level, +20 every fifth level, plus Index pages".

## Data Flow and Config (new rows only)

No new remote. These flows stay as they are:
- `Store_PromptProduct(key)` prompts only, and `ReceiptService.Process` is the one grant (pack.Gems + Owns, idempotent ledger).
- `ClassKit_Buy(kitKey)`: ClassKitService charges GemPrice (rate gap 1 s).
- `Store_Buy` and `Crate_Open` are untouched.

Server → client: the existing `Meta_Result "Bought"` and Profile_Sync.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Products.Packs.Starter.Gems, set in R2_PRICING (Theme.KitArt on) | number | A 120 / B 140 / C not set (live stays 100 until K3b) | ReceiptService.GrantOps, MetaUI (Rewards toast), MetaHarness C46 | the Starter leaves its buyer 100 Gems short of a Kit |
| Products.Packs.Starter.Desc, set in R2_PRICING | string | "120 Gems, a cape and a title. One per account." (B: 140) | MetaUI `StarterPackRow.Description` | the row says what it gives |
| Products.Packs.ClassKit_<Class>.GemPrice ×8 (B or C, value change) | number | 240 / 200 | ClassKitService, MetaUI, Wardrobe, Shared.ClassKits, KitHarness | one Kit price |
| Workshop.Placeholder (value change, P2 keep) | boolean | false | nothing (bookkeeping) | ask-70 prices confirmed |
| Crates.Rows.Gem.Odds (P2 soften only, in SLICE12_LOOT) | table | { Uncommon 32, Rare 38, Epic 19, Legendary 8.5, Mythic 2.5 } | CrateService, LootRules, MetaUI, harnesses | softer Gem top |

## Existing System Interactions
- **ReceiptService:** unchanged.
  - A Starter receipt pays 120 on servers with KitArt on and 100 on servers without.
  - A raced second Starter receipt pays its Gems again by design, so Robux is never eaten.
  - A pending receipt across the Release 2 publish is paid by whichever server processes it, at that server's row.
- **StoreService:** PackRefusal and the Starter's one-per-account flag (`Title_Starter`) are unchanged. The Kits still refuse Robux ("disabled").
- **MetaUI:** everything follows config:
  - the Starter row text comes from Desc;
  - pack cards from Gems (`AmountFormat`);
  - Kit buttons from GemPrice ("%d Gems");
  - the short notice from GemPrice minus the wallet.
  - Prices are already read live per player: ask 45 showed your Plus price 160 for the R$199 bundle.
  - LOW: Roblox's regional-pricing page now names `GetProductInfoAsync`, while MetaUI calls `GetProductInfo`. It works today, and this pass does not change it.
- **ClassKitService / Shared.ClassKits / Wardrobe:** GemPrice is read at buy and render time. The Champion still shows after any purchase, the Starter included.
- **PassService:** `Pass_Starter` is unchanged.
- **CrateService / LootRules / PolicyGate:** untouched under O1. Restricted players keep the Workshop. Their Starter's 120 Gems buy a Kit with a Pouch.
- **IndexService / RewardService / Progression:** untouched, so the free rate in T4 holds.
- **Studio ShopPreview:** PreviewRobux 49 is unchanged.
- **Edge cases:**
  - A player who owns the Starter sees no row and nothing changes for them.
  - A Studio switch-off boot reads 100. C46 there reads +100.

## Build Order
1. **You answer P1-P4.**
2. **Game Master, read-only on Creator Hub:** the six descriptions, the Starter's sales count and the Managed Pricing schedule. Report the sales count next to P3.
3. **luau-scripter, offline prep then Studio Edit:** the MetaConfig change for the answered option, and the optional C46 guard. Read back each change byte-exact.
4. **luau-reviewer:** diff-only review.
5. **Game Master:** mirror and mirror-gate (the diff shows only these lines; schema v3 unchanged).
6. **The walkthrough below** (ask P5's session). Then you save; the Game Master files the save ask when ready, as with asks 74 and 75.
7. **The Release 2 board** (section 5).
8. **K3b,** as specified, plus the new preflight lines.
9. **After the verified Release 2 publish:** the Starter description edit (P4), read back.
10. **Measurement:** the Game Master adds `R2-PRICING-REVIEW` to next_planned. At 2 and 4 weeks it reads the Creator Hub developer-product sales (Starter, Pouch, Sack, Vault, Champion) and reports to you how often a Pouch follows a Starter.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| all | 0 | config only |

Total: 2012 of 5000, unchanged. Scripts stay at 155: MetaConfig is modified, and MetaHarness only if the guard is taken.

## PLAY-TEST WALKTHROUGH
**Goal:** in one Studio play session on the reviewed build for the answered option (A shown), prove that the Shop shows the chosen ladder and the server pays and charges exactly it:
- a Starter Pack receipt adds exactly 120 Gems per receipt;
- every Gem pack card shows its unchanged amount;
- a Class Kit bought with Gems by a real click costs exactly 220.

**Proof:**
- `Players.<name>` attribute `Gems` = 780 (kitBegin's 1,000 − 220) and attribute `Pass_ClassKit_Builder` = true, within 5 s of step 10's click; and
- `ServerStorage.VoxelTest` attribute `Check_C46` = true from step 4, with evidence holding "live +120 race +240".
- Read it with execute_luau, datamodel "Server": `local p = game:GetService("Players"):GetPlayers()[1]; local t = game:GetService("ServerStorage").VoxelTest; return tostring(p:GetAttribute("Gems")) .. " " .. tostring(p:GetAttribute("Pass_ClassKit_Builder")) .. " " .. tostring(t:GetAttribute("Check_C46"))`. Expected: "780 true true".

**For B or C, substitute these values:**

| Reading | A | B | C |
|---|---|---|---|
| Steps 0 and 7, Starter text | "120 Gems, a cape and a title. One per account." | "140 Gems, …" | "100 Gems, …" (no R2_PRICING lines) |
| Step 0, Kit literals | `GemPrice = 220` ×8 | 240 ×8 | 200 ×8 |
| Step 4, C46 evidence | live +120 race +240 | +140 / +280 | +100 / +200 |
| Step 9, GemButton | "220 Gems" | "240 Gems" | "200 Gems" |
| Step 10 and Proof, Gems | 780 | 760 | 800 |
| Step 11, evidence | "for 220 Gems" | "for 240 Gems" | "for 200 Gems" |

**Controls:**
- E on the StationPrompt of the HubStation-tagged part whose attribute Station is "Shop" (Workspace.Map.ShopStall), sent by user_keyboard_input.
- Q or Backspace closes the open panel.
- Left click by user_mouse_input, `instance_path` in the form "LocalPlayer.PlayerGui.HubPanels…".
- Mouse wheel over `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Body.Scroll` brings a card into view. Setting CanvasPosition in a Client chunk instead is a transport: report it as one.
- No Studio shortcuts through user_keyboard_input.

**Hazards per zone:**
- Workspace.Map (the hub town): none. There is no combat, and dying here is not expected.
- Step 11 (kitGemPath) starts a harness Duels match with one idle bot. The character leaving for the arena and coming back is expected. Send no input during it.

**Preconditions:**
- No game running in front on the PC.
- Studio drawing: Client RenderStepped > 0 over 1 s.
- `ServerStorage` attribute DevPlayLock is nil in Edit. Claim it as "pricing-check <os.time()>" before play and clear it after stop.
- The reviewed change is applied and mirrored.
- No TestCall, AgentHelpers or WardrobeClone is left from an earlier run.

**Rules for every step:**
- **Harness call** (Server chunk): `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<command>", <args or {}>))`.
- **Lag:** re-read for up to 5 s before calling a value wrong.
- **Button text** is in the button's child Label. Compare case-insensitively.

**Steps:**
0. **Edit, before play.** Read `ReplicatedStorage.Shared.MetaConfig.Source` as text with a plain find (an Edit-mode require may be cached). Expect:
   - `starter.Gems = 120` and `starter.Desc = "120 Gems, a cape and a title. One per account."` once each, inside the R2_PRICING block under `if Theme.KitArt.Enabled then`;
   - the Starter row itself still `Gems = 100`;
   - `GemPrice = 220` eight times;
   - the Bundle_Champion block with `Gems = 250` and `ProductId = 3730470072`.
1. **Start play** (`start_stop_play`, is_start true).
   - `get_studio_state` lists Server and Client.
   - Client RenderStepped > 0.
   - The player attribute `ProfileLoaded` is true within 30 s.
   - The console shows no error.
2. **metaPing.** Server: `metaPing`. Expect ok true, profileLoaded true, schema 3.
3. **Snapshot.** Server: `metaGrant { snapshot = true }`. Expect ok true.
4. **C46.**
   - Server: `check { id = "C46" }`. Expect pass true and evidence "ledger granted/already/granted live +120 race +240 …".
   - Then `metaGrant { restore = true }`. Expect ok true. (C46 leaves its Gems behind when the profile already owned the Starter; the restore removes them.)
5. **ShopPreview, if needed.** Server: if the player attribute `Pass_Starter` is true, set the player attribute `ShopPreview` true. This is Studio only: the Starter row then shows unowned and inert, priced at 49.
6. **Open the Shop.**
   - Client: read the position of the Station "Shop" part (Workspace.Map.ShopStall; an earlier run stood at (72, 203, -52)).
   - character_navigation there, then press E.
   - Expect `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Visible` true.
7. **Read the cards.** Client, inside ShopPanel, found by name:
   - `PackCard_GemPouch.Amount` reads "Gem Handful\n55 Gems";
   - `PackCard_GemSack.Amount` reads "Gem Pouch\n115 Gems";
   - `PackCard_GemChest.Amount` reads "Gem Sack\n240 Gems";
   - `PackCard_GemVault.Amount` reads "Gem Vault\n500 Gems";
   - each card's `BuyButton` Label digits equal `MarketplaceService:GetProductInfo(<id>, Enum.InfoType.Product).PriceInRobux`, read in the same chunk (ids 3723654605, 3723654827, 3723654956, 3723655047);
   - `StarterPackRow.Visible` is true;
   - `StarterPackRow.Description` reads "120 Gems, a cape and a title. One per account.";
   - `StarterPackRow.BuyButton` Label digits equal GetProductInfo(3727584925).PriceInRobux, or 49 under ShopPreview.
   - Press Q. Server: clear ShopPreview if step 5 set it.
8. **kitBegin,** with every panel closed. Server: `kitBegin`. Expect ok true, gems 1000. Player attributes: DevKitSale true, Gems 1000.
9. **The Kit cards.**
   - Press E at the Shop station. Expect KitsTitle and KitGrid visible, with 8 KitCards.
   - Bring `KitCard_Builder` into view.
   - Expect every `KitCard_<Id>.GemButton` Label to read "220 Gems". The Tank's button is inactive, with ClassLine "Needs the Tank class first".
10. **The real buy.**
    - Click `LocalPlayer.PlayerGui.HubPanels.ShopPanel.Body.Scroll.KitGrid.KitCard_Builder.GemButton` once.
    - 3 s later: Server `Gems` 780 and `Pass_ClassKit_Builder` true; Client GemButton Label "OWNED".
    - No Roblox purchase window appears.
    - Read the Proof.
11. **kitGemPath.**
    - Press Q.
    - Server: `kitGemPath`. Expect ok true, pass true, and evidence holding "bought ClassKit_Knight for 220 Gems". That proves the Gem price is charged once and the "short = GemPrice − 100" refusal.
    - The call returns after its Duels match ends; then the player attribute `Mode` is nil.
12. **kitEnd.**
    - Server: `kitEnd`. Expect ok true and restore.ok true.
    - DevKitSale is nil; `Pass_ClassKit_Builder` and `Pass_ClassKit_Knight` are not true; Gems are back at the snapshot.
13. **Stop.**
    - Stop play (is_start false); `get_studio_state` shows Edit.
    - Clear DevPlayLock.
    - No TestCall, AgentHelpers or WardrobeClone remains.

**Abort if:**
- a Roblox purchase window appears (no step prompts Robux);
- C46 fails, or its live delta is not the Starter value;
- a pack Amount or the Starter Description differs from the table, or a BuyButton's digits differ from GetProductInfo once it has answered;
- the Builder buy charges anything other than the GemPrice, or charges twice;
- structure is missing: `ReplicatedStorage.Remotes.ClassKit_Buy` is missing or not a RemoteEvent, or `ShopPanel.Body.Scroll.KitGrid` or a KitCard is missing;
- there is an error from MetaUI, StoreService, ClassKitService, ReceiptService or a harness, or a second ProcessReceipt appears;
- kitBegin returns ok false (run kitEnd, stop and report "Studio store not cleaned");
- the gate reports S2.

Not an abort: a lagging read, or GetProductInfo still loading (re-read for 5 s).

## Risk Areas
- **[MEDIUM] No sales data, so the effect on spending is unproven.**
  - Mitigation: the smallest change (A), behind the K3b switch, with the read at 2 and 4 weeks (build step 10).
- **[MEDIUM] Text and grant drift** (a description promising more or less than the grant).
  - Mitigations:
    - Desc and Gems live in one block;
    - the preflight assertion;
    - the optional C46 guard (e);
    - the Creator Hub edit only after the publish, never before.
- **[LOW] Earlier Starter buyers got 100.**
  - Mitigations:
    - the Game Master reads the count first;
    - Reconcile never adds Gems;
    - a make-good would be new code and a separate TYPE C (P3).
- **[LOW] A managed-pricing test on the Starter while its contents change.**
  - Mitigation: read the Managed Pricing schedule first (Roblox gives at least 7 days' notice). No option changes a Robux price.
- **[LOW] Aiden publishes on sight.**
  - Mitigations:
    - R2_PRICING is gated on Theme.KitArt;
    - the B/C Kit literals are inert until GemEnabled turns on;
    - an early Alt+P therefore changes nothing a live player can buy.
- **[LOW] "Get Gems" does not point at the smallest pack that covers the gap.**
  - A later TYPE C candidate: MetaUI only, no remote. Highlight the cheapest pack at or above the shortfall.
- **[LOW] GetProductInfo vs GetProductInfoAsync naming** in Roblox's docs. It works today, as asks 45 and C151 proved.
- **[MEDIUM, B only] It overrides your 220 and slows free Kits.**
- **[MEDIUM, C only] 9% fewer Gems per Kit.**

**Sources** (public Roblox facts):
- managed pricing: regional prices are bound to 30-100% of the default price, with item-level opt-out at any time: https://create.roblox.com/docs/production/monetization/managed-pricing
- regional pricing: display the price with GetProductInfoAsync: https://create.roblox.com/docs/production/monetization/regional-pricing
- benchmarks: T-Interactive/docs/research/market-2026-09.md

## WAITING ON AIDEN
- { "gate": "pricing", "ask": "P1 Pricing pass ladder (roblox-architect-pricing-pass.md): A = Starter Pack 100 -> 120 Gems and nothing else (recommended: Starter + Gem Pouch then buys a Kit); B = Kits 240 Gems and Starter 140 (one Gem Sack = one Kit); C = Kits 200 Gems; or keep today. Answer A, B, C or keep.", "since": "2026-11-18" }
- { "gate": "pricing", "ask": "P2 Chests and Workshop: keep both chest prices (250 Gold, 100 Gems), rarity odds, pity, duplicate refunds and the Workshop prices exactly as approved on 2026-11-16 (recommended), or soften the Gem Chest top to Legendary 8.5% and Mythic 2.5% (Uncommon 32%)? Answer keep or soften.", "since": "2026-11-18" }
- { "gate": "pricing", "ask": "P3 Only for A or B: earlier Starter Pack buyers keep the 100 Gems they got, with no make-good (recommended; a make-good needs new code; the Game Master reads the Starter's sales count on Creator Hub first and tells you). Answer yes or make-good.", "since": "2026-11-18" }
- { "gate": "pricing", "ask": "P4 Product edit, only for A or B: after the Release 2 publish, OK for Claude to change the Starter Pack's Creator Hub description to \"120 Gems, a cape and a title. One per account.\" (B: 140) in your Chrome, with your OK on the save? Price R$49, name, icon and managed pricing stay as they are. Answer yes or no.", "since": "2026-11-18" }
- { "gate": "studio_ui", "ask": "P5 Only if you pick A, B or C: about 20 minutes with no game open on the PC and the display awake for the pricing check in Studio (the Starter receipt check C46, the Shop's pack and Starter labels, one Kit bought with test Gems). Claude drives Studio, nothing for you to click; then you save. Answer yes.", "since": "2026-11-18" }

ARCHITECTURE COMPLETE

---
GAME MASTER VERIFICATION (2026-11-18, against src-mirror = Studio, 155 / 2611656116):
- MetaConfig Products.Packs.Starter: Gems = 100, Desc "100 Gems, a cape and a title. One per account.", ProductId 3727584925, Owns Cape_Starter + Title_Starter: confirmed.
- Gem packs Gems = 55 / 115 / 240 / 500; Champion Gems = 250; GemPrice = 220 on all 8 Kit rows: confirmed. Robux prices and product ids match state.json products.
- Progression.LevelReward: LevelUpGems 5, MilestoneEvery 5, MilestoneGems 20: confirmed.
- Completeness: header, HOOK, ORIGINALITY CHECK PASS, CONTENT LABEL TARGET (Mild, as declared), KITS USED, PART BUDGET, PLAY-TEST WALKTHROUGH with the proving attributes, ARCHITECTURE COMPLETE: present.
- DECISION: accepted; the asks P1-P5 go to Aiden as asks 76-80 on one decision page.
