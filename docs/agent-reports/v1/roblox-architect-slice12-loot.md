# VOXELWARS WARDROBE SLICE 12 LOOT — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), feature Slice 12 Loot | Studio: not provided (read-only run, no MCP; src-mirror = Studio at 6f2a8a8a, 152 scripts, mirror-gate PASS, Slice 11 applied) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md
Architecture: on disk under T-Interactive/games/voxelwars/: architecture.md (on disk this is the bots document; the meta it was named for, meaning chests, crates, pity, Index and PolicyGate, is architecture-hub.md, which I read), architecture-wardrobe.md, reports/v1/roblox-architect-wardrobe-s10.md with game-master-s10-amendments.md, reports/v1/roblox-architect-slice11-vfx.md (its "What Slice 12 must add" list is binding), reports/v1/roblox-architect-class-kits.md with game-master-class-kits-amendments.md | Task: TYPE C. Specify Slice 12 so that luau-scripter, experience-designer and roblox-playtester can build and prove it, and so that Aiden can approve the pool table and odds as one page.
Task type: C-SYSTEMIC | Genre: VoxelWars, the existing game (Bed Wars and other modes; the hub, chests, Index, Locker and dressing room)
Feature: Slice 12, Loot (plan typed-imagining-dragon.md Part B row 12 and C135; Slice 11's "What Slice 12 must add")
HOOK: Every chest now holds the new hats, capes, kill effects, auras, win effects and trails (Wood 43 items, Gem 53), each item's exact chance is one tap away on the chest, a won effect plays for real in the chest reveal, and where regional rules close the chests the Workshop sells every item at a fixed price.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle Slice 11 (roblox-architect-slice11-vfx.md), which carried it from Slice 10 (roblox-architect-wardrobe-s10.md). This feature changes no loop, metadata or place structure.
CONTENT LABEL TARGET: 16+ declared
KITS USED: none
PART BUDGET: 2012 Workspace BaseParts, unchanged (+0; hard limit 5000; actual before this cycle 2012 per the Slice 11 spec and state.json; the Game Master re-reads the count in Edit before the build)

Paths are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`. Find code by string, never by line number (KNOWN GOTCHAS).

## Overview

Slice 12 does six things:
1. It puts Slice 10's 16 hats and capes and Slice 11's 21 effects into the chests, using one P-table block in MetaConfig.
2. It shows every item's exact chance where the chest is sold.
3. It adds the Index pages for Kill Effect, Aura and Win Effect, with Index totals the code works out.
4. It plays a won effect in the chest reveal.
5. It opens a Workshop that sells items directly to players whose chests are closed by PolicyService.
6. It builds the seasonal-crate mechanism (a Season window on server time, its own pity, Season Index pages), proven with a Studio fixture.

Every path stays behind the Release 2 switches until K3b. The live game's pools and odds keep exactly today's behaviour: C135 LiveParity proves the shared logic, and the preflight switch-off boot proves load-time absence.

**Scope cut (minimum complete version):** no seasonal content exists yet and no seasonal art is made. Slice 12 ships the season mechanism on the server, in config and in the Index, proven by a fixture. The seasonal chest's client card, its countdown and its chest model ship with the first seasonal set as their own TYPE C. My Release 2 proposal is S0: no seasonal chest (WAITING ON AIDEN).

**Findings (luau-notes issue format, short):**
- #1 [MEDIUM] **The policy reading differs between the plan and the code.**
  - Location: src-mirror/ServerScriptService/Server/Services/CrateService.luau header, and PassService header.
  - Expected: state.json decision 2026-11-09 says: "where PolicyService restricts paid random items or does not answer, both chests are blocked and a Workshop sells the items directly".
  - Actual: the live code closes only the Gem Chest there. The Wood Chest stays open because both passes have their perks off there, so no Robux reaches Gold.
  - Impact: restricted players today can roll the Wood Chest and have no source at all for Gem-only items.
  - Fix: architect. Slice 12 follows the approved reading behind the switch (`Wood.PolicyBlocked = true`). The Workshop rule works under either reading. Aiden confirms (WAITING ON AIDEN).
- #2 [HIGH if built naively] **The Workshop could open while the policy is still loading.**
  - Location: PolicyGate.CanBuyRandomItem.
  - Actual: it returns false while the policy is still loading (cache nil).
  - Impact: a Workshop gated on "not allowed" would sell fixed-price Mythics to every player in their first seconds after joining.
  - Fix: luau-scripter. Add `PolicyGate.IsKnown`. The Workshop requires a known restricted answer. An error counts as known and restricted, so it fails closed for chests and the Workshop then serves that player.
- #3 [MEDIUM] **An empty Index page pays out.**
  - Location: IndexService claim, `Progression.IndexThreshold(0, tier) = 0`.
  - Impact: a page with no entries (a Season page before its rows, or a config slip) would pay its Gems for 0 found.
  - Fix: luau-scripter. Add `LootRules.IndexListed`: a page must be non-empty and, for a Season page, its season must have started.
- #4 [MEDIUM] **Thin tiers if the boards' proposals are combined as drawn** (W0 spec section 6 + F0 spec section 10).
  - The Wood Epic tier would keep 2 items. Each would be 1.5% per open, more likely than any single Wood Rare (0.69%), and a Wood pity reward would be a duplicate after the second Epic.
  - The Gem Uncommon tier would keep 2 items at 17.5% each, so 35% of Gem opens would be refunds once both are owned.
  - Fix: architect. The P table puts the 3 new Uncommon wear rows in both chests and the 3 new Epic wear rows in both chests, so no tier has fewer than 5 items.
- #5 [MEDIUM] **No Outfit page by the house rule.**
  - The 8 class outfits are Kit-only (Aiden 2026-11-11). ProductOnly rows have "no chest, store offer or Index page" (MetaConfig CosmeticRow comment).
  - The plan's Outfit page predates that decision.
  - Fix: Aiden. O1 (no page, proposed) or O2 (a page of its own, kept out of All). The code supports both from config.
- #6 [LOW] **C52 noCell in Studio** lists the 21 Slice 11 `Cos_<id>` keys (C52 was not in Slice 11's reruns). It returns to 0 with atlas-v7.
- #7 [LOW] **Expanded pages read "Page complete".** A player who claimed tier 2 of the 5-item Head page would read "Page complete" at 5 / 15 found. The new copy reads "Rewards claimed" instead.
- #8 [LOW] **C123 Near** (WorldProbe) expects the Wood Chest to greet a restricted player. Under the approved reading it no longer greets. Update the expectation.
- #9 [LOW] **Goal chip.** "Open a Wood Chest" would show to a restricted player who cannot open it. HubStatusService skips it when the Wood Chest is blocked.

## Feature Scope
- **Flavour:** C-SYSTEMIC.
  - Code: shared, server, client, harness and probes.
  - Config rows: one gated block.
  - One UI chunk: hidden saved GUI.
  - One atlas image. No Workspace or zone change.
- **Agents, in order:**
  1. Aiden (the P gate).
  2. experience-designer: the atlas-v7 cells (no other reveal art; the reveal reuses Slice 11's templates).
  3. luau-scripter.
  4. luau-reviewer.
  5. ui-designer: step 4b polish of the ItemsSheet, visual only.
  6. roblox-playtester.
  7. computer-player.
  - Not needed: world-builder.
- **Actuals designed against:**
  - Workspace 2012 BaseParts.
  - Scripts 152 (6f2a8a8a).
  - StatsService schema v3, untouched.
  - Texture (roblox-playtester-s11-front.md): hub 109.21 MB, room peak 118.22, 8-player match about 110.5. Cutscene 134.8 is from E1 and must be re-measured.
- **Check number:** C135 (the plan's reservation). Its attribute is `LootMarks`.

## Feature Design

### Decisions
1. **One P-table block.** Pools for the 37 rows live in one gated MetaConfig block (`SLICE12_LOOT`), id → W / G / WG, mapping 1:1 to Aiden's page. The 46 live rows keep their pools byte for byte. Rarities stay in SLICE10_WEAR and SLICE11_FX; a glowing item moved below Epic is an art redo (Slice 10 R22).
2. **One shared rules module.** `Shared.LootRules` is pure. It holds pools, per-item odds, the open window, the policy block, the pity key, the Workshop offer, Index entries and the source audit. CrateService, StoreService, IndexService, HubStatusService, WardrobeRules and MetaUI all call it, so client display equals server roll by construction.
3. **Weights, pity, refunds and prices stay as today:**
   - Wood: 250 Gold; C 62 / U 26 / R 9 / E 3; Epic or better within 40 opens.
   - Gem: 100 Gems; U 35 / R 38 / E 19 / L 6.5 / M 1.5; Legendary or better within 50 opens.

   R2-PRICING-PASS follows Slice 12. A player's per-item chance falls only because tiers hold more items. "A Legendary or better" stays 8% per Gem open.
4. **Policy.**
   - Both chests are blocked where PolicyGate does not say "allowed": restricted, error or still loading. This is the approved reading (finding #1).
   - A blocked chest shows its odds and its Workshop. Passes stay as today.
   - Seasonal chests are blocked by the same rule.
5. **The Workshop.**
   - It is open to a player only on a known restricted answer.
   - It sells a pooled row when every open chest holding that row is blocked for that player.
   - Price by rarity: Gold if any of those chests is a Gold chest, else Gems.
   - It is bought through the existing `Store_Buy` (no new remote). This week's featured offer keeps its Store price (Store_Buy takes the featured path first).
6. **Index.**
   - New pages: Kill Effect, Aura and Win Effect (10 / 40 Gems each, Placeholder).
   - DropTrail grows from 5 to 10, Head from 5 to 15, Cape from 6 to 12.
   - All is classes plus every InIndex row that is neither ProductOnly nor seasonal, so slot pages and All stay completable forever: 81.
   - Season pages ("Season<n>") are made from seasonal chest rows. A seasonal row sits only on its Season page, which is listed from its season's start and claimable any time after (no loss).
   - New tabs are cloned at run time, with no saved GUI change.
7. **Pity carry-over.**
   - Wood and Gem keep their keys (`Pity.Wood`, `Pity.Gem`) and meaning, so counters carry across K3b unchanged.
   - Seasonal chests share one key, `Pity.Season` (`PityKey`). It carries from one season's chest to the next and is never reset by a season ending.
   - It is a new key in the existing open `Pity.*` map: no schema change.
8. **Reveal of a won effect row** (KitAssets on).
   - The card rises (its atlas-v7 cell, or `CosFx.CardImage` while v7 is not uploaded).
   - At RarityPop the effect plays on the vault stage through CosmeticFx's room-preview API:
     - KillFx at the chest base, replaying every 2.5 s while the end frame holds;
     - WinFx on the stand-in rig as it cheers, every 3.5 s;
     - Aura on the rig until close;
     - a trail on an invisible wisp lapping the card, Void with its stars.
   - Reduced motion: one play and no replays. The wisp still laps, because it is the item.
   - The camera-away attribute keeps CosmeticFx in its Room scene and quotas.
9. **Odds everywhere it is sold.** Each chest card's odds table becomes a 44 px+ tap target opening `ItemsSheet`, which lists every item with its exact chance (`Copy.Percent` "%.2f%%"), the pity line and an owned tick. In Workshop mode the same sheet lists prices with Buy buttons. The Wardrobe action bar keeps its per-item line and gains the Workshop case.
10. **Atlas-v7 cells.** atlas-v7 is v6 byte for byte plus 21 `Cos_<id>` cells, one upload (studio_ui). `ATLAS_V7 = ""` is the rollback: v6 plus a CardImage fallback in `UIKit.SetIcon`.
11. **No new remote and no new switch line.** Every path names its switch in the Gating table.
12. **Save data stays at schema v3.** No new field in Release 2 under S0 (Player Data below).

### The P table (one page for Aiden; every number a proposal)

**Rules behind it:**
1. Effects keep F0's proposal: Wood +10, Gem +15, 4 in both.
2. Wear follows W0's proposal (Wood +9, Gem +10, 3 in both), plus two changes marked `*`: the 3 Uncommon wear rows also go in Gem, and the 3 Epic wear rows also go in Wood. No tier then has fewer than 5 items, and per-item odds fall with rarity in both chests.
3. Kit outfits, the Champion Hat and Cape, the Starter Cape and Title, Kit titles and Title_Completionist stay in no chest.

| Chest | Tier | Weight % | Items today | Each today % | Items proposed | Each proposed % |
|---|---|---|---|---|---|---|
| Wood | Common | 62 | 7 | 8.8571 | 12 | 5.1667 |
| Wood | Uncommon | 26 | 6 | 4.3333 | 13 | 2.0000 |
| Wood | Rare | 9 | 6 | 1.5000 | 13 | 0.6923 |
| Wood | Epic | 3 | 2 | 1.5000 | 5 | 0.6000 |
| Gem | Uncommon | 35 | 2 | 17.5000 | 5 | 7.0000 |
| Gem | Rare | 38 | 6 | 6.3333 | 13 | 2.9231 |
| Gem | Epic | 19 | 6 | 3.1667 | 13 | 1.4615 |
| Gem | Legendary | 6.5 | 7 | 0.9286 | 13 | 0.5000 |
| Gem | Mythic | 1.5 | 4 | 0.3750 | 9 | 0.1667 |

The boards' proposals as drawn would give Wood 40 (12 / 13 / 13 / 2: each Epic 1.5%) and Gem 50 (2 / 13 / 13 / 13 / 9: each Uncommon 17.5%).

**Wood Chest, 43 items, 250 Gold.** Per item = weight / #tier. Exact values are fractions; 4 decimals are shown; the game shows 2. Status key: live = unchanged live row; W0 = new hat or cape (Slice 10); F0 = new effect (Slice 11); `*` = my change.

| Id | Name | Slot | Rarity | Weight | Per item % | Status |
|---|---|---|---|---|---|---|
| Head_PumpkinHat | Pumpkin Hat | Head | Common | 62 | 5.1667 | live |
| Head_Beanie | Beanie | Head | Common | 62 | 5.1667 | live |
| Name_Leaf | Leaf | NameColor | Common | 62 | 5.1667 | live |
| Title_Rookie | Rookie | Title | Common | 62 | 5.1667 | live |
| Frame_Oak | Oak | Frame | Common | 62 | 5.1667 | live |
| Kill_Bonk | Bonk | KillMessage | Common | 62 | 5.1667 | live |
| Cape_Red | Red Cape | Cape | Common | 62 | 5.1667 | live |
| Head_AcornCap | Acorn Cap | Head | Common | 62 | 5.1667 | W0 |
| Head_StrawSunHat | Straw Sun Hat | Head | Common | 62 | 5.1667 | W0 |
| Cape_Patchwork | Patchwork Cape | Cape | Common | 62 | 5.1667 | W0 |
| Trail_Bubbles | Soap Bubbles | DropTrail | Common | 62 | 5.1667 | F0 |
| KillFx_Poof | Poof | KillFx | Common | 62 | 5.1667 | F0 |
| **Common subtotal** | 12 items | | | | **62** | |
| Name_Sky | Sky | NameColor | Uncommon | 26 | 2.0000 | live |
| Title_Bridger | Bridger | Title | Uncommon | 26 | 2.0000 | live |
| Frame_Iron | Iron | Frame | Uncommon | 26 | 2.0000 | live |
| Kill_Yeet | Yeet | KillMessage | Uncommon | 26 | 2.0000 | live, also Gem |
| Trail_Leaves | Falling Leaves | DropTrail | Uncommon | 26 | 2.0000 | live (Slice 11 look) |
| Cape_Autumn | Autumn Cape | Cape | Uncommon | 26 | 2.0000 | live, also Gem |
| Head_Nightcap | Nightcap | Head | Uncommon | 26 | 2.0000 | W0, also Gem* |
| Head_BoleteCap | Bolete Cap | Head | Uncommon | 26 | 2.0000 | W0, also Gem* |
| Cape_PlaidCloak | Plaid Cloak | Cape | Uncommon | 26 | 2.0000 | W0, also Gem* |
| Trail_Snow | Snow Flurry | DropTrail | Uncommon | 26 | 2.0000 | F0 |
| KillFx_Confetti | Confetti Pop | KillFx | Uncommon | 26 | 2.0000 | F0 |
| Aura_Fireflies | Fireflies | Aura | Uncommon | 26 | 2.0000 | F0 |
| WinFx_Confetti | Confetti Shower | WinFx | Uncommon | 26 | 2.0000 | F0 |
| **Uncommon subtotal** | 13 items | | | | **26** | |
| Head_KnightHelm | Knight Helm | Head | Rare | 9 | 0.6923 | live, also Gem |
| Name_Ruby | Ruby | NameColor | Rare | 9 | 0.6923 | live, also Gem |
| Title_BedBreaker | Bed Breaker | Title | Rare | 9 | 0.6923 | live, also Gem |
| Kill_Leaves | Leaf Rake | KillMessage | Rare | 9 | 0.6923 | live, also Gem |
| Trail_Sparks | Sparks | DropTrail | Rare | 9 | 0.6923 | live (Slice 11 look), also Gem |
| Cape_Knight | Knight Cape | Cape | Rare | 9 | 0.6923 | live, also Gem |
| Head_TrapperHat | Trapper Hat | Head | Rare | 9 | 0.6923 | W0, also Gem |
| Head_CaptainsTricorn | Captain's Tricorn | Head | Rare | 9 | 0.6923 | W0, also Gem |
| Cape_Banner | Banner Cape | Cape | Rare | 9 | 0.6923 | W0, also Gem |
| Trail_Petals | Blossom | DropTrail | Rare | 9 | 0.6923 | F0, also Gem |
| KillFx_Leaves | Leaf Pile | KillFx | Rare | 9 | 0.6923 | F0, also Gem |
| Aura_Leaves | Leaf Swirl | Aura | Rare | 9 | 0.6923 | F0, also Gem |
| WinFx_Fireworks | Fireworks | WinFx | Rare | 9 | 0.6923 | F0, also Gem |
| **Rare subtotal** | 13 items | | | | **9** | |
| Title_Untouchable | Untouchable | Title | Epic | 3 | 0.6000 | live, also Gem |
| Frame_Diamond | Diamond | Frame | Epic | 3 | 0.6000 | live, also Gem |
| Head_StargazerHat | Stargazer Hat | Head | Epic | 3 | 0.6000 | W0, also Wood* |
| Head_AntlerCrown | Antler Crown | Head | Epic | 3 | 0.6000 | W0, also Wood* |
| Cape_Frost | Frost Cape | Cape | Epic | 3 | 0.6000 | W0, also Wood* |
| **Epic subtotal** | 5 items | | | | **3** | |
| **Wood total** | **43 items** | | | | **100** | Legendary and Mythic: not in this chest |

**Gem Chest, 53 items, 100 Gems** (paid random; PolicyService fail closed).

| Id | Name | Slot | Rarity | Weight | Per item % | Status |
|---|---|---|---|---|---|---|
| Kill_Yeet | Yeet | KillMessage | Uncommon | 35 | 7.0000 | live, also Wood |
| Cape_Autumn | Autumn Cape | Cape | Uncommon | 35 | 7.0000 | live, also Wood |
| Head_Nightcap | Nightcap | Head | Uncommon | 35 | 7.0000 | W0* |
| Head_BoleteCap | Bolete Cap | Head | Uncommon | 35 | 7.0000 | W0* |
| Cape_PlaidCloak | Plaid Cloak | Cape | Uncommon | 35 | 7.0000 | W0* |
| **Uncommon subtotal** | 5 items | | | | **35** | |
| Head_KnightHelm | Knight Helm | Head | Rare | 38 | 2.9231 | live |
| Name_Ruby | Ruby | NameColor | Rare | 38 | 2.9231 | live |
| Title_BedBreaker | Bed Breaker | Title | Rare | 38 | 2.9231 | live |
| Kill_Leaves | Leaf Rake | KillMessage | Rare | 38 | 2.9231 | live |
| Trail_Sparks | Sparks | DropTrail | Rare | 38 | 2.9231 | live (Slice 11 look) |
| Cape_Knight | Knight Cape | Cape | Rare | 38 | 2.9231 | live |
| Head_TrapperHat | Trapper Hat | Head | Rare | 38 | 2.9231 | W0 |
| Head_CaptainsTricorn | Captain's Tricorn | Head | Rare | 38 | 2.9231 | W0 |
| Cape_Banner | Banner Cape | Cape | Rare | 38 | 2.9231 | W0 |
| Trail_Petals | Blossom | DropTrail | Rare | 38 | 2.9231 | F0 |
| KillFx_Leaves | Leaf Pile | KillFx | Rare | 38 | 2.9231 | F0 |
| Aura_Leaves | Leaf Swirl | Aura | Rare | 38 | 2.9231 | F0 |
| WinFx_Fireworks | Fireworks | WinFx | Rare | 38 | 2.9231 | F0 |
| **Rare subtotal** | 13 items | | | | **38** | |
| Name_Emerald | Emerald | NameColor | Epic | 19 | 1.4615 | live |
| Title_Untouchable | Untouchable | Title | Epic | 19 | 1.4615 | live |
| Frame_Diamond | Diamond | Frame | Epic | 19 | 1.4615 | live |
| Kill_Pie | Pumpkin Pie | KillMessage | Epic | 19 | 1.4615 | live |
| Trail_Emerald | Emerald Dust | DropTrail | Epic | 19 | 1.4615 | live (Slice 11 look) |
| Cape_Emerald | Emerald Cape | Cape | Epic | 19 | 1.4615 | live |
| Head_StargazerHat | Stargazer Hat | Head | Epic | 19 | 1.4615 | W0 |
| Head_AntlerCrown | Antler Crown | Head | Epic | 19 | 1.4615 | W0 |
| Cape_Frost | Frost Cape | Cape | Epic | 19 | 1.4615 | W0 |
| Trail_Starlight | Starlight | DropTrail | Epic | 19 | 1.4615 | F0 |
| KillFx_Pumpkin | Pumpkin Pop | KillFx | Epic | 19 | 1.4615 | F0 |
| Aura_Frost | Frost Ring | Aura | Epic | 19 | 1.4615 | F0 |
| WinFx_Gold | Gold Rush | WinFx | Epic | 19 | 1.4615 | F0 |
| **Epic subtotal** | 13 items | | | | **19** | |
| Head_Crown | Crown | Head | Legendary | 6.5 | 0.5000 | live |
| Name_Gold | Gold | NameColor | Legendary | 6.5 | 0.5000 | live |
| Title_Legend | Legend | Title | Legendary | 6.5 | 0.5000 | live |
| Frame_Ember | Ember | Frame | Legendary | 6.5 | 0.5000 | live |
| Kill_Thunder | Thunder | KillMessage | Legendary | 6.5 | 0.5000 | live |
| Trail_Ember | Ember | DropTrail | Legendary | 6.5 | 0.5000 | live (Slice 11 look) |
| Cape_Phoenix | Phoenix Cape | Cape | Legendary | 6.5 | 0.5000 | live |
| Head_EmberLanternCrown | Ember Lantern Crown | Head | Legendary | 6.5 | 0.5000 | W0 |
| Cape_Thunder | Thunder Cape | Cape | Legendary | 6.5 | 0.5000 | W0 |
| Trail_Storm | Storm | DropTrail | Legendary | 6.5 | 0.5000 | F0 |
| KillFx_Thunder | Thunderclap | KillFx | Legendary | 6.5 | 0.5000 | F0 |
| Aura_Ember | Hearth Glow | Aura | Legendary | 6.5 | 0.5000 | F0 |
| WinFx_Beam | Victory Beam | WinFx | Legendary | 6.5 | 0.5000 | F0 |
| **Legendary subtotal** | 13 items | | | | **6.5** | |
| Head_FlameHalo | Flame Halo | Head | Mythic | 1.5 | 0.1667 | live |
| Title_Mythic | Voxel Myth | Title | Mythic | 1.5 | 0.1667 | live |
| Trail_Void | Void | DropTrail | Mythic | 1.5 | 0.1667 | live (Slice 11 look) |
| Cape_Starfall | Starfall Cape | Cape | Mythic | 1.5 | 0.1667 | live |
| Head_PrismHalo | Prism Halo | Head | Mythic | 1.5 | 0.1667 | W0 |
| Cape_Void | Void Cape | Cape | Mythic | 1.5 | 0.1667 | W0 |
| KillFx_Star | Starburst | KillFx | Mythic | 1.5 | 0.1667 | F0 |
| Aura_Void | Void Ring | Aura | Mythic | 1.5 | 0.1667 | F0 |
| WinFx_Starfall | Starfall Crown | WinFx | Mythic | 1.5 | 0.1667 | F0 |
| **Mythic subtotal** | 9 items | | | | **1.5** | |
| **Gem total** | **53 items** | | | | **100** | Common: not in this chest |

- **Counts:**
  - 23 items sit in both chests (10 live, 4 F0, 9 W0), so 73 distinct pooled items = 36 live + 37 new.
  - Workshop price rows: 43 sell for Gold (every Wood item) and 30 for Gems (8 Epic, 13 Legendary and 9 Mythic that are Gem-only).
- **Pity, proposed unchanged:**
  - Wood: Epic or better within 40 opens.
  - Gem: Legendary or better within 50 opens. At a Gem pity open the item is Legendary 81.25% / Mythic 18.75%, then uniform within its tier.
  - Future seasonal chests: one shared `Pity.Season` counter, with PityAt and floor set with the first season chest.
- **Duplicate refunds, unchanged:**
  - Wood: C 40 / U 80 / R 160 / E 400 Gold.
  - Gem: U 10 / R 20 / E 40 / L 100 / M 250 Gems.

**Workshop prices** (Placeholder; only where both chests are closed for the player). They match the weekly Shop's prices where rarities overlap:

| Currency | Common | Uncommon | Rare | Epic | Legendary | Mythic |
|---|---|---|---|---|---|---|
| Gold (an item any Gold chest holds) | 500 | 900 | 1,500 | 3,000 | - | - |
| Gems (an item only Gem chests hold) | - | 100 | 150 | 300 | 400 | 500 (one Gem Vault, the R$399 ceiling) |

**Index after Slice 12** (O1, S0):

| Page | Classes | Head | Name Color | Title | Frame | Kill Message | Drop Trail | Cape | Kill Effect | Aura | Win Effect | All |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Entries | 8 | 15 | 5 | 6 | 4 | 5 | 10 | 12 | 6 (new) | 5 (new) | 5 (new) | 81 (44 today) |

- The new pages pay 10 Gems at half and 40 at all; that is 150 Gems in all for a collector.
- Thresholds re-derive from page size (Head tier 1 goes from 3 / 5 to 8 / 15). Claimed tiers are never taken back.

**Seasons:**
- S0 (proposed): no seasonal chest in Release 2. Snow Flurry stays in Wood, and no effect set becomes a season or Robux set (ask 64).
- S1 (later TYPE C): a seasonal chest row with its own 6-10 item set (plan Part C's season set). It needs the client card, the chest model and seasonal art.

### Gating (Aiden may publish any saved state)

| Path | Switch | Live (switch off) |
|---|---|---|
| MetaConfig `SLICE12_LOOT` block: the 37 pools, InIndex, Index pages, `Workshop`, `Wood.PolicyBlocked`, `Gaps.Store_Buy`, copy, `SEASON_CRATES` | `Theme.KitArt.Enabled` at load | absent: 21 / 25 pools, 9 pages, no Workshop |
| `Shared.LootRules` (pure; required live by CrateService, StoreService, IndexService, HubStatusService, MetaUI) | none needed | today's answers over today's rows (C135 LiveParity) |
| CrateService window / PityKey / PolicyBlocked | row fields absent live | identical |
| StoreService Workshop branch | `Meta.Workshop == nil` live | unreachable |
| IndexService Listed guard and Entries rule | live pages all non-empty; no seasonal or ProductOnly Index rows | identical |
| PolicyGate.IsKnown | read only by the Workshop branch | unused |
| MetaUI sheet, Workshop mode, new tabs, header copy, Workshop source text; UIKit.SetIcon fallback; ChestCutscene FxReveal | `KitAssets.Enabled()` at run time, plus the rows | not reached |
| IconRects atlas-v7 | `Theme.KitArt.Enabled and ATLAS_V7 ~= ""` | today's chain |
| HubShowpieces `PolicyBlocked` greet | field absent live | identical |
| WardrobeRules Workshop case, Wardrobe main button | `Theme.Wardrobe` (the room loads only with it on) | absent |
| ui/36 saved instances (SeeItemsButton x2, ItemsSheet, Templates.ItemOddsRow) | `Visible = false`, no live reader makes them visible | inert |
| LootProbe, LootHarness | Studio only (`Config.IsStudio`) | never loaded |

### How the pools switch over at K3b
- **The flip.**
  - The K3b change flips `KIT_ART_ENABLED` and `WARDROBE_ENABLED` to true.
  - Every server started on that version loads `SLICE12_LOOT`: Wood 43 / Gem 53, the new Index pages, the Workshop, and both chests closed where restricted.
  - Servers still on the old version roll the old pools until they empty.
  - The session lock keeps a player on one server at a time, so no player ever mixes the two.
- **Pity carries over:**
  - `Pity.Wood` and `Pity.Gem` keep their keys and meaning (PityAt and floor unchanged), so a player at Gem 45 still gets Legendary or better within 5 opens, possibly a new item.
  - If Aiden lowers a PityAt, a counter already at or past it pays on the next open. If he raises one, the counter keeps counting.
- **Restricted players under the approved reading:**
  - Their Wood Chest closes at K3b, and `Pity.Wood` stays saved.
  - The Workshop opens for them.
- **Rollback (republishing a pre-R2 version):**
  - The pools go back to 21 / 25.
  - New ids stay owned (StatsService `idSet` keeps unknown ids). Pity, IndexClaimed keys and Workshop purchases are kept.
  - Nothing is lost, and the items reappear when R2 returns.
- **Preflight switch-off boot gains these readings:**
  - Wood 21 (7 / 6 / 6 / 2) and Gem 25 (2 / 6 / 6 / 7 / 4);
  - `Index.Order` 9 pages, All 44;
  - `Meta.Workshop` nil, `Wood.PolicyBlocked` nil, `Gaps.Store_Buy` nil;
  - no `Season` crate rows;
  - `IconRects.Atlas` = v5 chain.

### UI (scripter wires, ui-designer polishes; Scale sizing; nothing collects text)
- **`HubPanels.CratesPanel.Body.CrateCard_<id>.SeeItemsButton`** (TextButton, saved `Visible = false`, BackgroundTransparency 1).
  - It covers the OddsTable: Position (0.36, 0.03), Size (0.62, 0.64), ZIndex above. That is the card's largest area, well over 44 px on a phone.
  - With KitAssets on, MetaUI shows it and sets `OddsTable.Header.Text` to `Crates.Copy.OddsHeaderMore`.
- **`HubPanels.CratesPanel.ItemsSheet`** (Frame, saved `Visible = false`, Position (0.02, 0.02), Size (0.96, 0.96), above Body):
  - `Title` (0, 0; 0.86 x 0.1);
  - `CloseButton` (0.88, 0; 0.12 x 0.1, UISizeConstraint MinSize 44 x 44);
  - `PityLine` (0, 0.1; 1 x 0.07);
  - `Note` (0, 0.17; 1 x 0.06);
  - `List` ScrollingFrame (0, 0.24; 1 x 0.76) with UIListLayout (Padding 4 px), AutomaticCanvasSize Y.
- **`HubPanels.Templates.ItemOddsRow`** (Frame, `Size = UDim2.new(1, -8, 0, 52)`):
  - `Icon` (44 x 44 px), `ItemName`, `Rarity` (rarity colour), `Chance` (right-aligned);
  - `Owned` (tick, hidden unless owned);
  - `BuyButton` (TextButton, Size (0.22, 1), MinSize 44 x 44, hidden unless Workshop mode).
- **Rows** are named `ItemOddsRow_<Id>`, in rarity order then list order, built from `LootRules.Table(crateId)`.
  - Workshop mode applies when `player:GetAttribute("PaidRandomAllowed") == false` (known restricted).
  - In Workshop mode the Title is `Copy.WorkshopTitle`, the rows show `Copy.WorkshopButton` with the price, owned rows show "Owned" with no button, and a tap fires `Store_Buy(id)`.
  - This week's featured row shows its Store price.
- **The Index panel** clones the `DropTrailTab` as `<PageId>Tab` (Label = page name) for any listed page that has no tab, and hides the tabs of unlisted pages.

## Script Modifications
One write per file, in the build order. Read every Studio source first. Each saved state is publish-safe.

**Theme** (src-mirror/ReplicatedStorage/Shared/Theme.luau)
- CURRENTLY: `Cutscene.Effects` holds the reveal rows (Item, Stands, Sparkle, Beam, Shockwave, Cubes) inside the frozen literal.
- CHANGE: add `Effects.FxReveal = { Slots = { DropTrail = true, KillFx = true, Aura = true, WinFx = true }, ReplaySeconds = { KillFx = 2.5, WinFx = 3.5 }, Trail = { Radius = 1.4, LapSeconds = 1.6, WispName = "CutsceneTrailWisp" } }`. Switch lines untouched.
- EDGE CASES: data only.

**MetaConfig** (src-mirror/ReplicatedStorage/Shared/MetaConfig.luau)
- CURRENTLY:
  - `CrateRow` type; `Crates.Rows` Wood and Gem (Placeholder);
  - `Index.Order` with 9 pages and its Pages;
  - the SLICE10_WEAR and SLICE11_FX gated blocks insert 37 rows with `Crates = NONE, InIndex = false`;
  - the Rows/List loop runs last.
- CHANGE:
  1. Types:
     - `CrateRow` gains `Season: number?`, `PityKey: string?`, `PolicyBlocked: boolean?` and `Model: string?` (the cutscene chest key, default the Id).
     - `IndexPage` gains `Season: number?`.
     - New `WorkshopConfig` type; `Workshop = nil :: WorkshopConfig?` in the Meta literal (the ClassGear precedent).
  2. One `if Theme.KitArt.Enabled then` block named `SLICE12_LOOT`, after the Slice 11 block and before the Rows/List loop. It holds:
     - `POOLS: { [string]: { string } }` for the 37 ids, exactly the P table (W, G and WG are the file's existing locals). For each COSMETICS row with an entry: `row.Crates = pool; row.InIndex = nil`.
     - `Meta.Crates.Rows.Wood.PolicyBlocked = true`. This single line is the approved-reading switch; it is removed if Aiden keeps Wood open where restricted.
     - `Meta.Crates.SeasonPityKey = "Season"` and `local SEASON_CRATES: { CrateRow } = {}` (S0). Each future row is set into `Crates.Rows`, appended to `Crates.Order`, given `PityKey = SeasonPityKey`, and makes the Index page `Season<n>` (Name `string.format(SeasonPageName, n)`, `Season = n`, Rewards `Index.SeasonRewards`).
     - `Meta.Crates.Copy = { OddsHeaderMore = "Chance per open · tap for every item", SheetTitle = "%s: every item's chance per open", SheetPity = "%s or better within %d opens · duplicates refund %s", SheetNote = "At the pity open only items of that rarity or better can come", WorkshopTitle = "Workshop: buy any %s item", WorkshopNote = "Chests are closed in your region: buy items directly", WorkshopButton = "Buy %s", Owned = "Owned", Closed = "This chest opens in its season", RewardsClaimed = "Rewards claimed" }`.
     - Index pages:
       - Remove "All" from Order; append "KillFx", "Aura", "WinFx" (plus "Outfit" under O2), then the Season pages, then "All".
       - Page rows: `KillFx = { Id, Name = "Kill Effect", Rewards = { [1] = { Gems = 10 }, [2] = { Gems = 40 } } }`, `Aura` ("Aura"), `WinFx` ("Win Effect") likewise.
       - `Index.SeasonRewards` (same 10 / 40), `SeasonPagePrefix = "Season"`, `SeasonPageName = "Season %d"`.
     - `Meta.Workshop = { Placeholder = true, CurrencyOrder = { "HubGold", "Gems" }, Prices = { HubGold = { Common = 500, Uncommon = 900, Rare = 1500, Epic = 3000 }, Gems = { Uncommon = 100, Rare = 150, Epic = 300, Legendary = 400, Mythic = 500 } }, Rows = {} }`. Rows holds per-item overrides `{ [id] = { Currency, Price } }`; none are proposed.
     - `Meta.Remote.Gaps.Store_Buy = 1` (one buy a second, the ClassKit_Buy precedent).
     - `Meta.Wardrobe.Copy.WorkshopLine = "Workshop: %s"` and `.WorkshopButton = "Buy %s"`.
  3. The header PRICING comment names Slice 12's Placeholder rows.
- EDGE CASES:
  - None of the 46 live rows changes.
  - O2 means 8 InIndex flips plus the Outfit page row.
  - Serialise with other MetaConfig edits.

**LootRules** (new ModuleScript `ReplicatedStorage.Shared.LootRules`; requires Shared.Config and Shared.Progression only; pure, never yields or throws)
```lua
--!strict
export type Chance = { Id: string, Rarity: string, Chance: number }   -- percent of one open
export type Offer = { Currency: string, Price: number }
export type Fixture = { Crates: { [string]: any }?, List: { any }?, Pages: { [string]: any }?, Order: { string }? }
LootRules.IsOpen(crate: any, now: number): boolean            -- Enabled ~= false and (Season == nil or Progression.SeasonAt(now) == Season)
LootRules.Blocked(crate: any, paidRandomAllowed: boolean?): boolean  -- (PaidRandom or PolicyBlocked == true) and paidRandomAllowed ~= true
LootRules.PityKey(crate: any): string                         -- crate.PityKey or crate.Id
LootRules.PityOf(profile: any, crate: any): number            -- max(0, floor(number)) of profile.Pity[PityKey], else 0
LootRules.SeasonOf(row: any, fx: Fixture?): number?           -- the Season of a seasonal crate in row.Crates
LootRules.Pool(crateId: string, rarity: string, fx: Fixture?): { string }   -- List order; today's rule
LootRules.PerItem(id: string, crateId: string, fx: Fixture?): number?      -- Odds[r] / ΣOdds × 100 / #Pool
LootRules.Table(crateId: string, fx: Fixture?): { Chance }    -- every pooled row, rarity order then List order
LootRules.WorkshopOffer(row: any, paidRandomAllowed: boolean?, now: number, fx: Fixture?): Offer?
    -- nil unless Meta.Workshop, row not Free or ProductOnly, ≥1 open chest holds it and every open chest holding
    -- it is Blocked; currency = the first of CurrencyOrder among those chests' currencies; price = Rows[id] or
    -- Prices[currency][rarity]; nil when no price
LootRules.IndexEntries(pageId: string, fx: Fixture?): { string }
    -- Season page: InIndex rows with SeasonOf == page.Season; else Classes for "Classes"/"All", plus InIndex rows
    -- with SeasonOf == nil and (pageId == "All" and not ProductOnly, or Slot == pageId)
LootRules.IndexListed(pageId: string, now: number, fx: Fixture?): boolean -- exists, #entries > 0, season started
LootRules.Validate(fx: Fixture?): { string }   -- crate ids exist; no Free/ProductOnly pooled; every pooled rarity has a
    -- weight > 0 there; every weight > 0 has a pool; no seasonal row also in a permanent crate; every pooled row InIndex
LootRules.Unsourced(fx: Fixture?): { string }  -- non-Free rows with no chest, no pack Owns, no Index reward, no Store offer
LootRules._SetBreak(name: string, on: boolean?) -- Studio only: "NoNormalize" (Table divides by 100, not ΣOdds)
```
- EDGE CASES: an unknown id or crate returns nil or {}; ΣOdds = 0 returns {}. Over today's rows every answer equals today's (C135 #12).

**PolicyGate** (src-mirror/ServerScriptService/Server/Services/PolicyGate.luau)
- CHANGE:
  - `PolicyGate.IsKnown(player): boolean`, meaning `cache[player] ~= nil`. An error answer counts as known.
  - `PolicyGate._TestClear(player)` (Studio; it sets cache nil and publishes, so the attribute reads false, the same as the live pending state).
- EDGE CASES: Load, CanBuyRandomItem and the attribute are unchanged.

**CrateService** (src-mirror/ServerScriptService/Server/Services/CrateService.luau)
- CURRENTLY: `open` checks the Guard, the id, the row, Enabled and the profile; then `PaidRandom and not CanBuyRandomItem` → "policy"; then funds. Pity is `profile.Pity[id] or 0`, the op is `Set Pity.<id>`, and `Pool` scans `Cosmetics.List`.
- CHANGE:
  1. `Pool(crateId, rarity, fx?)` returns `LootRules.Pool`. `PickItem(crate, rarity, rng, fx?)` keeps its rule.
  2. Split `open` into `openWith(player, crateId, rows, fx, now, result)`. The handler passes the live tables, `os.time()` and `StatsService.Result`.
  3. After the row checks:
     - `if not LootRules.IsOpen(crate, now) then result(player, "Error", { code = "closed", crateId = id }) return end`;
     - then `if LootRules.Blocked(crate, PolicyGate.CanBuyRandomItem(player)) then ... "policy"`, which replaces the PaidRandom line.
  4. `local pity = LootRules.PityOf(profile, crate)`; the op Path is `"Pity." .. LootRules.PityKey(crate)`.
  5. Studio only:
     - `_TestOpen(player, crateId, fixture?: { Crates?, List?, Now?, Rng?, Result? })` runs the real `openWith`;
     - `_SetBreak(name, on?)` with IgnorePity, NoWindow and IgnorePolicyField.
- READS: LootRules, PolicyGate, StatsService, RateLimiter, Theme.Reveal.
- EDGE CASES: an empty pool still warns and charges nothing. BigRoll is unchanged. A fixture Result never reaches a client, so no reveal plays for a fixture crate.

**StoreService** (src-mirror/ServerScriptService/Server/Services/StoreService.luau)
- CURRENTLY: `buy` refuses any id that is not this week's featured offer ("rotation").
- CHANGE:
  - Before "rotation": `local ws = StoreService.WorkshopOffer(player, id)`, which requires `Meta.Workshop`, `PolicyGate.IsKnown(player)`, `not PolicyGate.CanBuyRandomItem(player)` (unless the WorkshopForAll break), `COS.Rows[id]` and `LootRules.WorkshopOffer(row, false, os.time())`.
  - With an offer: owned → "owned"; `profile[ws.Currency] < ws.Price` → "funds" with `short` and `currency`; then `Apply({ Add ws.Currency -ws.Price, Own Cosmetics id }, "Workshop_Buy")` and `Result Bought { offerId = id, workshop = true, currency, spend }`.
  - No offer: "rotation", as today.
  - Studio only: `_TestBuy(player, id)` and `_SetBreak("WorkshopForAll", on?)`.
- READS: LootRules, PolicyGate (new require; no cycle).
- EDGE CASES: the featured path is first, so the featured row keeps its Store price; the Robux prompt paths are untouched.

**IndexService** (src-mirror/ServerScriptService/Server/Services/IndexService.luau)
- CHANGE:
  - `Entries` returns `LootRules.IndexEntries` (the cache is kept).
  - `claim` and `markSeen` refuse a page that is not `LootRules.IndexListed(id, os.time())` ("tier"; markSeen silent).
  - `UnseenCount` counts the union of every listed page's entries.
  - Studio only: `_TestClaim(player, pageId, tier, fixture?)` and `_SetBreak("AllowEmpty", on?)`.
- EDGE CASES: tiers and rewards are unchanged; Gems only.

**HubStatusService** (src-mirror/ServerScriptService/Server/Services/HubStatusService.luau)
- CHANGE:
  - `goal(profile, player)` skips OpenWoodCrate when `LootRules.Blocked(wood, PolicyGate.CanBuyRandomItem(player))`.
  - `Badge_Crates` counts crates that are `LootRules.IsOpen(crate, os.time())`, not Blocked, and affordable.

**WardrobeRules** (src-mirror/ReplicatedStorage/Shared/WardrobeRules.luau)
- CHANGE:
  - `Pool` and `PerItem` delegate to LootRules.
  - `CaseState` gains `PolicyKnown: boolean?` and `Now: number?`.
  - In `lockedCase`, a chest counts only if `LootRules.IsOpen`, and is blocked by `LootRules.Blocked(crate, state.PaidRandomAllowed)`.
  - When none is usable and `state.PolicyKnown`, `LootRules.WorkshopOffer(row, false, state.Now)` gives the line `Copy.WorkshopLine` with the price and `Main = { Kind = "Workshop", Label = Copy.WorkshopButton with the price, Key = row.Id }`. Otherwise ChestBlocked, as today.
- EDGE CASES: the Shop and Kit cases still come first; C133's allowed-player cases are unchanged.

**IconRects** (src-mirror/ReplicatedStorage/Shared/IconRects.luau)
- CHANGE:
  - `ATLAS_V7 = ""` until the upload; then the id from `art/icons/uploaded-fx.json` IconAtlasV7.
  - `FX_CELLS`: 21 keys at the cells experience-designer's tool assigns, proposed in Cosmetics.List order at (768..960, 704), (0..960, 768) and (0, 832).
  - When `KIT_ATLAS_ON and ATLAS_V7 ~= ""`: Atlas = v7, Rects merges FX_CELLS, and `V7Only = FX_CELLS`.
- EDGE CASES: `""` restores today's v6 chain.

**UIKit** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/UIKit.luau)
- CHANGE: in `SetIcon`, for a `Cos_` key with no Rects cell and `KitAssets.Enabled()`, lazily require Shared.CosFx and apply `CosFx.CardImage(row)` (Image, RectOffset, RectSize, ImageColor3).
- EDGE CASES: live never takes the branch; Wardrobe.mountIcon's own copy stays.

**HubShowpieces** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/HubShowpieces.luau)
- CHANGE: the piece's `PaidRandom` becomes `crate == nil or crate.PaidRandom ~= false or crate.PolicyBlocked == true` (it greets only allowed players).

**ChestCutscene** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/ChestCutscene.luau)
- CURRENTLY:
  - `lidOpen` builds the item (kit template, head item or `iconCard`) and its stand.
  - `rarityPop` places the stand; `Stop` cleans `s.Temp`.
  - `newChest(crateId)` reads `Chest_<crateId>`.
- CHANGE:
  1. `fxSlotOf(row)`: `FX.FxReveal.Slots[row.Slot]` and `KitAssets.Enabled()` and a CosFx template (Shared.CosFx and Controllers.CosmeticFx are lazily required, the Wear precedent). `lidOpen` sets `s.FxSlot`.
  2. `rarityPop` (also under skip) calls `startFxReveal(s)`:
     - KillFx: `CosmeticFx.PlayPreview("KillFx", id, CFrame.new(s.FxBase.Position))`;
     - WinFx: `PlayPreview("WinFx", id, s.Rig)`;
     - Aura: `SyncPreview(s.Rig, { Aura = id })`;
     - DropTrail: a Model `FxReveal.Trail.WispName` holding a marker part named HumanoidRootPart (Transparency 1, Anchored, no collide or query), with `Wear.AttachTrail(wisp, id)` and `SyncPreview(wisp, { DropTrail = id })`. It goes in `s.Temp`.
     - The scripter confirms the dress keys in CosmeticFx `wantsOf`, by string.
  3. On each clock step:
     - The wisp sits at `s.ItemRest + (cos θ, 0, sin θ) × Radius`, with θ = 2π (t − RarityPop) / LapSeconds.
     - A KillFx or WinFx replay fires every ReplaySeconds unless `s.Still`.
  4. `Stop` calls `CosmeticFx.ClearPreview()` when `s.FxSlot` is set, before the stage goes.
  5. `newChest(META.Crates.Rows[crateId].Model or crateId)`.
  6. `Debug()` gains `fx = { slot, plays, wisp }`; `_Snapshot` is unchanged.
  7. `_SetBreak("NoFxReveal", on)`.
- EDGE CASES:
  - Nothing reads the item before LidOpen, so C50 holds.
  - A duplicate plays the effect too.
  - A Head, Cape or Outfit row keeps its stand and gets no FxReveal.
  - The reveal and the room never overlap.

**Wardrobe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Wardrobe.luau)
- CHANGE:
  - The case state adds `PolicyKnown = player:GetAttribute("PaidRandomAllowed") ~= nil` and `Now = workspace:GetServerTimeNow()`.
  - `onMain`: `elseif main.Kind == "Workshop" and main.Key then playSounds(SOUNDS.Button); Net.Get("Store_Buy"):FireServer(main.Key)`.
- EDGE CASES: a refused buy shows the existing funds notice; Locker_Equip is unchanged.

**MetaUI** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/MetaUI.luau)
- CHANGE:
  - **CratesPanel renderer:**
    - blocked = `LootRules.Blocked(crate, v.PaidRandomAllowed)`; cards of crates that are not open are hidden;
    - with KitAssets on: SeeItemsButton visible, the header copy set, the ItemsSheet wiring (rows from `LootRules.Table`, owned ticks, PityLine and Note from Copy), and Workshop mode on `PaidRandomAllowed == false`.
  - **IndexPanel:**
    - pages filtered by `LootRules.IndexListed`; a missing `<PageId>Tab` is cloned from `DropTrailTab`;
    - when no tier is next, "Rewards claimed" shows if found < #entries, else "Page complete".
  - **Shared rules:** `indexEntries` and `sourceText` delegate to LootRules. `sourceText` returns "Workshop" when the policy is known restricted and an offer exists.
  - **Studio only:**
    - `_Test()` gains `OpenItems(crateId)`, `CloseItems()`, `SheetState()` and `SetSheetBreak("OneDecimal", on)`;
    - Init spawns `Controllers.LootProbe` when `Config.IsStudio and Theme.KitArt.Enabled`.
- EDGE CASES: with KitArt off every branch is today's code path.

**ui/36-crate-items.luau** (new chunk, run once in Edit by luau-scripter; asserts GameId 10773531246, PlaceId 102398406188704 and `RunService:IsStudio() and not RunService:IsRunning()`; idempotent)
- It builds the two SeeItemsButtons, the ItemsSheet and `Templates.ItemOddsRow` as specified under UI, every top element `Visible = false`.
- It returns the HubPanels descendant count.

**LootProbe** (new ModuleScript `Controllers.LootProbe`, Studio only)
- A `Run` BindableFunction (the WardrobeProbe pattern) with the readings C135Sheet, C135Index and C135Reveal.
- C135Reveal uses `Rewards._TestApi()` (the CutsceneProbe C50 path), with `ChestCutscene._Seek` and `_Snapshot`.
- Each reading returns JSON `{ id, ok, control = { failed }, real }` and resets every override it used.

**WorldProbe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/WorldProbe.luau)
- CHANGE: C123 Near expects "the Wood still near" only when its row is not PolicyBlocked. Otherwise the Wood returns to rest within `VAULT_POLICY_OUT` too, and both greet again when the policy comes back.

**LootHarness** (new `ServerStorage.VoxelTest.LootHarness`, loaded by MetaHarness like FxHarness) and **MetaHarness**
- **LootHarness commands:**
  - `t135Begin`: snapshot, then grant HubGold 10,000 and Gems 3,000. Returns `{ ok, pools = { Wood, Gem } }`.
  - `t135Policy { allowed = true | false | "pending" | nil }`: nil restores through `PolicyGate.Load`.
  - `t135Owned { ids }`.
  - `t135End`: restore and compare with the snapshot.
  - `check { id = "C135" }`: sets `LootMarks`.
- **Frozen data:** `APPROVED_POOLS`, `APPROVED_ODDS`, `APPROVED_WORKSHOP` and `LIVE_V620` (today's 46 pooled rows with Id, Rarity and Crates, plus the 9 live pages, both v620 crate rows, and the pre-Slice-12 `Pool` and `PerItem` functions pasted verbatim from 6f2a8a8a).
- **MetaHarness:**
  - `INDEX_ALL_TOTAL = if Theme.KitArt.Enabled then 81 else 44` (from the approved table; it changes only with Aiden's picks).
  - C40 counts `#IndexService.Entries("All")`.
  - One LootHarness load line.
  - Scripts go from 152 to 155.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Crate_Open (existing; changed) | RemoteEvent | C→S | `crateId: string` | META GUARD (gap 0.8, present, loaded, in the hub); `IsId` ≤ 16; row exists and Enabled; NEW `LootRules.IsOpen(crate, os.time())` else "closed"; NEW `LootRules.Blocked(crate, PolicyGate.CanBuyRandomItem)` covers PaidRandom, PolicyBlocked and pending (else "policy"); balance ≥ Price else "funds"; roll on the server (`RollRarity` with `PityOf`, `PickItem` from `LootRules.Pool`); empty pool → warn, no charge; fails silently | Add −Price; Set `Pity.<PityKey>`; Add CrateOpens; Own or refund Add; `Meta_Result Roll`; BigRoll for Legendary+ |
| Store_Buy (existing; changed) | RemoteEvent | C→S | `offerId: string` | META GUARD (gap 1 with KitArt, else 0.25); `IsId` ≤ 32; featured path unchanged; NEW Workshop path only with `Meta.Workshop`, `PolicyGate.IsKnown`, not `CanBuyRandomItem`, row exists, `LootRules.WorkshopOffer` non-nil (pooled, every open holding chest blocked, season open, not Free or ProductOnly, priced); not owned ("owned"); funds ("funds", short, currency); else "rotation" | Add −Price in the offer's currency; Own Cosmetics id; `Meta_Result Bought { offerId, workshop = true, currency, spend }` |
| Index_Claim (existing; changed) | RemoteEvent | C→S | `pageId: string; tier: number` | META GUARD; `IsId`; tier an integer 1..2, not NaN; page exists; NEW `LootRules.IndexListed(page, os.time())` else "tier"; `tier == NextTier`; Found ≥ threshold else "tier" | Gems only; Max `IndexClaimed.<page>` |
| Index_MarkSeen (existing; changed) | RemoteEvent | C→S | `pageId: string` | META GUARD; gap 0.5; page exists; NEW listed; Found derived on the server | Own IndexSeen ids |
| Locker_Equip (existing; unchanged) | RemoteEvent | C→S | `slot, cosmeticId \| false` | unchanged (SLOT_SET, row slot, owned) | the reveal's Wear button equips a won effect |
| Meta_Result (existing) | RemoteEvent | S→C | none sent | server-made | new Error code "closed"; Bought gains `workshop`, `currency`, `spend` |
| HarnessCall t135Begin, t135Policy, t135Owned, t135End, check C135, clientEvidence (Studio) | harness path | C→S (harness) | command name | asserts IsStudio | the marks; profile snapshotted and restored |

- **Server → client pushes:** `PaidRandomAllowed` (nil until known, as today), Profile_Sync (unchanged fields). There is no new remote and no new view field.
- **No paid grant changes:** ProcessReceipt, products and passes are untouched. Rolls stay on the server.

## Config (new rows only)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Cosmetics rows' `Crates` / `InIndex` for 37 ids (gated) | rows | the P table | LootRules, CrateService | Aiden's P table |
| Crates.Rows.Wood.PolicyBlocked (gated) | boolean | true | LootRules.Blocked | approved reading (finding #1) |
| CrateRow.Season / PityKey / Model | fields | nil | LootRules, ChestCutscene | seasonal chests as rows |
| Crates.SeasonPityKey (gated) | string | "Season" | MetaConfig, LootRules | one carried seasonal pity |
| Crates.Copy (gated) | table | strings above | MetaUI | sheet and Workshop words |
| Index.Order (gated) | list | + KillFx, Aura, WinFx before All | IndexService, MetaUI | new pages |
| Index.Pages.KillFx / Aura / WinFx (gated, Placeholder) | rows | Rewards 10 / 40 Gems | IndexService | same as other slot pages |
| Index.SeasonRewards / SeasonPagePrefix / SeasonPageName (gated) | table / string | 10 / 40; "Season"; "Season %d" | MetaConfig | Season pages from rows |
| Workshop (gated, Placeholder) | table | Prices as in the P table; CurrencyOrder { HubGold, Gems }; Rows {} | LootRules, StoreService | direct sale where chests close |
| Remote.Gaps.Store_Buy (gated) | number | 1 | RateLimiter | one Workshop buy a second |
| Wardrobe.Copy.WorkshopLine / WorkshopButton (gated) | string | "Workshop: %s" / "Buy %s" | WardrobeRules | the action bar |
| Theme.Cutscene.Effects.FxReveal | table | Slots; ReplaySeconds 2.5 / 3.5; Trail Radius 1.4, LapSeconds 1.6, WispName | ChestCutscene | the reveal look |
| IconRects ATLAS_V7 / FX_CELLS | string / table | "" until upload / 21 cells | IconRects, UIKit | Index, Locker and reveal art |

Content tables (rows, not systems): `SEASON_CRATES` gets one CrateRow per future season chest; S0 has none.

## Player Data
- **Store:** unchanged, schema v3. StatsService is untouched, so schema-guard S2 stays quiet.
- **New keys, only inside existing open maps, and no new field:**
  - `IndexClaimed.KillFx`, `IndexClaimed.Aura`, `IndexClaimed.WinFx` (`IndexClaimed.*` allowed; normalize keeps string → number);
  - new ids in `Owned.Cosmetics` and `IndexSeen`;
  - Workshop buys use the existing Add and Own ops.
  - `Pity.Season` (`Pity.*` allowed; normalize leaves keys not in Crates.Order alone; LootRules.PityOf coerces on read) appears only once a seasonal chest exists: none under S0.
- **Migration:** none. A pre-R2 server keeps the unknown keys and ids, so going back loses nothing.
- **Ask 53:** not widened by Slice 12 under S0 and not decided here. If S1 comes later, its spec adds `Pity.Season` to ask 53's list as the same kind of key.

## Existing System Interactions
- **CrateService rolls:** RollRarity and NewPity are unchanged, and C27 and C28 still hold (pools grow; weights and pity are the same). C29 tests only the Gem Chest.
- **PassService:** unchanged. The passes are already hidden with perks off where restricted, so the approved reading needs no pass change.
- **ReceiptService:** untouched; no paid grant is added.
- **CosmeticFx:**
  - The reveal uses PlayPreview, SyncPreview and ClearPreview exactly as the room does.
  - The cutscene's camera-away attribute keeps the Room scene, so the Room quotas apply: at most 18 + 24 + 8 + 3 = 53 of 120 live, half on low-end.
  - Town effects stay paused.
- **Wardrobe and C133:** the allowed-player cases are unchanged, and PerItem is the same number. The Workshop case appears only for a known restricted player.
- **Index and C40:** All becomes 81 with KitArt on. Classes stay first. Title_Completionist (All tier 2) keeps its rule, and owners keep the title.
- **ChestCutscene, C50 and C51:**
  - The effect starts at RarityPop, after LidOpen, so C50's frames are unchanged. Its slot cases already include KillFx_Poof, Aura_Fireflies and WinFx_Confetti.
  - C51's restore holds: ClearPreview runs at Stop, and the wisp is in `s.Temp`.
- **Vault showpieces and C123:** the Wood Chest no longer greets a restricted player (WorldProbe updated).
- **HubStatusService:** goal and badge follow LootRules.
- **Store rotation:** featured rows sell at the Store price, as today.
- **Foreman:**
  - R1: no new handler.
  - R2 and E1: no purchase path.
  - R3: `Store_Buy` uses a client-sent id with visible validation (row exists, server-derived offer); the reviewer judges it.
  - C1: no id 0.
  - C3: the atlas-v7 id goes into `content/assets.json` verified.
  - S2: quiet.

## Checks
Every mark runs its control first, and the control must fail.

**C135 (new): LootHarness, attribute `LootMarks`, 12 marks**

| # | Mark | Side | Passes when | Control (must fail first) |
|---|---|---|---|---|
| 1 | Pools | server, pure | every row's Crates equal `APPROVED_POOLS`; Wood 43 = 12 / 13 / 13 / 5, Gem 53 = 5 / 13 / 13 / 13 / 9; outfits, Champion Hat and Cape, Starter, Kit titles and Completionist in no chest; the 37 rows InIndex; `LootRules.Validate()` = {} | `Validate(fixture)` with Outfit_Knight_SquiresGambeson in Wood, a Legendary row in Wood and a Gem Mythic weight with an empty pool gives ≥ 3 problems |
| 2 | Odds | server, pure | `Table` has 43 / 53 entries; Σ = 100 ± 1e-9; each = weight / Σ × 100 / #tier; equals `APPROVED_ODDS` ± 1e-4; `WardrobeRules.PerItem` equals it for every pooled row; per-item odds fall with rarity (reported) | `_SetBreak("NoNormalize")` on a fixture crate whose weights sum to 90: Σ = 90 |
| 3 | Rolls | server | 20,000 `Random.new(7)` rolls per crate (RollRarity with ignorePity, then PickItem): every pooled item ≥ 1, no unpooled id, each rarity ± 1.0 pp, each item ± 0.6 pp | an always-low stub rng: one item per crate |
| 4 | Pity | server | stubs: Wood at 39 gives ≥ Epic and resets to 0; Gem at 49 gives ≥ Legendary; a real `_TestOpen` Gem with Pity.Gem 49 gives ≥ Legendary and 0; v620 fixture Pity {17, 33} survives normalize; fixture seasonal S_A / S_B (PityKey Season, PityAt 5, Epic): the 5th open ≥ Epic, carried across seasons, Wood and Gem untouched | `CrateService._SetBreak("IgnorePity")`: the 5th open is Common |
| 5 | Season | server | fixture S_A in season opens; at `SeasonEndsAt` → "closed" with currencies and pity unchanged; its row has a Workshop offer only while open; `IndexEntries("Season<n>")` = S_A's rows, none on slot pages or All; claim before the start → "tier", after the end → allowed | `_SetBreak("NoWindow")`: the closed open rolls |
| 6 | Policy | server | false: Wood and Gem "policy", nothing changes, Badge_Crates 0, GoalText not OpenWoodCrate; pending: both "policy" and the Workshop refused ("rotation"); true: both roll | `_SetBreak("IgnorePolicyField")` under false: the Wood rolls |
| 7 | Workshop | server | restricted: Head_PrismHalo −500 Gems, then "owned"; KillFx_Poof −500 Gold; Title_Untouchable −3,000 Gold; Cape_Void with 10 Gems → "funds", short 490; Outfit_Knight_SquiresGambeson, Head_ChampionHat, Title_Completionist and Skin_Tan → "rotation"; the featured id takes the Store price; all 73 offers equal `APPROVED_WORKSHOP`; allowed player: "rotation" | `StoreService._SetBreak("WorkshopForAll")`: the allowed player buys it |
| 8 | Index | server + client (LootProbe C135Index) | Entries: Classes 8, Head 15, NameColor 5, Title 6, Frame 4, KillMessage 5, DropTrail 10, Cape 12, KillFx 6, Aura 5, WinFx 5, All 81; no Outfit or Season page listed; client entries = server's; KillFx tier 1 with 3 of 6 gives +10 once, then "tier"; the tabs exist with counts; IndexClaimed.Head 2 at 5 / 15 shows "Rewards claimed" | `IndexService._SetBreak("AllowEmpty")`: an empty fixture page pays +10 |
| 9 | Reveal | client (LootProbe C135Reveal) | KillFx_Thunder, WinFx_Beam, Aura_Ember, Trail_Storm (Gem) and KillFx_Poof (Wood): frames before LidOpen equal the baseline; at RarityPop + 0.3 s the effect instances are where Decision 8 puts them (Kill within 0.5 studs of the chest base; Win and Aura on the rig; the wisp trail with the template Texture, width 2.2, moving ≥ 1 stud in 0.5 s); card from the v7 cell (or CardImage); KillFx replays at +2.5 s; live ≤ Room cap at every 0.1 s sample; after close 0 `CosFx_*`, no wisp, `room` 0, town resumed ≤ 0.5 s; Head_PrismHalo keeps its stand and no FxReveal | `ChestCutscene._SetBreak("NoFxReveal")`: 0 effect instances |
| 10 | Sheet | client (LootProbe C135Sheet) | both SeeItemsButtons shown; the sheet has 43 / 53 `ItemOddsRow_<id>` in order, each Chance = `Percent` of the server's value, owned ticks right, PityLine from the row; Workshop mode: BlockedNote shown, OpenButton hidden, prices shown, BuyButton ≥ 44 px, owned rows show "Owned" | `MetaUI._Test().SetSheetBreak("OneDecimal")`: the texts differ |
| 11 | Sources | server, pure | `Unsourced()` = {}; no SLICE10_WEAR or SLICE11_FX row with Crates NONE; every pooled row has a Workshop offer while restricted; every ProductOnly row's pack owns it | a fixture row with no chest, pack, reward or offer is listed |
| 12 | LiveParity | server, pure | over `LIVE_V620`: Pool, PerItem and Table equal the pasted pre-Slice-12 functions per crate, rarity and row; a seeded `Random.new(11)` 5,000-open sequence is identical; Blocked = `PaidRandom and not allowed`; IsOpen = Enabled; IndexEntries: All 44, 8 / 5 / 5 / 6 / 4 / 5 / 5 / 6 | a drifted copy (Trail_Sparks Wood-only) differs |

**Regressions to rerun:**
- C40 (index total 81);
- C27, C28 and C29;
- C50 and C51;
- C52 (noCell 0 with v7, or exactly the 21 effect keys with a CardImage if Aiden declines the upload);
- C123 (updated Near);
- C130 (both switch states);
- C133 (13 / 13);
- C134 (12 / 12, Room mark; its Rows mark's chest and Index column moves to C135 mark 1, because Slice 12 pools and lists the 21 Slice 11 rows: Game Master note 2026-11-18, R2-S12-C134ROWS);
- C152 (10 / 10);
- C153 (7 / 7).

**roblox-playtester:**
- **Test 3:** no new remote. Store_Buy is fired by MetaUI's sheet and by Wardrobe; Crate_Open now answers "closed".
- **Test 5:** the ItemsSheet uses Scale sizing, its buttons are 44 px, and there is no TextBox.
- **Test 6:** pools 43 / 53; `Validate` and `Unsourced` empty; `Index.Order` has 12 pages; `Meta.Workshop` present; `Wood.PolicyBlocked` true; the ui/36 instances exist; the Remotes count is unchanged.
- **Test 7, scene 3:** the chest cutscene stays ≤ 150 MB GraphicsTexture with KillFx_Star and then WinFx_Fireworks won.
- **Test 7, hub:** with the Gem sheet open (53 icons), ≤ 150 MB; particles ≤ the Room cap.
- **Test 8:** the server boots clean.

**"Slice 12 complete"** means C135 12 / 12 plus these reruns. That becomes a K3b precondition together with `Unsourced()` = {}, C40 81 and C52.

## Build Order
Rules for every step:
- Each save is publish-safe.
- The switch lines stay as they are.
- No "PASS" or "gates passed" line is written before a step ends.
- No play session runs while a game is in front.

1. **P gate (Aiden).**
   - The Game Master turns "The P table" into one page.
   - Aiden answers the WAITING ON AIDEN entries: pools, weights and pity, ask 64, the policy reading, Workshop prices, the Outfit page and the Index rewards.
   - luau-scripter may prepare offline. Nothing is applied in Studio before the answer.
   - Any change is edited into `POOLS`, `APPROVED_*` and `INDEX_ALL_TOTAL` together.
2. **experience-designer (atlas-v7).**
   - Offline: `tools/icons/make_atlas.py` gains an FX mode that writes `art/icons/atlas-v7.png` and `icons-v7.json`.
     - v6 stays byte-identical outside the 21 cells; `--check` proves it, and the tool asserts each target cell is empty in v6.
     - KillFx, Aura and WinFx cells: the Card emitter's frame 0, tinted and on the house plate. Trail cells: the left 128 x 128 of the trail texture.
     - A contact sheet for Aiden.
   - Commit.
   - After Aiden's OK, the Game Master uploads and verifies pixel for pixel (the ask-61 procedure) and fills `uploaded-fx.json` IconAtlasV7 and `content/assets.json`.
3. **luau-scripter** (Edit; one write per file, in this order):
   1. Theme
   2. MetaConfig
   3. LootRules
   4. PolicyGate
   5. CrateService
   6. StoreService
   7. IndexService
   8. HubStatusService
   9. WardrobeRules
   10. IconRects
   11. UIKit
   12. HubShowpieces
   13. ChestCutscene
   14. Wardrobe
   15. MetaUI
   16. ui/36 (run in Edit)
   17. LootProbe
   18. WorldProbe
   19. LootHarness and MetaHarness

   Then the Game Master runs the mirror and mirror-gate (R1 and R2 clean, R3 judged, S2 quiet).
4. **luau-reviewer:** every diff plus ui/36. Fix loop until `VERDICT: PASS`.
5. **ui-designer (step 4b):** visual polish of the ItemsSheet and ItemOddsRow only.
6. **Session** (an Aiden ask):
   - foreground check;
   - roblox-playtester Tests 1-8;
   - the walkthrough (C135 12 / 12 and the reruns);
   - computer-player chest walkthrough by real input: open a Gem chest and see a won effect's reveal, read the sheet, buy from the Workshop under the restricted override, claim a Kill Effect page tier.
7. **Save (Aiden), then record:**
   - state.json Slice 12 done, the K3b preconditions and the preflight switch-off readings;
   - R2-PRICING-PASS next;
   - commit and push.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace (actual 2012) | +0 | no world change |
| StarterGui (ui/36) | +0 BaseParts | GUI objects only, hidden |
| Run time, chest cutscene | +1 while a trail reveal plays | the wisp marker part in `s.Temp`, destroyed at Stop |
| Scripts | 152 → 155 | LootRules, LootProbe, LootHarness |

Total Workspace: 2012 of 5000; reserve 2988.

## PLAY-TEST WALKTHROUGH
**Goal:** in Studio, the approved pools and odds are what the chests roll and what the sheet shows, a won effect plays in the reveal and leaves nothing behind, the Workshop sells only to a known restricted player, and the new Index pages count and pay correctly.

**Proof:**
- `ServerStorage.VoxelTest` attribute `LootMarks` = 12.
- Read it with execute_luau, datamodel "Server", within 10 s of step 11: `return game:GetService("ServerStorage").VoxelTest:GetAttribute("LootMarks")`.
- The evidence reads `controls=12/12 failed as expected`. LootMarks is set only by LootHarness.

**Controls:**
- W to walk; E on HubStation-tagged parts (`Station = "Crates"`, `Station = "Index"`); Q closes a panel.
- Left click on PlayerGui paths (list them with scripts/ClientUiQuery.luau):
  - `PlayerGui.HubPanels.CratesPanel.Body.CrateCard_Gem.SeeItemsButton` and `.OpenButton`;
  - `PlayerGui.HubPanels.CratesPanel.ItemsSheet.List.ItemOddsRow_<Id>.BuyButton` and `.ItemsSheet.CloseButton`;
  - `PlayerGui.Moments.CrateReveal.NiceButton`;
  - `PlayerGui.HubPanels.IndexPanel.Body.Pages.KillFxTab` and `.Body.PageReward.ClaimButton`.
- Harness (Server): `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<cmd>", {}))`.
- Probes (Client): `game.Players.LocalPlayer.PlayerScripts.Controllers.LootProbe.Run:Invoke(id)`, then Server `call:Invoke("clientEvidence", { id = id, json = <string> })`.

**Hazards per zone:**
- Workspace.Map (the town): none.
- The Vault cutscene stage: none (client-only).
- No combat in this walkthrough.

**Steps:**
1. **Edit:**
   - get_studio_state is Edit, DevPlayLock nil, no game in front, RenderStepped > 0.
   - Expect `StarterGui.HubPanels.CratesPanel.ItemsSheet` (Visible false) and `StarterGui.HubPanels.Templates.ItemOddsRow`.
   - Install AgentHelpers.
2. **start_stop_play.**
   - Expect `ProfileLoaded` true within 30 s.
   - Expect no `[Meta] crate pool empty`, `[Loot]` or `[MetaUI]` warning in get_console_output.
3. **Server `t135Begin`.** Expect `{ ok = true, pools = { Wood = 43, Gem = 53 } }`.
4. **Open the Crates panel:**
   - Navigate to the `Station = "Crates"` part and press E.
   - Within 1.5 s expect `CratesPanel.Visible` true, `CrateCard_Gem.OddsTable.Header.Text` = `Crates.Copy.OddsHeaderMore`, and `CrateCard_Gem.SeeItemsButton.Visible` true.
5. **The odds sheet:**
   - Click `CrateCard_Gem.SeeItemsButton`.
   - Within 0.5 s expect `ItemsSheet.Visible` true with 53 `ItemOddsRow_*`; `ItemOddsRow_Kill_Yeet.Chance.Text` = "7.00%" and `ItemOddsRow_Head_PrismHalo.Chance.Text` = "0.17%".
   - Then Client `C135Sheet`, sent as evidence.
6. **A real Gem open:**
   - Click `ItemsSheet.CloseButton`, then `CrateCard_Gem.OpenButton`.
   - Within 2 s expect one Server `Meta_Result Roll` with crateId "Gem" and Gems −100 (plus any refund).
   - When `Moments.CrateReveal.NiceButton` is visible, click it.
7. **The reveal:** Client `C135Reveal`, sent as evidence.
8. **The Workshop:**
   - Server `t135Policy { allowed = false }`. Within 1 s expect both cards' `BlockedNote` visible and `OpenButton` hidden.
   - Click `CrateCard_Gem.SeeItemsButton`. Expect the Workshop title and `ItemOddsRow_Head_PrismHalo.BuyButton` showing 500.
   - Click it. Within 1.5 s expect Server Gems −500 and `Owned.Cosmetics.Head_PrismHalo` true; the row reads "Owned".
   - Close the sheet.
9. **Server `t135Policy { allowed = nil }`** (restore).
10. **The Index:**
    - Navigate to the `Station = "Index"` part, press E, then click `Pages.KillFxTab`.
    - Expect `Body.Progress.Text` to start "Kill Effect:" and end "/ 6 found".
    - Server `t135Owned { ids = { "KillFx_Poof", "KillFx_Confetti", "KillFx_Leaves" } }`. Within 1 s expect `PageReward.ClaimButton.Visible` true.
    - Click it. Expect Gems +10 and `IndexClaimed.KillFx` = 1.
    - Then Client `C135Index`, sent as evidence.
11. **Server `check { id = "C135" }`.** Expect pass true, `LootMarks` = 12 and `controls=12/12 failed as expected`.
12. **Server `t135End`.** Expect `{ ok = true, restored = true }`.
13. **Reruns:** C40, C27, C28, C29, C50, C51, C52, C123, C130, C133, C134, C152 and C153, each by its own walkthrough's commands.
14. **Stop play.** In Edit expect DevPlayLock nil and no `CosFx_*` or `CutsceneTrailWisp` left. AgentHelpers are removed before any stage.

**Abort if:**
- t135Begin pools ≠ 43 / 53;
- any C135 control did not fail;
- a Roll arrives for an item not in that chest's pool at that rarity;
- the Workshop sells to a player whose policy is allowed or pending;
- any Robux purchase prompt appears;
- RenderStepped stays 0 (display asleep: run the frame-free marks only and ask Aiden to wake it).

## Risk Areas
- **R1 MEDIUM: a specific item's chance about halves** (for example a Gem Legendary 0.93% → 0.50%, a Mythic 0.375% → 0.167%) while the tier odds and pity stay the same.
  - Mitigation: the sheet states it exactly. R2-PRICING-PASS may move weights, and each weight is one Config number.
- **R2 MEDIUM: Workshop prices are far below a chest's expected cost** for restricted accounts (a direct Mythic for 500 Gems).
  - PolicyService decides who is restricted, and pending never counts.
  - The prices are Aiden's.
- **R3 MEDIUM: bigger slot pages raise tier thresholds** (Head 3 / 5 → 8 / 15). Claimed tiers are kept, and "Rewards claimed" reads honestly.
- **R4 LOW: restricted players lose the Wood Chest at K3b** (approved reading). `Pity.Wood` is kept, and the Workshop replaces the chest.
- **R5 LOW: cutscene texture with an effect reveal.** About +4 MB with mips on the 134.8 MB E1 baseline. Test 7 scene 3 measures it.
- **R6 LOW: atlas-v7 not uploaded.** CardImage is the fallback; it loads effect sheets in the Index and the sheet, so Test 7 is re-measured.
- **R7 LOW: the season mechanism ships dormant (S0).** It is proven only by fixture until the first seasonal chest's TYPE C adds the client card.
- **R8 LOW: the Store_Buy gap goes to 1 s with KitArt** for the featured offer too.
- **R9 LOW: publish on sight.** Every path is behind the IS_STUDIO switches, and the asks still say not to publish mid-session.
- **R10 LOW: Team Create drop.** Re-list studio_id and re-check hashes. ui/36 is idempotent.

## Mobile Checklist
- [x] every action has a touch path (the odds table tap, sheet rows, Buy, Close, tabs, Claim)
- [x] UI Scale-based, 44 px targets (UISizeConstraint on CloseButton and BuyButton; 52 px rows)
- [x] parts under budget (Workspace +0)

## WAITING ON AIDEN
- { "gate": "pricing", "ask": "Slice 12 pool table (one page): approve the pools for the 16 new hats and capes and the 21 new effects, which make the Wood Chest 43 items and the Gem Chest 53 (the W0 and F0 boards' proposals plus two changes: the 3 new Uncommon hats and capes also go in the Gem Chest and the 3 new Epic ones also in the Wood Chest, so no chest tier holds fewer than 5 items), or mark the rows you want moved.", "since": "2026-11-16" }
- { "gate": "pricing", "ask": "Keep both chests' prices (250 Gold, 100 Gems), rarity odds, pity (Wood: Epic or better within 40 opens; Gem: Legendary or better within 50) and duplicate refunds exactly as today, so an item's chance falls only because the chests hold more items (a given Gem Legendary 0.93% to 0.50% per open, while 'a Legendary or better' stays 8%), and leave odds changes to the pricing pass after Slice 12? This also answers the odds and refunds part of ask 18.", "since": "2026-11-16" }
- { "gate": "pricing", "ask": "Ask 64, answered by the table: no effect set (Void, Star, Storm) becomes a season or Robux set in Release 2, 21 effect rows is the number, and Snow Flurry stays in the Wood Chest; the first seasonal chest comes later with its own 6-10 item set (the season system is built now and stays unused). OK?", "since": "2026-11-16" }
- { "gate": "pricing", "ask": "Where Roblox restricts paid random items for a player (or does not answer), Release 2 closes both chests for that player, as your 'we follow guidelines' was read on 2026-11-09, and a Workshop sells every chest item at a fixed price instead; today's live game closes only the Gem Chest there (the Wood Chest stays because the passes are off there, so Robux never reaches Gold). Close both (proposed), or keep the Wood Chest open there?", "since": "2026-11-16" }
- { "gate": "pricing", "ask": "Workshop prices by rarity for players whose chests are closed: an item any Gold chest holds costs Gold (Common 500, Uncommon 900, Rare 1,500, Epic 3,000) and an item only the Gem Chest holds costs Gems (Epic 300, Legendary 400, Mythic 500, one Gem Vault at your R$399 ceiling), the same as the weekly Shop where they overlap. OK or change?", "since": "2026-11-16" }
- { "gate": "pricing", "ask": "Index: add Kill Effect, Aura and Win Effect pages paying 10 Gems at half and 40 at all like the other pages (Drop Trail grows to 10, Head to 15, Cape to 12, All to 81), with no Outfit page because the 8 outfits come only with the Kits; or add an Outfit page of the 8 Kit outfits with its own rewards, kept out of All?", "since": "2026-11-16" }
- { "gate": "studio_ui", "ask": "OK to upload one picture, the icon sheet atlas-v7 (atlas-v6 unchanged plus 21 small icons for the new kill effects, auras, win effects and trails, made from the effect textures you approved), done by Claude in your Chrome and checked pixel for pixel? It costs nothing and stays Studio-only until the Release 2 switch-on; without it those cards show a frame of the effect itself.", "since": "2026-11-16" }
- { "gate": "studio_ui", "ask": "About 75 minutes with no game open on the PC and the display awake for the Slice 12 checks: chest opens with the new items and each chest's every-item odds sheet, the reveal of a won kill effect, aura, win effect and trail, the Workshop under a test region setting, the new Index pages, then the chest, cutscene, icon, dressing-room, wear and effects checks again and the structural playtest. Claude drives Studio; nothing for you to click.", "since": "2026-11-16" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place in Studio (File > Save to Roblox) once Slice 12 is reviewed and proven: MetaConfig, Theme, the new LootRules, LootProbe and LootHarness, CrateService, StoreService, IndexService, HubStatusService, PolicyGate, WardrobeRules, Wardrobe, MetaUI, UIKit, IconRects, HubShowpieces, ChestCutscene, WorldProbe, MetaHarness and the hidden odds sheet in StarterGui. All of it is Studio-only until the Release 2 switch-on, and saving publishes nothing.", "since": "2026-11-16" }

No spending. No questionnaire change: the Gem Chest is already a declared paid random item, and the Workshop sells fixed items. Ask 53 is unchanged, because Slice 12 adds no saved field in Release 2. The Release 2 publish stays K3b's `live_publish` gate.

ARCHITECTURE COMPLETE
