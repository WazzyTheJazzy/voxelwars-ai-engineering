# Giant Pumpkin Weigh-Off Drop 4: the Harvest Season

Working title. This brief adds to `prompts/v2-player-first.md`: its principles 1-9, "Who we're designing for" and
"Hard constraints" all still apply.

## Mission

Aiden, 2026-10-14, after Drop 3 went live (place version 258):

> "Looks great, feels great, content is now our weakest link. We need some way to keep users engaged for months
> through this loop. It is currently fall right now so a big fall content drop with ads would be a huge starter."

His calls the same day:
- **Free content; paid items later.** The season adds nothing to buy; the existing passes and products stay as they are.
- **A costed ad plan first.** The Game Master brings the creatives, targeting and expected costs; Aiden sets the spend after.
- **Analytics read.** Creator Hub read only, through his Chrome.
- **No expedited review fee: earn the 250 first.** For the opening weeks the only players are age-checked users 16+ and his Trusted Friends (any age), and ads reach only them. The season has to make a 16+ player highly engaged, while staying Minimal and kid-safe for when under-16 players arrive.

## Today (measured 2026-10-14)

- **No players yet.** Since it went Public on 2026-10-11: 0 visits, 0 daily active users, 0 favorites. Day 1 retention reads 0.00% and the 8.8-minute playtime is most likely the team's own sessions (Creator Hub overview, 7-day moving averages; the games API).
- **The audience gate.** Creator Hub's Manage audience: the game is available to players aged 16+ (and trusted friends). To open it to players under 16 and more regions, one step is incomplete: "Reach 250 highly engaged players" (0 so far). Roblox reviews data from those players to confirm the game is appropriate; a refundable fee can speed up the review. Content rating, ID verification and 2-step verification are done, and the Kids & Select publishing fee is waived (Roblox Plus). The game's natural audience is mostly under 16, so this gate comes first.
- **The content model** (`Content.luau`, `Balance.luau`; the mirror is the record):
  - seven pumpkins, rarity 1-5 (Patch, Sugar Pie, Lumina, Jarrahdale, Cinderella, Peanut, Atlantic Giant), each a Crops row with a price, stock, shop chance, growth constant, value per lb, palette, a "moon" overnight flag and an `availableFrom` / `availableUntil` window (all open today);
  - four looks (mutations) with multipliers: Frosted, Golden, Moonlit, and the festival Jack-o'-Lantern, whose share drops to 0 at `Balance.Mutation.FestivalEndsAt` (2026-11-01 00:00 UTC), with its own Index column;
  - the stall restocks every 300 s on a seeded window, with a pity Atlantic Giant;
  - the 10-minute weigh-off with rosettes, the ribbon ladder, the 7-day gift calendar, the Index with row rewards, welcome-back growth (8 h cap);
  - buglist #1: a limited crop becomes unplantable once `availableUntil` passes. Decide before the first limited crop.
- **The world** (Drop 3): four reserved areas with build spaces, entry points and a 75-part allowance each (Market Lane, Festival Field, the Glasshouse Garden, patches 7 and 8). 780 of 880 parts are used; Hub is at 199 of its 200.
- **Known clarity gaps** (both Drop 3 fresh-eyes runs and blind play; architecture-v2-drop3.md decisions 53 and 58): the round marker has no words or countdown; ribbons against rosettes, with no "you placed 3rd"; the action bubble covers the weight and RIPE tags; the first weigh-off card stacks over the plot; the top bar covers world signs, the stall panel sits under it and cuts its fourth card; the ribbon bar's flag; whether a weighed pumpkin was sold or entered; nothing calls a player back to a ripe pumpkin; the weigh-off's +10 away from the stage; the gift panel opening itself; small plaque and podium text. A season that adds events and timers has to fix the ones it leans on.

## What the research says (reports/v2/100, sources there)

- **The gate.**
  - A "highly engaged player" (HEP) is age-checked and meets Roblox's unpublished bars for account tenure, playtime in this game, and a purchase anywhere on Roblox in the last 60 days. The threshold is 250 HEPs within 60 days (cut from 500 in August); staying eligible needs 25.
  - The expedited review costs 50,000 Robux per the live docs (100,000 in June; check the Pay button). It takes 48 hours, and the fee is refundable after 90 days if the game is in good standing with 25 HEPs.
  - Ads are not served to players the game is not eligible for. The Engagement objective (beta) targets age-checked HEPs, and their sessions count toward the threshold.
