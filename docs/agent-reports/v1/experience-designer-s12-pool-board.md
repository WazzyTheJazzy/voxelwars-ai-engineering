=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, the P pool-table review page
Studio: none (board)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s12-pool-board.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md
Mode: board

SUMMARY: One phone-readable page for asks 66-71. It has six decision cards up top, then both chests item by item. Each item row shows its picture, slot, rarity, New or Existing, today's chance and the proposed chance. After the chests come the Workshop price table, the Index page table and a "How to answer" line. A check script re-derives every chance from the page's own text and passes: both chests sum to exactly 100%, and every row matches the spec. One player-facing problem turned up while cropping the effect cards: two pairs of the new effects get identical pictures (issue #1).

BOARD:
- File: T-Interactive/games/voxelwars/reports/v1/wardrobe-art/s12-pool-board/index.html (87,294 bytes, no script)   Frames: 9 sections   Directions: single (a decision page; every ask carries its proposal and its alternative)
- Images: 81 files in img/ beside the page, 413,451 bytes in total (largest 17,478). They are 52 item icons (64 px PNG cells cut from atlas-v6), 21 effect cards (96 px PNG) and 8 host stills (270x200 JPEG). Nothing new was rendered.
- Effect cards are what CosFx.CardImage shows. For a kill effect, aura or win effect, that is frame 0 of the Card emitter's frozen soft texture, tinted with the emitter's colour (read from world/43f_file_fx.luau). For a new trail, it is the left square of its texture. The 5 existing trails keep their atlas-v6 icons.
- Top: one paragraph on what Slice 12 does, then four facts (Wood 21 -> 43, Gem 25 -> 53, 37 new items, 73 different items) and links to each section.
- Six decisions: one card per ask (66-71), each with Proposed, Or and Trade-off (text below).
- How to read: what a chance means (per open, split evenly over the tier) and what the dash means. It explains the 4-decimal values against the game's 2 decimals, using the spec's own examples (7.00%, 0.17%), and has a tag legend (New, Existing, Spec change, Glows when worn).
- Wood Chest: chips for 250 Gold, 43 items (21 today), pity and the tier range. A tier summary gives each tier's chance per open, its refund, items today -> proposed, and paired bars for each item's chance today and new. Then the 43-row table grouped by tier. Each tier header carries its total (62 / 26 / 9 / 3), and the footer row reads "62 + 26 + 9 + 3", 100%.
- Gem Chest: the same layout for 53 items, plus the pity line (Legendary 81.25% / Mythic 18.75%). It adds a strip of the 8 items that glow when worn: still frames of Flame Halo, Prism Halo, Starfall Cape and Void Cape, and of Crown, Ember Lantern Crown, Phoenix Cape and Thunder Cape, from the approved Mythic and Legendary boards. The footer row reads "35 + 38 + 19 + 6.5 + 1.5", 100%.
- Spec changes: the two changes are marked in both chests, 12 row marks in all. The rows are tinted, with a "Spec change: added to <chest>" or "also in <chest>" tag on Nightcap, Bolete Cap and Plaid Cloak (Uncommon) and on Stargazer Hat, Antler Crown and Frost Cape (Epic).
- Other tags: Snow Flurry carries "Stays in Wood (ask 68)". The 5 existing trails carry "New look". Items in both chests carry "Also in <chest>".
- Workshop: one row per rarity, with the Gold price and Gem price and how many items each price covers: 43 for Gold (12 / 13 / 13 / 5) and 30 for Gems (8 / 13 / 9). The table notes that the Gem prices for Uncommon (100) and Rare (150) are set but unused, and what the Workshop sells under ask 69's alternative.
- Index: for each page, items today -> proposed, the half-way threshold and the Gems at half and at all. It covers the 3 new pages, the 3 pages that grow, All 44 -> 81, and the alternative Outfit row (8 items, not in All, rewards to set).
- How to answer: reply in chat with the card numbers and Yes, or the change, for example "66-68 Yes, 69 keep Wood open, 70 Yes, 71 add the Outfit page". To move an item, name it and the chest and tier.

The six decisions as written on the page:
- 66 "Pool table: Wood 43, Gem 53".
  - Proposed: The 16 new hats and capes and the 21 new effects go into the chests as the wear and effect boards proposed, with two changes. The 3 new Uncommon hats and capes (Nightcap, Bolete Cap, Plaid Cloak) also go in the Gem Chest, and the 3 new Epic ones (Stargazer Hat, Antler Crown, Frost Cape) also go in the Wood Chest. No tier then holds fewer than 5 items. Wood holds 43 items and Gem 53; 23 sit in both, 73 different items in all.
  - Or: The boards as drawn (Wood 40, Gem 50), or name any rows you want moved.
  - Trade-off: As drawn, the Wood Epic tier keeps 2 items at 1.5% each, more likely than any single Wood Rare (0.69%), and a Wood pity open gives a duplicate once you own both. The Gem Uncommon tier keeps 2 items at 17.5% each, so 35% of Gem opens become refunds once you own both. The change fixes both. Those 6 items stop belonging to one chest only.
- 67 "Prices, odds, pity and refunds stay as today".
  - Proposed: Both chests keep today's price (250 Gold, 100 Gems), tier odds, pity (Wood: Epic or better within 40 opens; Gem: Legendary or better within 50) and duplicate refunds. Odds changes wait for the pricing pass after Slice 12. This also answers the odds and refunds part of ask 18.
  - Or: Change tier odds, pity or refunds now, together with the new pools.
  - Trade-off: Tiers and pity feel the same: a Legendary or better stays 8% per Gem open. Each single item gets rarer because its tier holds more items. A given Gem Legendary goes from 0.93% to 0.50% per open, and a given Mythic from 0.375% to 0.167%. The odds sheet shows players these exact numbers.
- 68 "No season or Robux sets yet; Snow Flurry in Wood".
  - Proposed: All 21 effects go in the chests now. No effect set (Void, Star, Storm) becomes a season or Robux set in Release 2, 21 effect rows is the number, and Snow Flurry stays an Uncommon in the Wood Chest. The season system is built now and stays unused; the first seasonal chest comes later with its own set of 6-10 items. This answers ask 64.
  - Or: Hold one set back for a season or for Robux, or keep Snow Flurry for a winter season.
  - Trade-off: Holding a set back gives the first season something ready to offer, but it thins the chests now and changes the tables below. A Robux set also needs its own pricing round. With Snow Flurry in the Wood Chest now, it cannot be a winter-only item later.
- 69 "Restricted regions: close both chests".
  - Proposed: Where Roblox restricts paid random items for a player, or does not answer, both chests close for that player and a Workshop sells every chest item at a fixed price instead (43 items for Gold, 30 for Gems). This follows your "we follow guidelines" as it was read on 2026-11-09. The player's Wood pity count is kept.
  - Or: Keep the Wood Chest open there, as the live game does today, where only the Gem Chest closes. The Workshop then sells only the 30 items that are in the Gem Chest alone.
  - Trade-off: Closing both is one simple rule for every chest, and those players can still get any item directly, but they lose the fun of opening Wood Chests. Keeping Wood open keeps that fun and rests on Gold never being bought with Robux there, since the passes are already off for those players.
- 70 "Workshop prices by rarity".
  - Proposed: An item any Gold chest holds costs Gold: Common 500, Uncommon 900, Rare 1,500, Epic 3,000. An item only the Gem Chest holds costs Gems: Epic 300, Legendary 400, Mythic 500. These match the weekly Shop where rarities overlap, and this week's featured item keeps its Shop price.
  - Or: Change any price. All of them are placeholders until the pricing pass.
  - Trade-off: A fixed price is a much cheaper way to a chosen item than the chests: a chosen Mythic costs 500 Gems, against a 0.167% chance per 100-Gem open. Only players Roblox restricts ever see the Workshop, and a player whose answer is still loading never counts as restricted.
  - The Workshop note below the price table adds: 500 Gems is one Gem Vault, your R$399 ceiling.
- 71 "Index: three new pages, no Outfit page".
  - Proposed: Add Kill Effect (6), Aura (5) and Win Effect (5) pages that pay 10 Gems at half and 40 at all, like the other item pages. Drop Trail grows from 5 to 10, Head from 5 to 15, Cape from 6 to 12, and All from 44 to 81. No Outfit page, because the 8 class outfits come only with the Kits.
  - Or: An Outfit page of the 8 Kit outfits with its own rewards, kept out of All.
  - Trade-off: Without an Outfit page, every item page can be finished from the chests or the Workshop. An Outfit page gives Kit owners a collection to finish, but only getting all 8 Kits fills it. Bigger pages need more items for a reward: Head's first reward moves from 3 of 5 to 8 of 15.

CHECK (T-Interactive/games/voxelwars/tools/kit/check_pool_board.py, PASS, exit 0):
- How it works: the script reads the text a reader sees on the page, not the build script's data. It re-derives every chance with exact fractions.
- Wood: 43 items, tiers 12 / 13 / 13 / 5. Tier chances 62 + 26 + 9 + 3 = 100, the same as today's MetaConfig Odds. Each item = tier chance / items in the tier. The per-item fractions sum to exactly 100%. The 4-decimal values shown add up to 100.0003%; that is rounding only.
- Gem: 53 items, tiers 5 / 13 / 13 / 13 / 9. Tier chances 35 + 38 + 19 + 6.5 + 1.5 = 100. The per-item fractions sum to exactly 100%; the shown values add up to 100.0001%.
- Every row equals the spec's row in order: id, name, slot, rarity and per-item %. Every tier header and summary row equals the spec's summary table: weight, items today and proposed, each today and proposed. The refunds equal the spec.
- Today: each Existing row is in today's live pool. The parser reads MetaConfig's Crates fields and finds Wood 21 (7 / 6 / 6 / 2) and Gem 25 (2 / 6 / 6 / 7 / 4). Each Existing row shows tier chance / today's tier count. Every New row shows a dash.
- Counts: 23 items in both chests, 73 distinct (36 existing, 37 new). The spec-change marks are exactly the 6 rows, in each chest.
- Workshop: each shown price equals the spec. Each item count equals the page's own pools: 43 for Gold, 30 for Gems (Epic 8, Legendary 13, Mythic 9).
- Index: each page's today and proposed count equals the spec (the today counts come from C135 #12). The page counts sum to All: 81 proposed, 44 today. Each half-way threshold equals Progression.IndexThreshold (ceil of half), and the rewards are 10 / 40 Gems (Classes 20 / 100).
- Prose: 145 numbers in the page's text outside the tables all occur in the spec or in asks 66-71.
- Pictures: every `<img>` file exists, img/ holds no unused file, and the total is under budget.
- Page contract: the page starts with `<title>VoxelWars Loot Tables</title>` and the viewport-fit meta, has no html/head/body/script tags, loads fonts only from Google Fonts, and has the dark tokens in both places, an explicit body background and the 16 px gutter.
- Control: a copy of the page with Pumpkin Hat changed by 0.0001% FAILS with 2 findings (the derived chance and the spec row).
- Builder: T-Interactive/games/voxelwars/tools/kit/make_pool_board.py rebuilds the page and img/ from the spec, MetaConfig and the existing art. Python writes use newline="\n".
- Looked at in the in-app browser at 375 px (light theme): the page never scrolls sideways, all four tables fit inside their boxes at 375 px, and all images loaded. At 1280 px the page did not scroll sideways either.

DIRECTIONS:
- Single "Decision page": the six open asks as cards, then the evidence for each (the two chest tables, the Workshop table, the Index table). The look uses the game's own type (Luckiest Guy for the chest names, as in the game's titles) and the game's rarity colours (exact in dark mode, darker in light mode for contrast). Item icons sit on a dark plate with a rarity stripe. Trade-off: the page is long (96 item rows) so every item and number is visible without a tap; the tier summaries above each table give the quick read.