- **Ranking.** Recommended for You now uses a 28-day view. Its top signals are play-through, first-play bounce, play days per user (D1, D2-7, D8-28) and playtime, then co-play days and spend. Engagement from ad-acquired players is excluded, so ads buy plays and HEPs, not ranking.
- **What held players:**
  - in Grow a Garden: rotating stock, weekly exclusives claimable only while online, and growth while away;
  - in fall events: two to five weeks long, with an event currency, short timed moments and a shared goal;
  - the warning: weekly events were hard to keep fresh, so the leader moved to depth (an encyclopedia, 24-hour challenges, a permanent system);
  - Roblox's guidance: content every two weeks to a month, and limited-time goals that take most players weeks.
- **Benchmarks** (GameAnalytics 2025): D1 median 11.5% (top decile 18%), D7 1.6% (5.2%), D30 0.46% (1.4%).
- **Policy:**
  - Scarcity must be genuine. Countdowns must be accurate and never restart themselves, and calls to action for minors stay neutral.
  - Personalized notifications go only to opted-in users 13+, at most one a day.
  - Paid random items need odds and PolicyService; free random rewards need neither.
  - Halloween stays cute. Mild fear (jump scares, creepy NPCs, ominous music) is the next label up.
- **Free promotion:**
  - Roblox Events: 7-30 days works best, with Notify Me. Off-platform featuring is free if submitted 7+ days ahead.
  - Update announcements: 60 characters, once every 3 days.
  - Ad campaigns: up to 25 rotating 16:9 thumbnails (1920x1080).

## Goals

1. **Months, not minutes, measured in play days.** Give every player a reason to come back on day 1, days 2-7 and days 8-28, plus a goal that lasts until the season's finale. Build it so most new content is a config row on a calendar, not a new build each week.
2. **Fall now.** It opens in time for Halloween week and runs through November.
3. **Players through the gate.** The first weeks are designed so the players the ads bring (16+ for now) become highly engaged, so the game opens to under-16 players.
4. **A launch campaign.** Ad creatives, targeting and a costed plan for Aiden's spend, timed with the season's opening.

## Design limits

- **Same game, same look:** the painted voxel fair, cosy, nothing scary. Halloween stays friendly (lanterns, costumes, carved pumpkins) so the label stays Minimal.
- **Nothing new to buy** (Aiden, 2026-10-14). No new product, price or pass change. No paid random items, no gambling look, no free text, no rewarded media.
- **Save-safe:** a new saved field is allowed only as an additive migration with drills (an old save upgrades and keeps everything; the live build reads a new save), and schema-guard must show it as additive.
- **Every Drop 3 system keeps working**, and the world stays within its budgets; a reserved area opens only within its allowance.

## How the run works

1. **Baseline** (Game Master): done above, plus the research memo (`reports/v2/100-research-retention-and-ads.md`).
2. **Direction** (roblox-architect, TYPE B, then the experience-designer's board): the season's shape with a recommendation, the calendar, and the looks of the new content. Aiden picks.
3. **Blueprint** (roblox-architect): `architecture-v2-drop4.md`.
4. **Build:** luau-scripter (the season systems and the clarity fixes), world-builder (the area that opens, the fall dressing), experience-designer (the GUI and FX), Game Master tooling.
5. **Verify:** reviewer PASS, mirror-gate PASS with schema-guard additive or UNCHANGED, playtester 8/8, drills for any saved field, walkthrough `Level completed: yes`, blind play, fresh eyes, a before/after board.
6. **Release:** the board first, then the clean-up and preflight, then Aiden's Alt+P; read-only verification, the schema snapshot, the records.
7. **Launch:** fall thumbnails and icon, the ad creatives, and the costed campaign for Aiden's go.

## Hard constraints (from v2, unchanged)

- **The game is live.** Never publish work in progress (Alt+P is Aiden's). Every Studio write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.
- **Isolation:** never touch `gamemaster/`, the HOLD FAST place or its universe. The CI key is never used for this public universe.
- **Process:** never `--force` a gate, delete repo files, or request computer-use for Studio. When Studio needs a click, ask Aiden.
- **Kid safety:** label Minimal, no free text, no paid random items, no gambling look.
- **Purchases:** product and pass ids are fixed.
- **Scripts:** changes go through luau-scripter, the only code writer.
- **Spending** (ads, the review fee) is Aiden's alone.