CHOICES FOR AIDEN:
- 66 Pool table: Wood 43 / Gem 53 with the two changes (proposed) | the boards as drawn (Wood 40 / Gem 50) | move named rows
- 67 Prices, tier odds, pity and refunds: keep as today (proposed) | change them now
- 68 Seasons: no season or Robux sets in Release 2, 21 effects, Snow Flurry in Wood (proposed) | hold a set back or keep Snow Flurry for winter
- 69 Restricted regions: close both chests and open the Workshop (proposed) | keep the Wood Chest open there
- 70 Workshop prices: Gold 500 / 900 / 1,500 / 3,000, Gems 300 / 400 / 500 (proposed) | change any price
- 71 Index: Kill Effect, Aura and Win Effect pages, no Outfit page (proposed) | add an Outfit page kept out of All

SPEC: none (the accepted architect spec is the source; no experience spec this run)

PRINCIPLES CHECK:
- 1 World first: PASS — the proposal adds a panel only for a real list: the odds sheet of 43 and 53 items. The Workshop is a mode of that same sheet, not a new screen.
- 2 Show, don't tell: RISK — every item on the page and in the planned sheet has its picture. But 2 pairs of new effects share an identical card picture, and some single-frame cards read weakly (issue #1).
- 3 Every action answers back: PASS — a won effect plays for real in the chest reveal (spec decision 8). A Workshop buy reuses the existing Bought result. Nothing on this page changes feedback.
- 4 One clear goal: PASS — the new Index pages add collection goals that can all be completed. The goal chip stops telling a restricted player to open a Wood Chest they cannot open (spec finding #9).
- 5 The fair is alive: PASS — no world change. The Wood Chest showpiece stops greeting restricted players, which is honest, and the Gem Chest already did so.
- 6 Players' words: PASS — the copy is the game's own (Chance per open, Owned, Buy, Rewards claimed). Percentages appear only as odds, which the rules require before purchase.
- 7 Phone first: PASS — the page reads at 375 px with no sideways scroll. The in-game sheet as specced has 52 px rows, 44 px Buy and Close buttons, and Scale sizing.
- 8 Calm, kind and honest: PASS — exact per-item odds and the pity line appear where the chests are sold, with no countdown. The page states the honest costs: each item's chance about halves with unchanged tiers (spec R1), and a fixed-price Mythic is far cheaper for restricted players (spec R2). Both are Aiden's calls.
- 9 Test hooks never shape the UI: PASS — the planned rows are ItemOddsRow_<Id> and the tabs <PageId>Tab, and the tests read state from attributes. No visible text is a hook.

HANDOFF:
- none (board)

ISSUES:
#1 [MEDIUM]: Two pairs of new effects have the same card picture
Location: world/43f_file_fx.luau Card emitters, read by CosFx.CardImage; also the spec's atlas-v7 plan ("the Card emitter's frame 0, tinted"); see img/KillFx_Confetti.png = img/WinFx_Confetti.png, img/KillFx_Leaves.png = img/Aura_Leaves.png
Expected: each of the 21 effects has its own picture in the odds sheet, the Index, the Locker and the reveal card.   Actual: Confetti Pop and Confetti Shower are both one red confetti piece (Fx_Confetti #FF5A5A). Leaf Pile and Leaf Swirl are both one orange leaf (Fx_Leaf #E07A2E). They are byte-identical after cropping. Fireflies reads as a single dot and Poof as a white blob.
Impact: in a 53-row or 43-row odds sheet, and on the Index pages, a player cannot tell those two pairs apart, and a few cards do not say what the effect does.
Fix: experience-designer — in the atlas-v7 step, draw each cell from more than one emitter of its template, or pick a different emitter where two cards collide. For example, Leaf Swirl uses its AuraRing in #C9862E, and Confetti Shower uses the three confetti colours. Show all 21 cells side by side on the contact sheet for Aiden. If the CardImage fallback must match, luau-scripter or world moves the Card attribute on those templates.
#2 [LOW]: The prose-number check proves membership, not meaning
Location: tools/kit/check_pool_board.py, section 4
Expected: a wrong number in the text is caught.   Actual: a number in the text passes if it occurs anywhere in the spec or the asks. A control that changed "43 items" to "44 items" in a card passed, because 44 appears in the spec. The tables are checked numerically, value by value.
Impact: a wrong number in a card's text that also appears elsewhere in the spec would go unnoticed. All six cards were proofread against the spec and the asks.
Fix: experience-designer — none needed for this page. If the page is rebuilt with new numbers, proofread the card text against the asks again.
#3 [LOW]: Dark mode not seen by eye
Location: index.html
Expected: one look in dark mode.   Actual: the in-app browser shows local static previews in light mode only. Every colour is a token, redefined in both dark blocks; the check script proved those two blocks exist.
Impact: a contrast slip in dark mode would only show once the page is published.
Fix: Game Master — take the preview at publish (desktop and phone, light and dark) before sending the link.

WAITING ON AIDEN:
- pricing: asks 66-71, already filed in state.json; this page is how he answers them (no new ask)

READY FOR REVIEW
