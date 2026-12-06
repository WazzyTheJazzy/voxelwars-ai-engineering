# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 drop 4 "the Harvest Season", step 2: the blueprint | Studio: none (no Studio access; the world from architecture-v2-drop3.md and world/d3-drop3-inventory.json) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/101-roblox-architect-drop4.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop3.md (decisions 1-59) on architecture-v2-drop2.md, architecture-v2.md and architecture.md; mirror src-mirror/ (41 scripts, v258) | Task: TYPE B expansion, the Harvest Season. A fall season that keeps players coming back for months, opening in time for Halloween week (brief prompts/drop4-harvest-season.md, research reports/v2/100), built from the Game Master's proposal. Coordinator, 2026-10-14: Aiden pays no expedited review fee, so the opening weeks serve age-checked 16+ players and his Trusted Friends only.
Task type: B | Genre: cosy pumpkin-growing contest (Simulation), the existing live game Giant Pumpkin Weigh-Off
Kits: T-Interactive/kits/README.md | Content label target: Minimal
HOOK: You grow your own Prize Pumpkin all autumn: tend it every day and it grows more each time, and on 28 November everyone's is weighed at the Grand Weigh-Off.
ORIGINALITY CHECK: PASS
Originality source: online (web search 2026-10-14: Grow a Garden 2 "Fall Harvest" Atlantic Giant guides, Grow a Garden "Ghoul Garden" Halloween guides, a search for a Roblox weigh-off game; rblxdb.com HTTP 429; roblox.com/charts rendered empty), on top of the Drop 1-3 checks
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 824 (hard limit 1200; actual before this cycle 780)

## How to read this document

- **Format.** This is a blueprint delta, following this game's convention for Drops 1-3. It becomes `architecture-v2-drop4.md` and wins wherever it disagrees with drop3, drop2, v2 or v1. Everything not named here is unchanged.
- **Two builds.**
  - The opening build ships before Friday 23 October. The season then opens by itself at 16:00 UTC that day, because every date is a config row read against server time.
  - A second build (target Friday 13 November, deadline Friday 20 November) adds the ceremony, the Hall of Fame and the collections. The scope cut is near the end.
- **Aiden's decisions applied everywhere:**
  - free content, nothing new to buy (2026-10-14);
  - no expedited review fee (2026-10-14). The opening weeks serve 16+ players and Trusted Friends, so the competitive and show-off parts are in the opening build.
- **The brief's eight asks:**

  | # | Ask | Section |
  |---|---|---|
  | 1 | Alternatives | Alternatives considered |
  | 2 | Calendar | The season calendar |
  | 3 | Play days, 16+ players, measuring the 250 | Play days |
  | 4 | Clarity fixes | Clarity fixes |
  | 5 | Data | Player Data |
  | 6 | Policy | Monetization and Policy |
  | 7 | Scope cut | Scope cut |
  | 8 | Gates | WAITING ON AIDEN |

## Core Concept

One season, Friday 23 October to Monday 30 November, built on the existing loop:

- **The Prize Pumpkin.** Every player grows one Prize Pumpkin in a named bed at Festival Field, now opened as the Prize Pumpkin Field.
  - The first tend plants it.
  - Each day's first tend grows it more than the last.
  - Up to three extra tends a day, three hours apart, add a quarter of that day's growth each.
  - A missed day still adds a little; it never dies.
  - Nothing bought affects it.
  - On Saturday 28 November at 18:00 UTC the Grand Weigh-Off weighs every Prize Pumpkin. Medals (Bronze, Silver, Gold, Champion) and coins go to every grower, with a global top 10.
- **A weekly variety.** Each Friday a new fall variety goes on sale for its week. Held seeds plant forever, and all four return in the last week.
- **A weekly race.** Each week has a global race for the heaviest pumpkin of that variety, with a fresh start every Friday.
- **Fair evenings.** Twenty minutes every hour favour one look at the weigh-in, with an honest countdown.
- **Halloween week.** Lantern Nights, a dressed field and lantern faces for Prize Pumpkins.

**The genre lens.** The weigh-off lens already sets one giant per plot and "sell now or keep growing". The season adds the real giant-pumpkin grower's year: one champion tended all season for one big weigh-off. The 10-minute weigh-off, the ribbons, the Index and the economy are untouched; the season sits on top of them.

## Alternatives considered

| | A: Prize Pumpkin Season (recommended) | B: Harvest Festival | C: Free season track |
|---|---|---|---|
| Backbone | One Prize Pumpkin per player, tended daily (extra tends optional), weighed at a fixed-date Grand Weigh-Off, with a global race and medals | An event currency (Fair Tickets) from every weigh-in, place and fair evening, spent at a Festival Booth in Festival Field on fall seeds, decorations and faces. A per-server Harvest Basket fills with the lbs weighed in the server and sets off a 15-minute all-looks evening plus bonus tickets for everyone present. | 30 free tiers fed by daily and weekly tasks, rewarding seeds, coins, decorations and titles |
| Shared with A | — | Weekly varieties, fair evenings, Halloween week, the calendar | the same |
| Strengths | Works in a one-player server. One goal spans all 28 days of the ranking window (D1, D2-7, D8-28 are tends). A daily ritual that is measurable as play days. Purchase-proof competition for 16+ players, with show-off size in a shared field. Almost every reward is a number, not new art. | Every action pays twice, so progress is constant. The booth gives choice. The basket makes co-play spikes. It is proven in Grow a Garden and Adopt Me fall events. | A familiar framework that Roblox recommends; easy to extend each season |
| Costs and risks | A daily walk to the field (15-19 s). The finale ceremony and Hall of Fame are in build 2. The weekly race inherits the passes' effect on weight (disclosed). | A second currency in a live economy with no economy-designer, plus 10-20 booth prices to set. A shop UI and per-item art; the booth reads like a store although nothing is sold. The basket needs busy servers, and servers hold 0-2 players today. The research warns weekly events are hard to keep fresh (the booth needs new stock weekly). No single goal reaches day 28. | Needs about 30 reward items with art. A "pass" look invites confusion with Robux passes before paid items exist. Task tracking and a track UI are a full build; no social finale. |
| HEP fit (16+) | Global top 10s, medals to Champion, extra tends reward 2-4 sessions a day, the biggest giant in the field | Ticket totals and server baskets are weak status for adults | Tier count is visible only to the player |

**Recommendation: A.** It is the only shape that:
- holds a lone player for 28+ days;
- gives 16+ players a fair global contest;
- leaves the live economy alone.

B's best idea, a shared moment, is kept as the Grand Weigh-Off finale, which is global instead of per-server. The experience-designer's board can show A against B (the field at Lantern Night and the tend moment, against the booth, the ticket counter and the basket filling).

**Cut from the Game Master's proposal:**
- **Weekly quests.** The extra tends and the weekly race carry each week, and quests need a tracker, a panel and probably a schema v4.
- **A themed per-server weigh-off.** The weekly variety race replaces it, globally, without touching the reviewed ContestService.

## Originality Check

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Grow a Garden 2 (about 400-450K concurrent, Aug-Sep 2026); Fall Harvest event to 2026-09-30 | Many crops, multi-harvest. A separate Fall Harvest world with its own currency (Leaves). An Atlantic Giant Pumpkin event seed for 600,000 Leaves or 379 Robux that grows without limit, is multi-harvest and is immune to mutations; no weigh-off and no tending. | One free Prize Pumpkin per player that can't be bought or harvested. It grows only by tends, and it is weighed once, across servers, on a fixed date. Medals and a global top 10. | Title stays Giant Pumpkin Weigh-Off. The season is "Prize Pumpkin Season", not "Fall Harvest". Art centres on the scale and the named beds. | A fair with a weigh-in stage and a field of six named beds beside it. No separate world, no teleport. |
| Grow a Garden, "Ghoul Garden" Halloween (2025; guides report 2026 too) | Candy currency, Halloween seeds including "Great Pumpkin" and "Jack-O-Lantern", event weathers that mutate growing crops, Robux-sold event items, pets | No event currency, no weather on growing crops. Looks are rolled at the weigh-in from the pumpkin's real age; a fair evening only shifts which of the four existing looks shows, on a published schedule. Nothing sold, no pets. Our giant is the "Prize Pumpkin" (we avoid "Great Pumpkin"). | No "garden", "ghoul" or "Great Pumpkin" anywhere | Unchanged fair; Halloween is lanterns and lantern faces |
| Adopt Me Halloween 2025 (weekly parts, candy from minigames, limited pets) | Weekly content parts, currency, minigames | Weekly parts are a coin-bought variety whose held seeds never expire, plus an encore week; no currency, no minigames | unchanged | unchanged |
| Pumpkin Carving Simulator | Carving for candy | A lantern face picked from six for your own Prize Pumpkin, Halloween week only, cosmetic | unchanged | unchanged |
| Real weigh-offs (Half Moon Bay, 12 Oct 2026, 2,389 lbs; the B.C. weigh-off) | not games | The theme the title already names | — | — |

Verdict: PASS. The loop stays distinct: a single tended giant and a fixed-date global weigh-off on top of the 10-minute contest. Metadata and place structure differ from every listed hit. The one shared flavour (timed moments favouring a look) is framed as fair evenings, not weather, and keeps our existing four looks.

## Content Label

Minimal, unchanged. Halloween stays friendly. What we will not put in:
- **Fear.**
  - No ghosts, skeletons, bats, ominous music, jump scares or darkness.
  - Lantern Night is warm light. ClockTime stays 16.5.
  - Lantern faces come from six friendly designs (smile, wink, star eyes, kitty, "wow", sleepy) with no teeth and no angry or scary face.
  - Costumes are cute (a starry hat, a scarecrow hat, cat ears, a pumpkin hat).
- **Violence or harm.** None.
- **A gambling look.**
  - No odds, multipliers or reels shown.
  - An evening says "More Moonlit pumpkins", never "x3".
  - The Prize Pumpkin is fully deterministic (no look, no roll).
- **Romance and crude humour.** None.
- **Free text.**
  - No TextBox.
  - Faces are pick-from-list.
  - Race boards and bed signs show Roblox DisplayNames only inside fixed templates, as the Records Board does.
- **Rewarded media feeds.** None.

PolicyService descriptors Aiden declares: **none** (unchanged). One standing question on looks for seeds bought with coins is raised under WAITING ON AIDEN (questionnaire).

## Kit Composition

Base: none. The petsim kit does not fit. Hazards still honoured:
- one ProcessReceipt, untouched;
- no custom chat;
- audio only from takes already verified in `content/assets.json` (no new id is needed);
- the store `GiantPumpkinPlayer_v1` is never renamed;
- clients only prompt purchases.

## Retention Design

- **First 60 s (bounce).** Unchanged from Drop 3: you arrive in your patch, plot 1 glows, the host waves, and you plant, water and weigh by about 45-60 s.
  - Nothing of the season reaches the HUD before the first weigh-in. The event chip needs `PumpkinsSold` ≥ 1, and the Prize goal needs 2 weigh-ins and TutorialStep 6.
  - Only the world (autumn dressing, a fair evening's sky tint) may already show.
- **Visible progress every 30 s.** Drop 1-3's ticks, plus:
  - the weigh-off countdown under the round marker (after your first result);
  - the event chip's countdown;
  - the Prize Pumpkin's tend gains;
  - race boards that move as others weigh.
- **D1 return reason.**
  - Tomorrow's first tend adds 220 lbs (more every day), and today's extra tends open every 3 h.
  - The gift calendar's next day.
  - Overnight growth (8 h cap).
  - This week's race standing ("#4 this week").
- **Weekly live-ops slot.**
  - Friday 16:00 UTC: the season week turns by config (the next variety on sale, its race starts); no publish.
  - Saturday 16:00 UTC stays the slot for any republished config change.

## The season calendar

All times UTC. Every row is config read against server time (`SeasonService.now()`), so no week needs a republish once the opening build is live. Unix times are what the scripter types.

| When | Unix | What happens |
|---|---|---|
| Fri 23 Oct 16:00 (opening, week 1) | 1792771200 | The Prize Pumpkin Field opens (the gate swings open; the host announces it). Prize planting and tends begin. Porcelain Doll goes on sale (500 coins). This week's race: heaviest Porcelain Doll. Fair evenings start at 16:07:30 (Golden Hour, First Frost and Harvest Moon in turn). |
| Mon 26 Oct 00:00 (Halloween week) | 1792972800 | The field's Halloween set and the NPC costumes appear. Lantern faces open (S1). Evenings rotate Lantern Night, Golden Hour, Lantern Night, First Frost, Lantern Night, Harvest Moon. |
| Fri 30 Oct 16:00 (week 2) | 1793376000 | Black Futsu on sale (1,500). Race: heaviest Black Futsu. Halloween weekend Fri 30 Oct - Sun 1 Nov. |
| Mon 2 Nov 00:00 | 1793577600 | Halloween ends: the set and costumes park, and the Jack-o'-Lantern look ends (`Mutation.FestivalEndsAt`, moved from 1 Nov). Evenings return to the three-way rotation. |
| Fri 6 Nov 16:00 (week 3) | 1793980800 | Fairytale on sale (2,500). Race: heaviest Fairytale. |
| Fri 13 Nov 16:00 (week 4) | 1794585600 | Kabocha on sale (4,000). Race: heaviest Kabocha. Build 2 target. |
| Fri 20 Nov 16:00 (week 5, encore) | 1795190400 | All four varieties back on sale. Race: heaviest fall pumpkin of any variety. Build 2 deadline. |
| Sat 28 Nov 18:00 (the Grand Weigh-Off) | 1795888800 | Tends close. Every planted Prize Pumpkin is weighed; medals and coins go out (at the finale, or at the next join). Build 2 adds the ceremony at the stage and the Hall of Fame. The week-5 race ends. |
| Mon 30 Nov 00:00 (season end) | 1795996800 | Fair evenings stop. The field keeps each player's final Prize Pumpkin and its result on show until the next season. |

- **The fair evenings rule.** Each hour from the season's opening hour, an evening runs from :07:30 to :27:30. The kind is rotation[(hour index mod n) + 1], from the rotation of the window that holds the slot's start.
  - The 7:30 offset keeps every start clear of the cart's busy window (arrival −60 to +68 s) and of the weigh-off call at :x1:30.
  - The end at :27:30 clears the next arrival at :29:00.
  - A 10-minute session sees an evening about half the time, and a 20-minute session most of the time.
- **Extending to a winter season.**
  - Append a `Content.Seasons` row (for example id 2, "winter2026", open Fri 11 Dec, finale Sat 30 Jan) with its weeks, evenings rotation, dressing window and Prize palette. Add winter varieties as Crops rows with `sales` windows, and new `FairEvents` rows (for example a Snowfall evening favouring Frosted).
  - Code reads the current season by time. The profile's season block resets by season id after recording the fall result, and the keepsakes persist.
  - A winter-only look (a new Index column) is its own drop.
  - New rows ship in a publish (the calendar is in the place file). Only the weeks inside a shipped season need none.

## Play days (and the 250 highly engaged players)

**The audience the opening weeks serve.** Aiden pays no review fee, so until 250 highly engaged players (HEPs) play within 60 days, the game reaches only:
- age-checked 16+ users;
- his Trusted Friends (any age).

The ads use the Engagement objective (beta), which targets age-checked HEP-qualifying players. Their sessions count toward the threshold but not toward ranking.

A HEP has an account-tenure bar, a purchase anywhere on Roblox in the last 60 days (the ad targeting handles that) and an unpublished playtime-in-this-game bar. Our lever is playtime spread over several days. Everything stays Minimal, so the same game is right when under-16 players arrive.

**What a 16+ player (an older teen or adult who chose a cosy pumpkin contest) gets that a young child might ignore:**

| Need | Opening build | Build 2 |
|---|---|---|
| A fair contest | **The Prize race:** a global top 10 by Prize Pumpkin weight. Purchase-proof: only tends and days count. Ties go to the earlier planter. | The Grand Weigh-Off ceremony; the permanent Hall of Fame (finale top 10) |
| A fresh start every week | **The weekly race:** global top 10 for this week's variety, reset every Friday. Every variety costs 4,000 coins or less, so a newcomer joins any week's race in the first hour. Instant Grow-boosted pumpkins stay out (proposal). | Weekly champions (top 3) recorded in the Hall of Fame, with keepsake medals and titles |
| Reasons to play several sessions a day | Up to 3 extra tends a day, 3 h apart. Gold is reachable in 22 tend-days at 4 a day (31 at 1 a day), and Champion (30,000 lbs) only at about 4 a day for 33 days. | "Overtaken" notifications (once a day at most, opted-in 13+) |
| Something to show | The biggest giant in the shared field (up to 20 studs, versus 12 for any normal pumpkin); your name on the bed sign and the boards; the medal on the bed sign | Medal on the gate rail; titles on the OwnerSign; the Hall of Fame |
| Depth | The Index grows to 44 cards; the existing ribbons, rosettes and the economy ladder to Atlantic Giant | Fall collection titles |

**A new player's play days:**
- **Day 0, the first 10 minutes of an ad-acquired 16+ player:**
  - 0-1 min: Drop 3's onboarding.
  - 1-3 min: the stall, the replant (TutorialStep 6), the Day 1 gift.
  - About 3 min (after the second weigh-in): the season intro. The host at the gate says "It's Prize Pumpkin season!", the chip says "Plant your free Prize Pumpkin" (decision 27), and a trail leads to the field.
  - About 3-4 min: they see five other beds and two boards with names, plant (+200 lbs), and see "Tended 1 day" and "Next tend 3 h".
  - 4-10 min: the Golden 4th harvest, plot 2 at 300 coins, this week's Porcelain Doll at the stall (New, until Fri 30 Oct), the first weigh-off result, a fair evening about half the time.
  - The come-back beat now names the Prize Pumpkin.
  - Their first Porcelain Doll weighed puts them on this week's race list if it is heavy enough. The board refreshes every 5 min.
- **Day 1:** the day-2 tend (+220), extra tends, gift Day 2 (2 Lumina seeds), overnight floats, the race standing.
- **Days 2-7:**
  - daily tends with a bigger gain each day (+380 on day 10);
  - Halloween arrives on Monday (day 3 for opening-day players): Lantern Nights, the dressed field, lantern faces;
  - Black Futsu and a new race on Friday;
  - gift days 3-7 (2,500 coins, Jarrahdale, 10,000, Peanut, Atlantic);
  - Bronze at tend-day 6-9.
- **Days 8-28:** new varieties and races (6, 13 Nov), Silver at day 14-20, Gold at day 22-31, the encore week, the countdown to the Grand Weigh-Off, and build 2's Hall of Fame, collections and titles.
- **Late starters.** A player acquired later gets the same arc from their start. Someone starting on 13 November can still reach Silver at 4 tends a day, and any player starting by 20 November reaches Bronze.

**What to measure to know the 250 are coming:**

| Measure | Where | Target and decision rule |
|---|---|---|
| HEP count | Creator Hub > Manage audience (Aiden's Chrome, read only, daily) | 250 within 60 days needs about 4 a day; aim for 6 a day from the second week of ads so the count passes 250 around the start of December. If it is below 20 after 7 days of ads (30 Oct), check plays and spend first, then the rows below. If the projected date passes 22 Dec after 14 days (6 Nov), Aiden revisits budget or targeting (spending gate). |
| Ad plays, CPP, playtime per play | Ads Manager (Engagement campaign) | Judge after 7-10 days, never pause in the first 48 h. Playtime per ad play ≥ 8 min. |
| D1 and D7 retention by acquisition source | Creator Hub Analytics | D1 ≥ 15% (the 2025 median is 11.5%), D7 ≥ 4% (median 1.6%) |
| Prize planting rate | Custom event `PrizePlanted` against onboarding step 6 | ≥ 60% of step-6 players plant. Under 50% means the intro is the problem. |
| Tend-days per player in the first 7 days | `PrizeTended` (value = tends that day) | Share of new players with 3+ tend-days in their first week: our leading proxy for "engaged". Compare its weekly count with the Manage audience growth to estimate the conversion. |
| Sessions a day | `PrizeTended` values 2-4 (extra tends) | ≥ 25% of tenders use an extra tend: the 16+ competitive pull |
| Weekly race entries | `WeekRaceEntered` | Entries per week rise week over week |
| First-session length and bounce | Creator Hub engagement (new users) | Median session ≥ 12 min; bounce unchanged from Drop 3 |

Trusted Friends may or may not count toward the 250 (unconfirmed). The plan does not rely on them.

## Core Loop

- **Unchanged.** The Drop 1-3 loop: buy, plant, grow, water, weigh (sell, ribbons, Index, weigh-off entry), spend. Server checks as before.
- **Two additions:**
  - **The Prize loop.** Walk to the field and tend.
    - Server checks: the season is open, the player has a patch and a writable profile, is in reach of their own bed, and has a tend left today with the gap respected.
    - Then: it grows, a medal arrives at a threshold, and the Grand Weigh-Off comes on 28 November.
    - Feeling: a daily ritual and a visible giant.
  - **The weekly race.** Weigh this week's variety.
    - Server checks: the committed harvest's server weight. An eligible new best is recorded.
    - Then you climb the global board, and you keep growing for a better place before Friday.
    - Feeling: a fair race that restarts every week.
- **Fair evenings change the weigh-in's look odds only.** The choice "weigh now or keep growing" gains "weigh during Harvest Moon for a Moonlit card".

## A. Experience

### A1. The season intro, once per session while the Prize is unplanted

- **Trigger** (client, `Client.Season`), all of:
  - SeasonState "Open";
  - TutorialStep ≥ 6 and `PumpkinsSold` ≥ `Season.IntroMinPumpkinsSold` (2);
  - PatchIndex > 0 and PrizeTendDays 0;
  - no moment or panel open, and idle `Season.IntroIdleSeconds` (3).
- **What:**
  - Within 40 studs of your ArrivalPoint, the host uses the existing greet beat (`FairLife.greetAt(Gate.HostMark, "HostSeasonIntro")`).
  - The goal chip's Prize goal appears (100%, so it takes the chip at once). Its trail is drawn by itself once per session, to `Workspace.Map.FestivalField.PrizeBeds.Bed<PatchIndex>.TendAnchor`.
- **A returning player** gets it at join, after the welcome back and the gift.
- **On the opening transition** (the clock crosses `openAt`), present players hear `HostSeasonOpen` at the stage, and the field's gate swaps to open (server).

### A2. Planting and tending (`Client.Season` presents; SeasonService decides)

| Moment | Trigger | What the player gets | Sound | Motion / FX |
|---|---|---|---|---|
| Plant (the first tend) | Ui_Notify `PrizeTended` with a = 1, d = 1 | The Prize Pumpkin pops up at 3.5 studs in your bed. `MomentGui.PrizeBanner`: "Your Prize Pumpkin!" / "Tend it once a day · Grand Weigh-Off Sat 28 Nov" (local date), 3 s. The bed sign takes your name. | Plant, then Ripe | pop; DirtPuff |
| Day's first tend | `PrizeTended` d = 1, a > 1 | "+{lbs} lbs" floats from the giant; the giant re-scales; banner "Day {n} · {lbs} lbs" for 2 s | Water, then GrowStep (full volume) | pop; WaterSplash + TendBurst |
| Extra tend | `PrizeTended` d = 2..4 | Float "+{lbs} lbs"; the bubble shows "{d} of 4 today" | Water | WaterSplash |
| Medal reached | The total crosses a `PrizeMedals` row | Banner "{medal} medal reached!" with the medal portrait; the bed sign shows the medal | Record + Claps | Confetti (≤ 40) |
| Next tend | always | Before ready, TendButton reads "Tended today" with "Next tend in {time}" (hours and minutes, never seconds) | — | — |

Server rules (SeasonService, B3):
- **Day's first tend:** +`DayGain(k)` = TendBaseLbs + TendStepLbs × (k − 1), where k counts tend-days including this one.
- **Extra tends:** at most `Season.TendsPerDay` (4) tends per UTC day, each `Season.ExtraTendGapSeconds` (10,800) after the previous one, each +floor(DayGain(k) × `ExtraTendShare` (0.25)).
- **Missed days:** each UTC day with no tend adds `NeglectLbsPerDay` (50), applied lazily. It never shrinks.
- **Purchases:** none apply. No pass, Instant Grow or boost reaches the Prize Pumpkin.

| Tend-days | 1 a day | 4 a day |
|---|---|---|
| Bronze 2,500 lbs | day 9 | day 6 |
| Silver 7,500 | day 20 | day 14 |
| Gold 15,000 | day 31 | day 22 |
| Champion 30,000 | not reachable | day 33 |
| Season maximum (37 tend-days) | 20,720 | 36,260 |

Size: D = clamp(0.6 × cbrt(lbs), 3, 20) studs. That gives 3.5 at planting, 8.1 at Bronze, 14.8 at Gold and 19.9 at the maximum. It keeps growing visibly for the dedicated.

### A3. Fair evenings (`Client.FairEvents`)

| Evening | Look favoured (share × `FairEvents[].shareMultiplier`, 3) | Sky (client-local only) | Host line at the stage |
|---|---|---|---|
| Golden Hour | Golden | EventGrade tint #ffd27a at 0.18; gold motes near the camera (≤ 3/s) | HostGoldenHour |
| First Frost | Frosted | tint #bfe6f5 at 0.15; FrostFlecks near the camera (≤ 3/s) | HostFirstFrost |
| Harvest Moon | Moonlit | tint #c9b6f2 at 0.15; `Assets.Ui.MoonBillboard` (80-stud image) low in the east, behind the windmill in the weigh-in shot (S4) | HostHarvestMoon |
| Lantern Night (Halloween only) | Jack-o'-Lantern | tint #ffb347 at 0.2; the 18 lantern PointLights at ×`Season.LanternNightBrightness` (1.4) through FairLife | HostLanternNight |

- **The event chip** (`HudGui.EventChip`):
  - icon, name and "{time} left"; in the last `Season.EventPreviewSeconds` (120) before an evening, "{event} in {time}";
  - shown from `PumpkinsSold` ≥ 1;
  - steps aside in full moments and hides while the satchel shows Treats;
  - tap opens the satchel on Season, at the evenings list.
- **Odds.** The overall look chance (age-based, 30% maximum) is unchanged. Only which look comes up shifts, honestly described as "More Moonlit pumpkins".
- **Analytics.** A harvest during an evening logs `FairEventWeigh`.

### A4. The weekly race (StandingsService, `Client.SeasonPage`, the field's boards)

- **What counts.** A committed harvest of this week's race crop (week 5: any crop with `season = "fall2026"`), weighed inside the week, whose `instantGrows` is 0 (proposal default, `Standings.RaceAllowsInstantGrow` false). It is recorded if it beats the player's best this week.
- **Where you see it:**
  - the `WeekRaceBoard` in the field (top 5);
  - the Season tab (top 10, "Your best: {lbs} lbs · #{rank}" or "Not in the top 10 yet");
  - "Race ends Fri 4:00 PM" in local time.
- **Opening build:** no prize, so no promise. Build 2 adds weekly champions (top 3) to the Hall of Fame with a keepsake medal and a title, read back from the persisted weekly stores, so weeks 1-3 count.

### A5. Halloween week

- **The field.** `FestivalField.Halloween`: jack-o'-lantern piles with friendly Neon faces, a lantern garland on the arch, orange and purple pennants along the path.
- **Costumes (S2).** NPC costume hats and a costumed scarecrow, swapped one-for-one so the Hub stays at 199.
- **Lantern Nights** every other hour.
- **Lantern faces (S1).**
  - While the window is open, the bubble at your planted bed shows "Lantern face" and opens `SeasonGui.FacePicker` (six faces).
  - The server swaps your Prize's Face for that design in Neon #ffd35c.
  - At Lantern Night the field is a row of glowing lantern-faced giants (the ad creative).
  - Faces park when Halloween ends; the choice stays saved for next year.
  - Fallback if S1 is cut: every planted Prize shows the plain Jack-o'-Lantern face during the window (server, no UI).
- **The Jack-o'-Lantern look** ends Mon 2 Nov 00:00 UTC, so Saturday's Halloween night in the Americas keeps it. The Index column then reads "Next year".

### A6. The Grand Weigh-Off (finale)

- **Opening build.** At `finaleAt`, tends close. For each player present, and for everyone else at their next join, one PlayerData.update records the result (idempotent):
  - `season.finaleLbs` and `season.finaleAt`;
  - a keepsake (`fall2026_<medal>`, or `fall2026_entry` below Bronze);
  - coins = lbs × `PrizeCoinsPerLb` (1).

  Then the `SeasonResult` notify, shown on the existing `MomentGui.NoticeCard` with the medal portrait. The bed sign reads "Final weight: {lbs} lbs".
- **Build 2.** At 18:00 the stage holds the ceremony:
  - present players' Prize Pumpkins fly from the field to the scale, lightest first (a show copy capped at 12 studs for the display);
  - the host names the server's top three;
  - the global finale top 10 is snapshotted once into the Hall of Fame, shown permanently on the field's board and in the Season tab.

### A7. Feedback for every new action

| Action | Sound | Motion | Number | VFX |
|---|---|---|---|---|
| Plant the Prize | Plant, Ripe | pop | Prize lbs | DirtPuff |
| Tend / extra tend | Water + GrowStep / Water | pop | "+N lbs", day count | WaterSplash, TendBurst |
| Medal | Record + Claps | settle | medal | Confetti |
| Evening starts / ends | the event's soundKey (Sparkle, Frost, Moon or Jack takes) | chip pop / leave | countdown | sky tint and FX |
| Race standing changes | — | pop on the Season tab row | rank | — |
| Pick a lantern face | UiTap, then Jack | pop | — | JackGlow on the giant |
| Result card | Prize, Coins | settle | coins to the purse | — |

## Clarity fixes

**Needed now, because the season leans on them:**
1. **The round marker gets words and a countdown (MUST).**
   - `HudGui.RoundMarker.Caption` shows for everyone whenever the marker shows:
     - "Weigh-off in {m:ss}" (CaptionKind "Countdown"), counted from `ContestEndsAt` against server time;
     - "Weigh-off soon!" at the call (existing);
     - "Weigh-off now!" during the ceremony (CaptionKind "Now").
   - Newcomer captions (Next, Place, Entered) still replace it for 4 s, then the countdown returns. It is honest: it names the next weigh-off, which really happens at zero.
2. **Fall varieties stay visible in the stall (MUST).** The stall lists a fall variety only while it is on sale, sorted first with a "New this week" badge and "Until {date}". The fourth-card cut under the top bar can then never hide it.
3. **Nothing season-related sits beside a Robux price (MUST).** The event chip and the countdown captions hide while the satchel shows Treats.
4. **The ripe call-back (S3).** The season sends players away from their patch. When you are more than `Season.RipeCallBeyondStuds` (40) from your ArrivalPoint and an own pumpkin turns ripe, `Assets.Ui.RipeBeacon` (a non-interactive BillboardGui) floats above it until you return or weigh it.

**Can wait for a HUD drop:**
- ribbons against rosettes (#41);
- "you placed 3rd" on the card (#43);
- the bubble over the weight and RIPE tags (#18);
- the first weigh-off card over the plot (#36);
- the top bar over world signs, and the stall panel under it;
- the ribbon bar's flag;
- "sold or entered" after a weigh-in;
- the weigh-off's +10 away from the stage;
- the gift panel opening itself;
- small plaque and podium text (#44, #48).

## Service Architecture

47 scripts, up from 41: Script 1, LocalScript 1, ModuleScript 45.

```
ServerScriptService
  Main (Script)                                        MODIFIED (remotes, order, Runtime.Prize, DevHooks Season/Standings)
  Services (Folder)
    PlayerSchema                                       MODIFIED (v3)
    PlayerData                                         MODIFIED (field lists only)
    GardenService                                      MODIFIED (look multiplier, plantable forever, race record)
    ShopService                                        MODIFIED (sale windows, RareRestock skips always-stocked)
    Analytics                                          MODIFIED (7 custom names)
    SeasonService                                      NEW
    StandingsService                                   NEW
    StageService, ContestService, MonetizationService, RateLimiter, ShopSecrets   UNCHANGED
ReplicatedStorage
  Shared: Config.Balance MODIFIED, Config.Content MODIFIED, Config.Portraits MODIFIED (Game Master),
          Config.Products UNCHANGED; SeasonCalendar NEW (pure); DayMath, PumpkinLook, RibbonLadder, ContestRound UNCHANGED
  Remotes: the 8 RemoteEvents + Season_Tend + Season_Face (S1) = 10
  Assets: Ui (+MoonBillboard, RipeBeacon), Fx (+TendBurst)
ServerStorage: Templates (+LanternFaces.Face_<id> x6, S1), SeasonParked (Folder, SeasonService), Drop4Stage (build only)
StarterGui: HudGui (+EventChip), ActionGui, MomentGui (+PrizeBanner), SatchelGui (+SeasonTab, SeasonPage),
            StallGui (+NewBadge, UntilLabel), SeasonGui NEW (FacePicker, S1)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)                             MODIFIED
  Client: Season, FairEvents, SeasonPage               NEW
          ClientState, Hud, GoalPicker, ActionBubble, Stall, Satchel, FairLife, Notify, PatchView (S3)   MODIFIED
          everything else                              UNCHANGED
Workspace: Map (+FestivalField opened), Runtime (+Prize), ClientFx
```

Require graph (no cycle):
- SeasonCalendar requires Balance, Content and DayMath.
- StandingsService requires Balance, Content and SeasonCalendar.
- SeasonService requires PlayerData, Analytics, RateLimiter, SeasonCalendar and StandingsService.
- GardenService and ShopService require SeasonService.
- SeasonService requires no GardenService, ShopService or ContestService. It reads PatchIndex and the Patch models' OwnerUserId attributes.

### Scripts Detail

**SeasonCalendar (ModuleScript, pure) — ReplicatedStorage.Shared.SeasonCalendar**
- Purpose: all season maths, shared by server and client. Every function takes `t`; it reads no clock and touches no Instance.
- Key functions:
  - `seasonAt(t) -> (row?, state)`, with state "Before", "Open", "Closed" or "";
  - `weekOf(row, t)`, 1..5 or 0;
  - `raceCropAt(row, t)`, a crop id, "*fall" or nil;
  - `fairEvent(row, t) -> (eventIndex, endsAt)` and `nextFairEvent(row, t) -> (eventIndex, startsAt)`;
  - `lookMultiplier(row, mutationId, t)`;
  - `isReleased(crop, t)`, which is availableFrom only;
  - `isOnSale(crop, t)`, the `sales` windows or else v1's availableFrom/Until;
  - `saleEndsAt(crop, t)`;
  - `dressingOn(row, windowId, t)`;
  - `dayGain(k)`;
  - `prizeDiameter(lbs)` and `medalFor(lbs)`;
  - `raceValue(lbs, tie)` and `decodeRace(value)`.
- Depends on: Balance, Content, DayMath.

**SeasonService (ModuleScript) — ServerScriptService.Services.SeasonService**
- Purpose: the season clock and its attributes, the Prize Pumpkin, the tend and face handlers, the finale record, the season rollover and the dressing swaps.
- Key functions:
  - `init()`: checkConfig; dev clock (Studio); resolve beds by tag `PrizeBed` (missing beds are skipped quietly); bind remotes; Heartbeat accumulator (`Season.CheckSeconds`); the dressing pass every `Season.DressingCheckSeconds`.
  - `now()`: os.time() plus the Studio offset (0 live).
  - `lookMultiplier(mutationId)`, `isReleased(crop)`, `isOnSaleAt(crop, t)`.
  - `onHarvest(player, crop, lbs, instantGrows, weighedAt)`, which forwards race-eligible harvests to StandingsService.
  - `onJoin(player)`: rollover, the finale record, neglect accrual, spawn, publish, the standings mirror.
  - `clear(player)`.
  - `dev(op, a)`: State, Clock, Roll, Finale (Studio only).
- Depends on: PlayerData, Analytics, RateLimiter, SeasonCalendar, StandingsService, Balance, Content.
- Interacts with: Main (init, join, clear, DevHooks), GardenService and ShopService (calls into it).
- Expected about 650 lines.

**StandingsService (ModuleScript) — ServerScriptService.Services.StandingsService**
- Purpose: the global Prize race and weekly race. OrderedDataStores, top-10 reads, display names, the two field boards and the ReplicatedStorage standings attributes.
- Key functions:
  - `init()`: stores resolved lazily inside pcall, PlayerData's Studio modes (`_Studio_<tag>` or memory);
  - `recordPrize(player, lbs, tie)`;
  - `recordRace(player, week, lbs, tie)`;
  - `refresh()` every `Standings.RefreshSeconds`;
  - `rankOf(userId)`;
  - `dev("State")`.
- Each write: `pcall(store.UpdateAsync, store, key, transform)` keeping the maximum, inside the retry helper, in `task.spawn` (never yields a handler); at most one per player per `Standings.WriteMinGapSeconds` per store.
- Names: `UserService:GetUserInfosByUserIdsAsync` (batched, cached `Standings.NameCacheSeconds`), DisplayName only.
- Depends on: Balance, Content, SeasonCalendar. Requires no service; no remote handler. Expected about 350 lines.

**Client.Season (ModuleScript)**
- Purpose: everything about the player's own bed and Prize:
  - binding by PatchIndex and the PrizeBed tag; only the own TendPrompt enabled;
  - the bubble focus provider for ActionBubble (mode "Prize");
  - `tend()`, which fires the literal `Remotes.Season_Tend:FireServer()`;
  - `openFaces()` and the face picker, which fires `Remotes.Season_Face:FireServer(faceIndex)` (S1);
  - the PrizeTended and SeasonResult presenters (PrizeBanner, floats, FX, sounds, medal crossings);
  - the A1 intro;
  - the notification opt-in prompt after the first tend (S5: `ExperienceNotificationService:CanPromptOptInAsync()` in pcall, then `PromptOptIn()`, once a session, never required).
- Depends on: ClientState, SeasonCalendar, FairLife, Trail, Fx, Sfx, Hud, Portraits. Expected about 550 lines.

**Client.FairEvents (ModuleScript)**
- Purpose: the event chip, the client-local EventGrade ColorCorrection and sky FX on Workspace.Terrain attachments (no parts), the host line at the start, the Lantern Night light boost (`FairLife.lanternBoost`), and the hooks.
- Depends on: ClientState, SeasonCalendar, FairLife, Fx, Sfx. Expected about 350 lines.

**Client.SeasonPage (ModuleScript)**
- Purpose: renders the satchel's Season tab (UI Brief) from the season and standings attributes, with local dates via `DateTime:FormatLocalTime` and the player's locale.
- Depends on: ClientState, SeasonCalendar, Portraits. Expected about 350 lines.

## Data Flow

Every handler keeps v1's order: RateLimiter, types, range, PatchIndex > 0, canWrite, state, reach, one update, publish. Handlers fail silently.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Season_Tend | RemoteEvent | C→S | none (intent: tend my Prize Pumpkin) | `RateLimiter.allow(player, "Season_Tend")` (1 s); PatchIndex > 0; `PlayerData.canWrite`; state Open (`openAt` ≤ now < `finaleAt`); the bed of this PatchIndex resolved; reach ≤ `Season.ReachStuds` (16) from `Bed<k>.TendAnchor`; then in one update: rollover, neglect accrual; today > lastTendDay (first tend of the day) or (tendsToday < TendsPerDay and now − lastTendAt ≥ ExtraTendGapSeconds) | lbs grows (A2); Prize model spawned or re-scaled; bed sign; `PrizeTended(a, b, c, d)` to the tender; standings mirror; analytics `PrizePlanted`, `PrizeTended`, `PrizeMedal` |
| Season_Face (S1) | RemoteEvent | C→S | faceIndex: whole number | RateLimiter (1 s); `typeof` number, finite, whole; 1..#Content.LanternFaces; PatchIndex > 0; canWrite; dressing "halloween" on; season.startDay > 0; reach to own TendAnchor; one update (`season.face`) | Face swapped on the Prize model during Halloween; `PrizeFace`; analytics `LanternFace` |
| Garden_Plant | RemoteEvent | C→S | slotIndex 1..5, seedIndex 1..#Crops (now 11) | v1 order; crop **released** (`SeasonService.isReleased`, availableFrom only: buglist #1); slot empty; seed held; reach | Held fall seeds plant after their sale week |
| Garden_Harvest | RemoteEvent | C→S | slotIndex 1..5 | unchanged | The look pick multiplies each share by `SeasonService.lookMultiplier(id)`. After the update commits: `SeasonService.onHarvest(...)` (race), analytics `FairEventWeigh` during an evening. Contest entry unchanged. |
| Shop_BuySeed | RemoteEvent | C→S | stockIndex 1..#Crops | unchanged; listing comes from `stockFor`, which now uses `SeasonService.isOnSaleAt(crop, windowStart)` | A fall variety is listed only in its sale windows |
| Garden_Water, Garden_Boost, Shop_BuySlot, Gift_Claim | RemoteEvent | C→S | unchanged | unchanged | unchanged |
| Ui_Notify | RemoteEvent | S→C | (index, a?, b?, c?, d?, displayName?) | client: index in range (1..30), numbers finite, a string only on Shout* | Rows 29-30 added (below) |

**Ui_Notify rows appended** (text "", numbers only, shipped rows never reordered):

| # | id | Layout | Sent |
|---|---|---|---|
| 29 | PrizeTended | a = tend-days, b = lbs added, c = total lbs, d = tends today (1-4) | to the tender after the update commits |
| 30 | SeasonResult | a = medal (0 = entry, 1-4), b = final lbs, c = coins | at the finale, or the first join after it, once per season |

**Server → client pushes (attributes, one writer each, written on change):**
- **ReplicatedStorage (SeasonService):**
  - SeasonId, SeasonState, SeasonOpenAt, SeasonFinaleAt, SeasonEndsAt, SeasonWeek;
  - FairEvent (index, 0 = none), FairEventEndsAt, FairEventNext, FairEventNextAt;
  - Dressing ("halloween" or "");
  - SeasonClockOffset (Studio only, absent live).
- **ReplicatedStorage (StandingsService):** PrizeRace<i>UserId/Lbs/Name and WeekRace<i>UserId/Lbs/Name (i = 1..10), WeekRaceCrop (crop index, 0 = any fall), StandingsAt.
- **Player (SeasonService):** PrizeLbs, PrizeTendDays, PrizeTendsToday, PrizeNextTendAt, PrizeReady, PrizeMedal, PrizeFace, PrizeResultLbs, PrizeResultMedal.
- **Player (StandingsService):** WeekBestLbs, PrizeRank, WeekRank (0 = not in the top 10).
- **Bed model:** OwnerUserId (SeasonService); BedIndex (world-builder).
- **Prize model** (`Workspace.Runtime.Prize.Prize_<UserId>`): OwnerUserId, BedIndex, Lbs, Medal, Face.

**Client test hooks** (local, never read by gameplay):
- `HudGui.EventChip` (EventKind, LeftSeconds);
- `HudGui.RoundMarker.Caption` CaptionKind (+ "Countdown", "Now");
- `ActionGui.Bubble` Mode (+ "Prize");
- `MomentGui.PrizeBanner` BannerKind ("Planted", "Tend", "Medal", "");
- `SatchelGui.Satchel` OpenTab (+ "Season");
- `Workspace.ClientFx` SkyKind.

## Config (Balance)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Season_Tend / Season_Face | number | 1 / 1 | RateLimiter | one press a second |
| Mutation.FestivalEndsAt | number | 1793577600 (was 1793491200) | GardenService, Satchel | Mon 2 Nov 00:00 UTC keeps Halloween night in the Americas |
| Season.TendBaseLbs / TendStepLbs | number | 200 / 20 | SeasonCalendar | 200 at planting, +20 each tend-day; 920 on day 37 |
| Season.TendsPerDay / ExtraTendGapSeconds / ExtraTendShare | number | 4 / 10800 / 0.25 | SeasonService, SeasonCalendar | up to 1.75× a day for 2-4 sessions; Gold in 22 days at 4 a day |
| Season.NeglectLbsPerDay | number | 50 | SeasonService | a missed day still grows it a little; never shrinks |
| Season.ReachStuds | number | 16 | SeasonService | Garden.ReachStuds' rule at the bed |
| Season.PrizeMinDiameterStuds / PrizeMaxDiameterStuds / PrizeStudsPerCbrtLb | number | 3 / 20 / 0.6 | SeasonCalendar | 3.5 at planting, 20 near 36,000 lbs; fits a 24-stud bed |
| Season.PrizeCoinsPerLb | number | 1 | SeasonService | "a prize pays its weight", like ribbons |
| Season.CheckSeconds / DressingCheckSeconds | number | 1 / 10 | SeasonService | clock and dressing passes |
| Season.IntroMinPumpkinsSold / IntroIdleSeconds | number | 2 / 3 | Client.Season, GoalPicker | the first two weigh-ins stay Drop 3's |
| Season.EventPreviewSeconds / EventChipMinPumpkinsSold | number | 120 / 1 | Client.FairEvents | a 2-minute heads-up; a clean first minute |
| Season.LanternNightBrightness | number | 1.4 | FairLife | warm, not dark |
| Season.RipeCallBeyondStuds | number | 40 | PatchView (S3) | the ripe beacon away from the patch |
| Season.TieBreakScale | number | 1000 | SeasonCalendar | race value = lbs × 1000 + tie (0-999) |
| Standings.RefreshSeconds / Size / BoardRows | number | 300 / 10 / 5 | StandingsService, SeasonPage | budget-safe reads; top 10 in the tab, 5 on world boards |
| Standings.WriteMinGapSeconds / NameCacheSeconds | number | 30 / 3600 | StandingsService | OrderedDataStore budget |
| Standings.RaceAllowsInstantGrow | boolean | false | SeasonService | proposal: boosted pumpkins stay out of the race |
| Standings.PrizeStorePrefix / RaceStorePrefix | string | "GiantPumpkinPrize_" / "GiantPumpkinRace_" | StandingsService | + season key (+ "_w<k>"); never renamed after launch |

**Content: rows, not systems** (append only):
- **`Crop` type** gains optional `season: string?` and `sales: { { from: number, until: number } }?`.
- **`Crops` 8-11:**
  - porcelain "Porcelain Doll": rarity 2, 500 coins, K 38, v 12, palette #e8a3b4 / #d48b9e, shopSeed 811, moon false;
  - blackfutsu "Black Futsu": rarity 2, 1,500, K 50, v 15, palette #4b4b46 / #3a3a36, shopSeed 821, moon true;
  - fairytale "Fairytale": rarity 3, 2,500, K 52, v 20, palette #b9773c / #a1652d, shopSeed 831, moon false;
  - kabocha "Kabocha": rarity 3, 4,000, K 58, v 22, palette #3f7a3a / #326a2e, shopSeed 841, moon true.
  - Each row: family "pumpkin", modelKey "Pumpkin", always true, stockMin 2, stockMax 3, shopChance 1, availableFrom = its first window start, availableUntil 0, season "fall2026", sales = {its week, the encore 1795190400-1795888800}.
  - Why these numbers: each is a sidegrade below Jarrahdale's tier (K·v 456 / 750 / 1,040 / 1,276), so every weekly race is open to a newcomer within an hour. Row rewards run 2,500 to 20,000.
- **`Seasons` (new):** one row:
  - id 1, key "fall2026", displayName "Prize Pumpkin Season";
  - openAt 1792771200, finaleAt 1795888800, endsAt 1795996800, weekSeconds 604800;
  - prizePalette { body "#f5a43a", ribs "#e08b25" };
  - raceCrops { "porcelain", "blackfutsu", "fairytale", "kabocha", "*fall" };
  - evenings { offsetSeconds 450, lengthSeconds 1200, everySeconds 3600, rotation { "goldenhour", "firstfrost", "harvestmoon" }, windows { { from 1792972800, until 1793577600, rotation { "lanternnight", "goldenhour", "lanternnight", "firstfrost", "lanternnight", "harvestmoon" } } } };
  - dressing { halloween = { from 1792972800, until 1793577600 } }.
- **`FairEvents` (new, order = index):** goldenhour, firstfrost, harvestmoon and lanternnight (A3). Each row: { id, displayName, lookId, shareMultiplier 3, portrait "Event_<Name>", tintHex, tintStrength, soundKey, lineKey }.
- **`PrizeMedals` (new, tiers 1-4):**
  - bronze 2500 #c8873a "Medal_Bronze";
  - silver 7500 #c9d1d9 "Medal_Silver";
  - gold 15000 #f2c230 "Medal_Gold";
  - champion 30000 #b23a48 "Medal_Champion".
  - Plus `PrizeMedalEntry` "Medal_Entry".
- **`LanternFaces` (new):** smile, wink, stars, kitty, wow, sleepy. Each: { id, portrait "Face_<id>", templateName "Face_<id>" }.
- **`Messages`:** + 29 PrizeTended "", 30 SeasonResult "" (30 rows).
- **`Text`:**
  - FieldTitle "Prize Pumpkin Field";
  - PrizeBedOwner "%s's Prize Pumpkin", PrizeBedFree "Prize bed", PrizeBedPlant "Plant it here", PrizeBedDays "Tended %s days", PrizeBedFinal "Final weight: %s lbs";
  - PrizeRaceTitle "Top Prize Pumpkins", WeekRaceTitle "This week's heaviest %s", WeekRaceAny "This week's heaviest fall pumpkin";
  - RaceEmpty "Your pumpkin could be here".
  - Board rows reuse BoardRow.
- **`Lines`:**
  - HostSeasonOpen "The Prize Pumpkin Field is open! Grow one for the Grand Weigh-Off.";
  - HostSeasonIntro "It's Prize Pumpkin season! Plant a free one at the Prize Pumpkin Field." (decision 27);
  - HostGoldenHour "Golden Hour! More Golden pumpkins for a while.";
  - HostFirstFrost "First Frost! More Frosted pumpkins for a while.";
  - HostHarvestMoon "The Harvest Moon is up! More Moonlit pumpkins for a while.";
  - HostLanternNight "Lantern Night! More Jack-o'-Lanterns for a while.";
  - KeeperNewVariety "New this week: {crop}!".
- **`Copy`** (keys; the designer may change words, never keys):
  - Goals: GoalPrizePlant "Plant your free Prize Pumpkin" (decision 27), GoalPrizeTend "Tend your Prize Pumpkin", DonePrizePlant "Prize Pumpkin planted!", DonePrizeTend "+{lbs} lbs for your Prize Pumpkin!", GoalBackPrize "Your Prize Pumpkin grows again tomorrow".
  - Bubble: ButtonPrizePlant "Plant", ButtonTend "Tend", ButtonTended "Tended today", TendNext "Next tend in {time}", TendCount "{n} of 4 today", ButtonFace "Lantern face", FaceTitle "Pick a lantern face".
  - Banner: PrizeBannerPlanted "Your Prize Pumpkin!", PrizeBannerPlantedDetail "Tend it once a day · Grand Weigh-Off {date}", PrizeBannerTend "Day {n} · {lbs} lbs", PrizeBannerMedal "{medal} medal reached!".
  - Countdowns and evenings: MarkerCountdown "Weigh-off in {time}", MarkerNow "Weigh-off now!", EventLeft "{event} · {time} left", EventSoon "{event} in {time}", EventLook "More {look} pumpkins".
  - Stall: StallNew "New this week", StallUntil "Until {date}".
  - Season tab:
    - TabSeason "Season", SeasonTitle "Prize Pumpkin Season", SeasonFinale "Grand Weigh-Off · {date}", SeasonDaysLeft "{n} days to go", SeasonClosed "The Grand Weigh-Off is done";
    - PrizeWeight "{lbs} lbs", PrizeDays "Tended {n} days", PrizeReady "Ready to tend", PrizeShowMe "Show me", PrizeNone "Plant it free at the Prize Pumpkin Field" (decision 27), PrizeWaiting "It waits for you when a patch is free";
    - MedalNext "{medal} at {lbs} lbs";
    - WeekThis "This week", WeekNext "{crop} · {date}", WeekEncore "Every fall variety is back";
    - RaceEnds "Race ends {date}", RaceYou "Your best: {lbs} lbs · #{n}", RaceOut "Not in the top 10 yet", PrizeRaceYou "You: {lbs} lbs · #{n}";
    - EveningsTitle "Fair evenings".
  - Result: ResultDetail "{lbs} lbs · {medal} medal · +{coins} coins", ResultEntry "{lbs} lbs · thanks for growing · +{coins} coins".
- **`Attributes`:** the names in Data Flow, plus hooks EventKind, LeftSeconds, BannerKind, SkyKind, ShowWhen, ParkedFrom, BedIndex.
- **`Tags`:** + PrizeBed.
- **Glyphs:** Emoji 12 or older only.

**Portraits** (Game Master renders and uploads; non-zero ids, PreloadAsync Success):
- Crops porcelain, blackfutsu, fairytale and kabocha × {plain, frosted, golden, moonlit, jack} (20);
- Items: Prize, Medal_Bronze, Medal_Silver, Medal_Gold, Medal_Champion, Medal_Entry, Event_GoldenHour, Event_FirstFrost, Event_HarvestMoon, Event_LanternNight, Face_<id> ×6, Moon (17).

Medals are round discs with a pumpkin stamp, so they never read as ribbons or rosettes.

## Player Data

Store: `GiantPumpkinPlayer_v1` (unchanged name). Schema **v3, additive**.

```lua
local SCHEMA_VERSION = 3
export type Season = {
	id: number,          -- the Content.Seasons id this block holds; 0 = none yet
	startDay: number,    -- UTC day of the planting (the first tend); 0 = not planted
	lbs: number,         -- the Prize Pumpkin's weight, whole lbs
	accruedDay: number,  -- the last UTC day whose growth (a tend or the missed-day share) is counted
	tendDays: number,    -- days with at least one tend
	lastTendDay: number, -- UTC day of the last tend; 0 = never
	tendsToday: number,  -- tends on lastTendDay (1..Season.TendsPerDay)
	lastTendAt: number,  -- os.time() of the last tend
	face: number,        -- Content.LanternFaces index; 0 = none
	finaleAt: number,    -- the season row's finaleAt once its result is recorded; 0 = not yet
	finaleLbs: number,   -- the weight recorded at that finale
}
-- Profile gains: season: Season, keepsakes: { [string]: boolean } (set, kept across seasons), title: string ("" = none; build 2)
-- DEFAULTS gains: season = all zeros, keepsakes = {}, title = ""
MIGRATIONS[2] = function(old: any): any -- v2 -> v3: adds season, keepsakes and title; changes nothing else
	if type(old.season) ~= "table" then old.season = { id = 0, startDay = 0, lbs = 0, accruedDay = 0, tendDays = 0,
		lastTendDay = 0, tendsToday = 0, lastTendAt = 0, face = 0, finaleAt = 0, finaleLbs = 0 } end -- fresh, never DEFAULTS
	if type(old.keepsakes) ~= "table" then old.keepsakes = {} end
	if type(old.title) ~= "string" then old.title = "" end
	old.SCHEMA_VERSION = 3
	return old
end
-- MIGRATIONS[1] (v1 -> v2) unchanged.
```

**PlayerData changes** (the save path is otherwise untouched: load, locks, the migration loop, reconcile and `OUTCOME_NEWER` unchanged):
- `SET_FIELDS` + keepsakes;
- `SEED_NESTED_FIELDS` + "season";
- `SEED_TOP_FIELDS` + "title";
- mergeSeed merges keepsakes like rowsPaid;
- `devSession` shows the season block;
- the header's writers + SeasonService.

`reconcile` already treats `season` as a nested table of whole numbers.

**Every new field read and written:**

| Field | Written by | Read by |
|---|---|---|
| season.* | SeasonService (tend, face, rollover, accrual, finale) | SeasonService.publish; StandingsService mirror (through SeasonService) |
| keepsakes | SeasonService (finale); build 2: champion medals, collections | build 2: Ribbons tab and rail |
| title | build 2 (title picker) | build 2: OwnerSign sub-line |

**What an old save becomes.**
- A v2 profile loads on a v3 server, migrates once with every v2 field equal, and is written back as v3 with the session lock in the same UpdateAsync.
- A remaining v1 profile migrates 1 → 2 → 3 in one load.
- **Rollover:** when `season.id` is not 0 and differs from the current season, SeasonService first records an unrecorded finale of the old season (its row stays in Content), then resets the block. Keepsakes and title persist.

**What the live v258 build does with a v3 save.**
- v258's PlayerData sees SCHEMA_VERSION 3 > 2 and loads it as `OUTCOME_NEWER`. The player sees their patch, DataState is "Unsaved", the NotSaved notice shows, nothing saves, and developer-product receipts wait unprocessed (never lost, never doubled) until a v3 server serves them.
- Drop 2's D10 already proved this exact case on the same PlayerData and PlayerSchema code (unchanged in Drop 3); the drill re-runs it on v258 code before any edit.
- **Consequence:** after the Drop 4 release, restoring v258 or v173 is not an undo for anyone who played Drop 4. The undo is the Audience switch (Private) plus a roll-forward. Restart servers for updates right after Alt+P so no v258 server meets a v3 profile.

Unsure about the schema: **no.** It is one additive migration with the drills below and schema-guard S2/S3 (v2 → v3 with `MIGRATIONS[2]` passes `hasMigrationFrom(2)`).

**Drills** (Game Master, Studio play, `drills-d4.md`):
- **D12, the migration.**
  - *Before the scripter's first edit, on the v258 code:* capture a real v2 profile written by the v258 code path (DevDataMode "Store", DevStoreTag "d12"; plant, water, harvest and enter a weigh-off so every v2 field is non-default) as `drills/fixtures/d12-v2-profile.json`. Then Rejoin raw with SCHEMA_VERSION 3. Expect DataState "Unsaved", a NotSaved note, Session outcome "Newer", SaveNow refused, and PeekStore still at 3 (what v258 does).
  - *On the v3 build:* tag d12 loads and migrates. Expect every v2 field equal (settle fields aside), the season block zeros, keepsakes {}, title "", SCHEMA_VERSION 3, and SaveNow "saved". Session B loads with no migration.
  - The d10 v1 fixture migrates 1 → 3 in one load.
  - A raw SCHEMA_VERSION 4 profile loads read-only.
  - mirror-gate S2/S3 pass.
- **D13, Prize rules** (Memory; DevSeasonClock in week 1):
  - planting gives 200;
  - an extra tend at +2 h is refused, at +3 h gives +50, and a 5th that day is refused;
  - the next day gives +220;
  - a skipped day then a tend gives +50 + 240;
  - a tend after finaleAt is refused;
  - the finale record at join grants once (keepsake, coins = lbs, row 30), and a second join repeats nothing;
  - a seeded stale `season.id` rolls over after recording.
- **D14, fair evenings:**
  - ReplicatedStorage FairEvent attributes at chosen clocks in each window kind, including the Halloween rotation;
  - DevHooks `Season Roll 20000` during each evening: the favoured look's share equals the configured share ×3 within ±2 points, and outside evenings the base shares;
  - Lantern Night after 2 Nov is impossible by config (assert).
- **D15, sales and plantable forever:**
  - `ShopService.dev("Stock", w)` lists porcelain only in its week and the encore, and blackfutsu from 30 Oct;
  - a held Porcelain seed plants on 31 Oct;
  - unreleased crops are hidden in the Stall and the Index;
  - no RareRestock for always-stocked crops.
- **D16, standings** (Studio store `_Studio_d16`):
  - the Prize race value encodes and decodes, and ties go to the earlier planter;
  - a race weigh records the maximum, a lower one doesn't, an Instant-Grow-boosted one doesn't, and week 5 counts any fall variety;
  - boards refresh, names resolve, and a failed write retries without yielding a handler.
- **Re-run:** D1 (with season values), D4/D5 (receipts on v3 profiles), D7 (ribbons), D9 (signs), D11 (a contest round).

## Monetization (design only) and Policy

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| none new | — | ProcessReceipt, the ledger, pass effects and the 7 product and pass ids are unchanged | unchanged | none |

No product, pass or price is added or changed (Aiden 2026-10-14), so there is no pricing gate this drop.

**Genuine scarcity and honest timers:**

| Timed or scarce thing | Why it is genuine |
|---|---|
| A variety's sale week | Real server-time windows on its Crops row. The card says the real end in local time. It returns in the encore week (the Season tab says so). Held seeds never expire. |
| Fair evenings | A published schedule. The chip counts to the real end. The next one shows only in its last 2 minutes. Nothing is exclusive: every look can come at any time, and an evening only raises one look's share. |
| Daily and extra tends | Reset at 00:00 UTC (local time shown); extra tends after a real 3-hour gap. Missing one only slows growth; the Prize never dies. |
| The weekly race | Ends at the real week boundary (local time shown). The Prize race ends at the finale. |
| The Grand Weigh-Off | A fixed date in config. Results are recorded for everyone at their next visit, so nobody has to be online. |
| The Jack-o'-Lantern look | Ends Mon 2 Nov 00:00 UTC; the Index says "Next year". |
| The weigh-off countdown | Counts to the real round end and names the next weigh-off. |

- **Calls to action** stay neutral: "Ready to tend", "Show me", "Race ends Fri 4:00 PM". Never "hurry", "last chance" or "don't miss out". Nothing season-related shows beside a Robux price.
- **Notifications** (build 2): opted-in users 13+ only, one a day at most, never required, never time-pressured.
- **Nothing paid and nothing random sold for Robux:**
  - The Prize Pumpkin cannot be bought, sped up or boosted; SeasonService computes it only from tends and days.
  - Fall seeds cost coins.
  - Evenings are free and the same for all.
  - The weekly race counts weight as every weigh-off has since v1, so the 2× Growth and Brass Can passes help there. That is disclosed, and Instant Grow-boosted pumpkins are left out (proposal).
  - Looks are free random rewards of play: the policy needs no odds for them, and no purchase changes their odds or chance (verified: passes and Instant Grow change growth, never the real age the roll uses).
  - The standing question about looks on coin-bought seeds (coins can be bought with Robux; the research memo says to treat them as covered) is raised under WAITING ON AIDEN. Drop 4 does not widen it.

## World Layout

- **Ground and lighting.** Ground plane Y = 0 (Terrain LeafyGrass, mown, inside Festival Field). Walk surfaces are 1-stud parts with top y 1. StreamingEnabled stays off: 824 parts at most plus Terrain, far under the Drop 3 rule's 1,200.
- **Global lighting** is unchanged (ClockTime 16.5, Brightness 2.2, Drop 3 Atmosphere). Fair evenings tint only on clients. No new PointLight (18 stay); everything new glows by Neon.

### Prize Pumpkin Field  (Workspace.Map.FestivalField)

- **Position and size.** Centre of the built area (138, 0.5, −117); built area about 106 × 20 × 120 studs inside Bounds x 78..208, z −186..−58 (the existing Bounds part).
- **Folder attribute:** Status "Open" (was "Reserved").
- **Colours (voxel palette; SmoothPlastic; Neon only for lights):**
  - paths #c9a46a (the fair's sand);
  - bed soil #5b3a24 with a straw rim #d9b95f;
  - bed rails and arch #8a5a35 / #6e4527;
  - lanterns Neon #ffc46b;
  - Halloween accents #ef7d22 and #6b4c9a, faces Neon #ffd35c.
- **Lighting.** No light sources. Neon lanterns; Lantern Night is the client tint.
- **Part count.** Existing 10 (7 edge pieces, Bounds, Connection, CameraPoint) + 45 new = 55 (allowance 75; 20 spare).
- **Voxel assets:**
  - existing: FarmGate, CornRing ×4, HayBaleRound and PumpkinPile unions (reused);
  - to author: BedSoil 24 × 1 × 24 (1-stud grid), BedFence (1-stud grid, 1.5 tall, a 6-stud gap on the walk side), BedSign (0.5 grid, 6 × 3 × 0.4 on stakes), RaceBoard face and posts (1-stud grid, face 10 × 7 × 0.5 at y 3..10), FieldArch (1-stud grid, 12 wide × 13 tall), ArchSign (10 × 2.5 × 0.4), GateOpen (the existing leaf swung 90°), LanternString (0.5 grid), JackPile (0.5 grid, about 4 × 2.5 × 4), LanternFaces Face_<id> ×6 (0.5 grid, the Pumpkin template's Face size and pivot), costume hats ×6 and ScarecrowCostume (0.5 grid, each one union).
  - No mesh generation.
- **Connections.** The north walk's east end → `FairPaths.FestivalPath` (90, 0.5, −53) → the FarmGate opening at (90, 0, −58.5), 10 wide, centred → `FieldPath` (overlap with FestivalPath: z −61..−58, 3 studs).

**Key objects:**

| Name (under FestivalField) | Shape, size | Position | Notes |
|---|---|---|---|
| Entrance.FarmGate (Posts) | existing union | (90, 2.75, −58.5) | moved here from `Edge` |
| Entrance.Gate | existing closed leaf | (90, 2.25, −58.5) | ShowWhen "FieldNotOpen" |
| Entrance.GateOpen | union, 10 × 3.5 × 0.5 | along x 84.5, z −58.5..−68.5 | ShowWhen "FieldOpen"; the leaf standing open inside |
| Entrance.FieldArch | union, posts at x 85 and 95, crossbar y 11..12.5 | base (90, 0, −59.5) | doorway 9 wide, centred on the path; posts CanCollide, crossbar inert; outside the weigh-in cone (x ≤ 102) |
| Entrance.ArchSign | Part 10 × 2.5 × 0.4, `SignGui.TitleLabel` | (90, 13.5, −59.2), face toward +Z (the north walk) | SeasonService writes Text.FieldTitle |
| Border.CornRing_North/South/East/West, Bales | existing | unchanged | the old `Edge` pieces kept as the field's border |
| FieldPath | Part 8 × 1 × 93 | centre (90, 0.5, −104.5) (x 86..94, z −151..−58) | CanCollide, Anchored |
| BedWalk | Part 104 × 1 × 8 | centre (138, 0.5, −147) (x 86..190, z −151..−143) | overlaps FieldPath 8 studs |
| PrizeBeds.Bed1..Bed6 (Model, tag PrizeBed, BedIndex) | Soil 24 × 1 × 24 (top y 1) | Bed1 (116, −129), Bed2 (146, −129), Bed3 (176, −129) [south row, z −141..−117]; Bed4 (116, −165), Bed5 (146, −165), Bed6 (176, −165) [north row, z −177..−153] | Bed k belongs to the owner of Patch k (walks balanced: worst 19.4 s) |
| Bed<k>.TendAnchor | Part 2 × 2 × 1, Transparency 1, CanCollide false | south row (bx, 2.5, −142); north row (bx, 2.5, −152) | holds `TendPrompt` (ProximityPrompt, Style Custom, E, MaxActivationDistance 12, Enabled false; the client enables its own) |
| Bed<k>.BedSign | union 6 × 3 × 0.4 | (bx − 8, 2, −142) facing −Z; north row (bx − 8, 2, −152) facing +Z | `SignGui.{OwnerLabel, DaysLabel}`, server-written |
| Bed<k>.BedFence | union | around the soil, gap 6 wide centred on the walk side | CanCollide, CollisionFidelity Box |
| WeekRaceBoard (RaceFace + Posts) | face 10 × 7 × 0.5 at y 3..10 | base (99, 0, −96), face looking −X (toward the path) | `RaceFace.RaceGui.{Title, Sub, Row1..Row5}`. "BoardFace" is a reserved name, so never used. |
| PrizeRaceBoard (RaceFace + Posts) | same | base (99, 0, −116), face −X | `RaceFace.RaceGui.{Title, Row1..Row5}`; build 2 adds the Hall of Fame mode |
| Decor.LanternString_Path | union | along x 95.5, z −64..−140 | Neon lanterns |
| Decor.LanternGarland_Walk | union | over the BedWalk centre, posts at x 100, 131, 161, 190, garland at y 9 | walkers pass under it |
| Decor.HayBench_1..2, PumpkinPile_1..2 | unions ≤ 3 tall | (100, 0, −126), (100, 0, −134); (104, 0, −110), (188, 0, −139) | seating by the boards |
| Halloween.JackPile_1..4 | unions about 4 × 2.5 × 4 | (131, 0, −137), (161, 0, −137), (131, 0, −157), (161, 0, −157) | ShowWhen "Halloween"; in the gaps between beds, off the walk |
| Halloween.LanternGarland_Arch, Halloween.HalloweenPennants | unions | on the FieldArch; on LanternString_Path's posts | ShowWhen "Halloween"; the name must not start with "BuntingLine" (FairLife's prefix) |

- **Character.** The fair's show field: six named beds where every player's Prize Pumpkin grows in sight of the others, with the two race boards at the entrance.
- **Life.**
  - Ambient: lanterns glow; at Lantern Night the field's lantern-faced giants light up.
  - Reactive: a tend re-scales your giant with a splash and a float, and your name and day count change on the bed sign.
- **Keep-clear (Test 4).**
  - The weigh-in cone (|z| ≤ 0.7 × (x − 19) within 300 studs): every piece over 8 studs (arch, boards, giants up to 20 studs) stands outside it. The tightest is the Bed3 giant, nearest z −119 against the cone's 116.9 at x 186.
  - Beds hold a 20-stud giant with 2 studs to the soil edge.
  - Every walk is collidable-decor-safe (decision 11).
- **ShowWhen swaps** (SeasonService):
  - Every swapped top-level piece carries `ShowWhen` ("FieldOpen", "FieldNotOpen", "Halloween" or "NotHalloween") and no tag. Swapped pieces move between their home and `ServerStorage.SeasonParked` (attribute `ParkedFrom` = the home path).
  - The Hub costume swaps (S2), one-for-one: `Hub.People.<NPC>.<everyday hat>` "NotHalloween" ↔ `<NPC>.CostumeHat` "Halloween" (welded to the head; re-parented, never moved), and `Hub.Decor.Scarecrow` ↔ `Hub.Decor.ScarecrowCostume`.

### SpawnLocation

`Workspace.Map.Hub.SpawnLocation` at Vector3(0, 1.5, 0), unchanged (LookVector +X, the stage). Players are still placed at their patch's ArrivalPoint. The arrival frame is unchanged; the field is behind the north row and outside every arrival frame's 150 studs except as backdrop.

### Tags

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| PrizeBed | Model | FestivalField | 6 | BedIndex: number = 1..6; OwnerUserId: number = 0 (server) | SeasonService and Client.Season find beds | world-builder |
| Patch, PatchSlot, FreePatchDecor, FairNpc, GrowerPumpkin, SeasonalDecor, CameraPoint, CountryMover | as Drop 3 C2 | as Drop 3 | unchanged (SeasonalDecor: the builder reports the new number) | unchanged | unchanged | unchanged |

No tag on any `ShowWhen` piece, and no tag under ServerStorage, ever: GardenService asserts duplicate Patch tags and GetTagged sees ServerStorage.

## UI Brief

- **Global rules.** Scale sizing, targets of 44 px or more, text of 14 px or more at 844x390 and 667x375, no TextBox, no Offset on major elements.
- **Ownership.** The scripter wires the Names below. The ui-designer polishes after review, with no per-ScreenGui UIAnimations (ButtonFeel covers clones).

| Job | Stable Names | Notes |
|---|---|---|
| Event chip | `HudGui.EventChip` (ImageButton) .{Icon, NameLabel, TimeLabel, PopScale} | Below the top row on the left, clear of the chip, the marker caption and both touch zones. ActionBubble's HUD-row clamp includes it. Hides on Treats and in full moments. |
| Marker countdown | `HudGui.RoundMarker.Caption.Face.CaptionLabel` (corrected by decision 24; the Drop 2 layout keeps the label under Face) | Re-laid to hold "Weigh-off in 10:00" on one line at 14 px at both phone sizes |
| Prize bubble | `ActionGui.Bubble.Buttons.TendButton(.Portrait, .Glow, .StatusLabel, .KeyHint)`, `.FaceButton(.Portrait, .KeyHint)` | Mode "Prize". TendButton is dimmed with StatusLabel while not ready. |
| Prize banner | `MomentGui.PrizeBanner.{Portrait, TitleLabel, DetailLabel, PopScale}` | The CardBanner's style and slot; runs under the moment lock |
| Face picker (S1) | `SeasonGui.FacePicker.{Title, Faces.Face1..Face6 (ImageButtons ≥ 64 px), CloseButton}` | ScreenGui DisplayOrder 30, ResetOnSpawn false; counts as a panel |
| Season tab | `SatchelGui.Satchel.Tabs.SeasonTab(.Dot)`; `Pages.SeasonPage.{Header.{TitleLabel, FinaleLabel, DaysLeftLabel}, PrizeCard.{Portrait, WeightLabel, DaysLabel, StatusLabel, ShowMeButton}, Medals.{Bronze, Silver, Gold, Champion}.{Picture, LbsLabel, Check, NextOutline}, WeekCard.{Portrait, NameLabel, UntilLabel, NextLabel}, WeekRace.{Title, Row1..Row10.{RankLabel, NameLabel, LbsLabel}, YouLabel, EndsLabel}, PrizeRace.{Title, Row1..Row10.{…}, YouLabel}, Evenings.Evening1..3.{Icon, NameLabel, TimeLabel}, ResultCard.{Picture, ResultLabel}}` | A scrolling page; six tabs at 44 px or more at both phone sizes (icons only where labels don't fit), clear of the close button |
| Stall card | `Card_<cropId>.NewBadge.Label`, `Card_<cropId>.UntilLabel` | A fall card is visible only while on sale and sorted first |
| World GUIs | `FestivalField.Entrance.ArchSign.SignGui.TitleLabel`; `Bed<k>.BedSign.SignGui.{OwnerLabel, DaysLabel}`; `WeekRaceBoard/PrizeRaceBoard.RaceFace.RaceGui.{Title, Sub, Row1..Row5}` | Server-written; empty in Edit; names and lbs at 14 px from the FieldPath |
| Beacon (S3) and moon (S4) | `Assets.Ui.RipeBeacon`, `Assets.Ui.MoonBillboard` | BillboardGuis on attachments, no parts |

## Signature Moments

1. **Planting your Prize Pumpkin.**
   - Trigger: the first `Season_Tend`.
   - What happens: the sprout pops in your named bed among the others; the banner teaches the rule and the date.
   - Lasts 3 s; after it, the chip returns to your ribbons and "Next tend in 3 h".
   - Builders: world-builder (beds), experience-designer (banner, bubble), luau-scripter (SeasonService, Season).
2. **The daily tend.**
   - Trigger: the day's first tend.
   - What happens: the giant swells and "+N lbs" floats (more every day); a medal moment at thresholds.
   - Builders: the same.
3. **Lantern Night at the Prize Pumpkin Field (Halloween week; the ad creative).**
   - Trigger: a Lantern Night evening.
   - What happens: the field glows, lantern-faced giants stand in a row, and Jack-o'-Lanterns come out at the weigh-in.
   - Builders: world-builder (Halloween set, faces), luau-scripter (FairEvents, SeasonService faces), Game Master (captures).
4. **The Grand Weigh-Off (Sat 28 Nov 18:00 UTC).**
   - Opening build: medals and coins for every grower.
   - Build 2: the stage ceremony and the Hall of Fame.

## Connection Point

- **From:** the north walk's east end (FairPaths.NorthWalk ends at x 96, z −48..−35) through `FairPaths.FestivalPath` (90, 0.5, −53).
- **To:** the field's entrance, the FarmGate opening at (90, 0, −58.5) (10 wide), then `FieldPath` north from z −58 and the `BedWalk` east at z −147.
- **Mechanism:** walking.
- **Trigger:** SeasonService swaps `Entrance.Gate` for `Entrance.GateOpen` when the clock passes `openAt` (ShowWhen "FieldOpen"). Before that the gate stays closed, the beds are visible over it, and nothing is promised.
- **Walk times** from each gate front to its own TendAnchor at 16 studs/s (straight segments; Test 4 accepts up to 110%):

  | Patch | 1 | 2 | 3 | 4 | 5 | 6 |
  |---|---|---|---|---|---|---|
  | Seconds | 16.7 | 15.8 | 14.9 | 19.4 | 18.9 | 18.4 |

## Script Modifications

**PlayerSchema**
- CURRENTLY: v2, 142 lines, hash f8bac6048cbe344a.
- CHANGE: v3 as Player Data (type Season, Profile fields, DEFAULTS, `MIGRATIONS[2]`).
- READS: nothing.
- EDGE CASES: a stray non-table `season` or `keepsakes`, or a non-string `title`, is replaced; never aliases the frozen DEFAULTS.
- INTERACTION: the PlayerData acquire loop; schema-guard S2/S3.

**PlayerData**
- CHANGE: the field lists and dev paths only (Player Data).
- EDGE CASES: keepsakes merge like rowsPaid in Studio seeds.
- INTERACTION: SeasonService is a new writer through `update`.

**GardenService** (about 127 top-level locals; this adds 1)
- CURRENTLY: v258, 2,018 lines.
- CHANGE:
  1. `require(script.Parent.SeasonService)`.
  2. In rollMutation: `festival = SeasonService.now() < FestivalEndsAt`, and each share × `SeasonService.lookMultiplier(mutation.id)`. The guaranteed Golden comes first and is unchanged.
  3. In onPlant: `SeasonService.isReleased(crop)` replaces `isCropActive` (buglist #1: held seeds plant forever).
  4. After the harvest update commits and before the group: `SeasonService.onHarvest(player, crop, lbs, slot.instantGrows, now)`, plus `Analytics.custom(player, "FairEventWeigh", index)` when an evening is on.
- READS: SeasonService.
- EDGE CASES:
  - a crop with no `sales` behaves exactly as v258;
  - `isCropActive` stays exported (unused by the shop now);
  - Showcase never enters the race.
- INTERACTION: SeasonService never calls back into GardenService.

**ShopService**
- CHANGE:
  - `stockFor` uses `SeasonService.isOnSaleAt(crop, windowStart)` (pure live: offset 0);
  - `announceRestock` skips `always` crops, so an always-stocked fall variety never repeats RareRestock every 5 min;
  - checkConfig asserts every `sales` window lies on `Shop.WindowSeconds` boundaries.
- EDGE CASES: in Studio, a dev clock moves sales only, never `NextRestockAt`, so the cart keeps real time.

**Main**
- CHANGE:
  - REQUIRED_REMOTES + Season_Tend (+ Season_Face if S1);
  - RUNTIME_SUBFOLDERS + "Prize";
  - init PlayerData → StageService → StandingsService → SeasonService → GardenService → ShopService → MonetizationService → ContestService;
  - join: SeasonService.onJoin after ContestService.onJoin;
  - leave: RateLimiter → ContestService → SeasonService → ShopService → GardenService → MonetizationService → PlayerData.release;
  - DevHooks ops `Season` (State, Clock <unix>, Roll <n>, Finale) and `Standings` (State).

**Analytics**
- CHANGE: `Custom` + PrizePlanted, PrizeTended, PrizeMedal, SeasonResult, FairEventWeigh, WeekRaceEntered, LanternFace (10 of 100). Economy SKUs + `GrandWeighOff_<medal>` and 12 crop SKUs (61 of 100).

**ClientState**
- CHANGE:
  - a `Season` section for the attributes above;
  - `seasonNow()` = GetServerTimeNow() + SeasonClockOffset;
  - `isCropReleased` and `isCropOnSale` through SeasonCalendar; `seedKinds` and `canPlant` use released.
- EDGE CASES: a missing offset is 0.

**Hud**
- CHANGE:
  - the marker caption's Countdown and Now kinds (Clarity fix 1);
  - the top-row layout and the HUD-row bottom (`FairLife.hudBottom`, ActionBubble) include the EventChip and the caption.

**GoalPicker**
- CHANGE:
  - candidate `Prize`: exists per A1's rules and PrizeReady; progress 1; words GoalPrizePlant or GoalPrizeTend; Prize portrait; done on a PrizeTendDays or PrizeTendsToday rise; tap → `Trail.show(TendAnchor, "Prize")`; the automatic trail once per session;
  - tie order Ribbon, Prize, Plot, Index;
  - ComeBack prefers GoalBackPrize when tended today.
- Nothing else changes (holds, margins, existing done lines).

**ActionBubble**
- CHANGE: a focus target (own bed within `Ui.PromptDistanceStuds`) from `Season.focus`; mode "Prize"; TendButton and FaceButton call `Season.tend()` and `Season.openFaces()`.

**Stall**
- CHANGE: fall cards visible only while on sale; sorted first; NewBadge; UntilLabel. `listed` still comes from Stock_*.

**Satchel**
- CHANGE:
  - TABS + "Season" (rendered by SeasonPage);
  - Index rows hidden until released, so FoundLabel counts released crops;
  - plant mode filters by released;
  - the event chip and captions are told when Treats opens.

**FairLife**
- CHANGE:
  - season and event lines (host at the stage; KeeperNewVariety once a visit during a variety's first day);
  - `lanternBoost(on)` (the 18 PointLights ×1.4, client-local);
  - A1 uses the existing `greetAt`;
  - re-finds costume hats needs nothing (it never animates hats).
- Folds in buglist #38's block at this touch.

**Notify**
- CHANGE: rows 29 → Season.prizeTended, 30 → Season.result. Validation unchanged.

**FairClient**
- CHANGE: init order adds Season, FairEvents and SeasonPage (after Satchel; Notify stays last); render and second steps add Season and FairEvents.

**PatchView (S3)**
- CHANGE: the RipeBeacon rule.

**Unchanged:** StageService, ContestService, MonetizationService, RateLimiter, ShopSecrets, Products, DayMath, PumpkinLook, RibbonLadder, ContestRound, Sfx, Fx, Trail, SeedCart, ButtonFeel, WeighIn, WeighQueue, Podium, ContestCard, RibbonsPage, CountrysideLife, PlotSigns.

**New:** SeasonCalendar, SeasonService, StandingsService, Client.Season, Client.FairEvents, Client.SeasonPage (Scripts Detail).

## Progression Arc

| Area | What carries the player |
|---|---|
| Your patch (Drops 1-2) | unchanged: plots, ribbons, rosettes, Index (now 44 cards as varieties release) |
| The stall and the cart | + a fall variety every Friday at 500 → 1,500 → 2,500 → 4,000 coins; the encore week |
| The stage and the podium | unchanged weigh-offs, now with a countdown; build 2 adds the Grand Weigh-Off ceremony |
| The countryside (Drop 3) | unchanged; evening skies over the windmill |
| Prize Pumpkin Field (new) | plant → daily tends (+200 rising to +920) → extra tends → Bronze, Silver, Gold, Champion → the weekly races → the Grand Weigh-Off → (build 2) the Hall of Fame |

The arc escalates: bigger daily gains, rarer medals, a climbing race list and one fixed finale. It does not repeat.

## Scope cut

**Opening build (MUST, before Fri 23 Oct):**
- schema v3 with drills;
- SeasonCalendar, SeasonService (Prize Pumpkin, extra tends, missed days, the finale record and coins, dressing swaps, the field gate, evenings attributes);
- StandingsService (both races, boards, tab lists);
- GardenService, ShopService and Main changes;
- Content and Balance rows (4 varieties, the season, evenings, medals);
- the client modules and changes listed;
- the Prize Pumpkin Field world (45 parts);
- portraits and icons;
- Clarity fixes 1-3.

**SHOULD** (cut in this order if late, the last listed first):
- S1 lantern faces (fallback: the plain Jack face on every Prize in Halloween week);
- S2 NPC costumes;
- S3 ripe beacon;
- S4 the moon and camera FX (tint only);
- S5 the notification opt-in prompt.

**Arrives later as config:** nothing needs a publish within the fall season. Every week, evening, sale and the finale are rows in the opening build.

**Build 2** (target Fri 13 Nov, deadline Fri 20 Nov):
- the Grand Weigh-Off ceremony at the stage;
- the Hall of Fame (finale top 10 and weekly top 3, snapshotted once into `GiantPumpkinHallOfFame`, permanent on the PrizeRaceBoard and in the tab);
- champion and finale keepsakes on the Ribbons tab and the gate rail;
- titles (pick-from-list, on the OwnerSign sub-line, `title` field);
- the fall collection page in the Index;
- "overtaken" notifications (Creator Dashboard string; 100 visits needed);
- the HUD clarity drop.

Weekly quests stay out (a v4 schema if ever added).

## Build Order

Every Studio write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`. Never publish work in progress; Alt+P is Aiden's.

0. **Game Master, now:**
   - run D12's v258 capture and the Newer case before any edit;
   - `world/d3-90 finalize` (Drop 3 is verified live; after v3 the Drop 2 world can never be restored) and a fresh baseline `world/d4-01-baseline.json`;
   - render and upload the 37 portraits;
   - draft the Roblox Events and the Off-Platform Featuring request (gate below; the opening's request is due Fri 16 Oct).
1. **luau-scripter, server step 1 (alone):** PlayerSchema v3, PlayerData lists, SeasonCalendar, Balance and Content rows; D12 on the v3 build; mirror-gate S2/S3.
2. **world-builder, in parallel with 1:**
   - the field built in `ServerStorage.Drop4Stage` (attributes `D4`, `SwapTags`, `ShowWhen`; no tags) with `world/d4-90-install.luau` (status, apply, undo, round trip against the baseline);
   - costume hats and ScarecrowCostume saved parked;
   - LanternFaces templates;
   - proofs: Test 4 (cone, walks, beds, names) and captures.
3. **luau-scripter, server step 2:** SeasonService, StandingsService, GardenService, ShopService, Main, Analytics. Then D13-D16 server parts.
4. **experience-designer (build mode, after 2):** the UI Brief's GUIs, TendBurst, MoonBillboard, RipeBeacon, PrizeBanner and the handoff.
5. **luau-scripter, client:** Season, FairEvents, SeasonPage and the modified client list; cross-check the 10 literal FireServer call sites.
6. **Game Master:**
   - mirror and mirror-gate (S2/S3);
   - luau-reviewer (server lens: v3, finale idempotency, purchase-proof Prize, race writes; client lens) until PASS;
   - ui-designer finisher;
   - roblox-playtester 8/8;
   - drills D1, D4, D5, D7, D9, D11-D16;
   - walkthrough, blind play, fresh eyes;
   - the before/after board;
   - preflight (no Dev* attribute, no DevSeasonClock, helpers removed, dressing state recorded);
   - Aiden's Alt+P by Thu 22 Oct, restart servers, live checks, schema-snapshot v3.

## Part Budget

| Zone or agent | Parts | Notes |
|---|---|---|
| Hub (actual 199, cap 200) | 199 | costume and scarecrow swaps are one-for-one; the costume pieces are parked in ServerStorage when off |
| Patches, FairPaths, Ground, Countryside Near/Middle/Far, MorePatches, MarketLane, GlasshouseGarden (Drop 3 actuals) | unchanged | nothing added |
| FestivalField (actual 10, allowance 75) | 55 | paths 2, beds 24, race boards 4, entrance 3, decor 6, Halloween set 6 |
| **Under Map, worst state** | **824** | open and Halloween: the closed Gate parked. Before the opening: 818. After Halloween: 818. Cap 880, hard limit 1,200; actual before this cycle 780. |
| Runtime, server | ≤ 222 | Drop 3's 186 plus 6 Prize models × 6 parts |
| Client-local | ≤ 100 | unchanged: sky and beacon are GUIs and emitters on attachments |
| Templates, Assets, SeasonParked, Drop4Stage | not counted | as before |

Total 824 of 880; reserve 56 (FF spare 20, other districts' allowances untouched).

## PLAY-TEST WALKTHROUGH

Goal: as a new player inside an open season, complete onboarding, plant the Prize Pumpkin at your own bed, take an extra tend after three hours and the next day's tend, and see an evening and this week's variety.

Proof: `Players.<name>` attribute `PrizeTendDays` expected `2` and `PrizeLbs` expected `470`, within 5 seconds of step 11's tend (both written by SeasonService). Backup: `TutorialStep` 6. Read with `execute_luau`, `datamodel_type: "Server"`.

**Prep** (Game Master, Edit): ServerStorage attribute `DevSeasonClock` = 1792772100 (Fri 23 Oct 16:15 UTC: week 1, inside Golden Hour until 16:27:30). Memory mode. Removed at clean-up.

**Controls:**
- E = ActionPrompt and TendPrompt; R = WaterPrompt.
- `prompt:InputHoldBegin()` / `InputHoldEnd()` on the Client is the fallback transport.
- Buttons:
  - `PlayerGui.ActionGui.Bubble.Buttons.<PlantButton | WaterButton | WeighButton | StallButton | TendButton>`;
  - `PlayerGui.StallGui.Stall.Cards.Card_<cropId>.BuyButton`, `PlayerGui.StallGui.Stall.CloseButton`;
  - `PlayerGui.HudGui.BagButton`, `PlayerGui.SatchelGui.Satchel.Tabs.SeasonTab`, `PlayerGui.SatchelGui.Satchel.CloseButton`;
  - `PlayerGui.HudGui.GoalChip` (tap: trail).
- character_navigation at speed 1.

**Hazards per zone:**
- Workspace.Map.Hub: none.
- Workspace.Map.Patches: none.
- Workspace.Map.FairPaths: none.
- Workspace.Map.FestivalField: none (bed rails are solid; nothing hurts).
- Workspace.Map.Countryside: none (boundary at ±600).

**Steps** (solo; PatchIndex 1, Patch1, Bed1):
1. Spawn at `Workspace.Map.Hub.SpawnLocation`. Within 10 s expect:
   - Drop 3's step 1;
   - Server: ReplicatedStorage SeasonState "Open", SeasonId 1, SeasonWeek 1, FairEvent > 0 and FairEventEndsAt > the season clock; Stock_porcelain ≥ 2, Stock_blackfutsu 0;
   - `Workspace.Map.FestivalField.Entrance.GateOpen` present and `ServerStorage.SeasonParked` holding `Gate`;
   - player PrizeTendDays 0, PrizeReady true;
   - Client: `HudGui.EventChip.Visible == false` (PumpkinsSold 0); GoalChip GoalKind "FirstRibbon".
2. Drop 3 steps 2-5 (plant, water, weigh at Patch1.Slot1). Expect TutorialStep 3 and, within 2 s, `HudGui.EventChip.Visible == true` (still in the evening).
3. Drop 3 steps 6-7 (stall, buy, replant). Expect:
   - `StallGui.Stall.Cards.Card_porcelain.Visible`, `NewBadge.Visible`, UntilLabel non-empty;
   - `Card_blackfutsu.Visible == false`;
   - TutorialStep 6.
4. When Slot1 is ripe, weigh again (PumpkinsSold 2). Within 10 s of idle expect:
   - Client: GoalChip GoalKind "Prize"; `Workspace.ClientFx.Trail` Target `Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor`;
   - `Hub.People.Host` LastLineKey "HostSeasonIntro" (if within 40 studs of the ArrivalPoint).
5. Navigate to `Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor` (route via the gate front (−44, 1, −45), (90, 1, −45), (90, 1, −147); about 16.7 s). Expect `ActionGui.Bubble` Mode "Prize" and `Buttons.TendButton.Visible`.
6. Press E or click TendButton. Expect:
   - Server: PrizeTendDays 1, PrizeLbs 200, PrizeTendsToday 1, PrizeReady false;
   - `Workspace.Runtime.Prize.Prize_<UserId>` with Lbs 200 and BedIndex 1;
   - `Bed1.BedSign.SignGui.OwnerLabel.Text` non-empty;
   - Client: `MomentGui.PrizeBanner` BannerKind "Planted" within 1 s.
7. Press E again. Expect no change (PrizeTendsToday 1).
8. Game Master: DevHooks `Season Clock 1792782900` (+3 h, same UTC day). Within 2 s expect PrizeReady true.
9. Press E. Expect PrizeLbs 250 and PrizeTendsToday 2.
10. Game Master: DevHooks `Season Clock 1792845300` (Sat 24 Oct 12:35 UTC, the next UTC day). Within 2 s expect PrizeReady true.
11. Press E. Expect **PrizeTendDays 2 and PrizeLbs 470** (200 + 50 + 220).
12. Click `HudGui.BagButton`, then `Tabs.SeasonTab`. Expect `SatchelGui.Satchel` OpenTab "Season" and `Pages.SeasonPage.PrizeCard.WeightLabel.Text` containing "470".

**Abort if:**
- SeasonState is not "Open" 20 s after spawn (the dev clock is missing);
- `PrizeBeds.Bed1` or its TendAnchor is missing;
- PrizeTendsToday reaches 2 at step 7 (a double tend means the build is broken);
- CameraType is Scriptable 5 s after a moment;
- any error from Main, a Service, FairClient or a Client module (Season, FairEvents and SeasonPage included).

**BLIND PLAY goal** (DevSeasonClock in week 1, otherwise real time; 10 minutes or 30 rounds):
- Pass:
  - Drop 3's gates (TutorialStep ≥ 5, PumpkinsSold ≥ 1, found through the world);
  - PrizeTendDays ≥ 1 read server-side, the field reached by the chip, trail or host;
  - no season HUD element before the first weigh-in.
- Informational: whether it noticed an evening or the race boards.

**Fresh eyes:**
- The 18-frame first 5 minutes keep Drop 3's A/B questions. Six season frames are added: the intro, the field with the boards, the planting banner, an evening sky with the chip, the Season tab, Lantern Night.
- Added questions: "What is the Prize Pumpkin and when is it weighed?" and "Would an older teen or adult keep playing this, and why?"
- Pass: the main loop and the next goal are never unclear, and the season is explained by the frames.

**Playtester manifest deltas:**

| Test | Must now find |
|---|---|
| Test 1, structure | 47 scripts at the B paths; 10 RemoteEvents (9 if S1 is cut); the FestivalField pieces by name with Status "Open"; 6 PrizeBed models with Soil, TendAnchor+TendPrompt, BedSign, BedFence; both race boards; `ServerStorage.SeasonParked`; Templates.LanternFaces (6, S1); SeasonGui (S1); HudGui.EventChip; MomentGui.PrizeBanner; Satchel SeasonTab and SeasonPage; 1 SpawnLocation |
| Test 2, substance | `--!strict`; byte-identical to the v258 mirror except the modified list; PlayerSchema v3 with `MIGRATIONS[1]` and `[2]`; one ProcessReceipt; every DataStore write pcall'd; no absolute world position in scripts; no server write of Lighting, NPC CFrames or costume CFrames (re-parents only); no pass or product read in the Prize code path |
| Test 3, remotes | 10 remotes; handlers for every C→S remote; 10 literal FireServer sites; Ui_Notify rows 1-30 with the layouts on both sides; no string on rows 29-30 |
| Test 4, world | the cone with every piece over 8 studs outside it (a 20-stud test giant in each bed); Trail pathfinding Success from every gate front and ArrivalPoint to its TendAnchor within 110% of the Connection Point table; reach 16 from the walk; reserved names unused; dressing at three dev clocks (before the opening, Halloween, after) with Map ≤ 880, Hub ≤ 200, no tag under ServerStorage, costumes on their heads; zone 5 for the three reserved districts |
| Test 5, UI | the UI Brief Names; 6 tabs ≥ 44 px at 844x390 and 667x375; captions and the chip at 14 px on one line; nothing season-related while Treats shows; no TextBox; glyph rules |
| Test 6, tags and config | PrizeBed 6; Balance Season and Standings keys present and each read; Crops 11, Seasons 1, FairEvents 4, PrizeMedals 4, LanternFaces 6, Messages 30; every `sales` window on a 300 s boundary; FestivalEndsAt 1793577600; 37 new Portraits ids Success |
| Test 7, performance | Showcase(1500) + 6 Prize models at 20 studs + an evening with sky FX + the Halloween set: server Heartbeat ≤ 20 ms; client-local parts ≤ 100; continuous emitters ≤ 60/s; PointLights 18 |
| Test 8, boot | clean boots at the three dev clocks: within 2 s the season and evening attributes; within 10 s the dressing state and both boards filled (Memory); no warnings from game scripts |

## Risk Areas

- **Rollback after release** (v3: v258 and v173 read-only for Drop 4 players).
  - Mitigation: D12; the release ask says it plainly; restart servers after Alt+P; the undo is Private plus a roll-forward.
- **Scope in 2-3 days.**
  - Mitigation: the strict MUST/SHOULD cut lines.
  - Every date is config, so the publish can land any day before Fri 23 Oct 16:00 UTC and the season opens itself.
- **The weekly race reads as pay-to-win to 16+ players.**
  - Mitigation: Instant Grow stays out; the passes' effect is disclosed; the Prize race is purchase-proof.
- **A daily walk of 15-19 s.** Mitigation: the trail, the chip and balanced bed assignment. If fresh eyes calls it tedious, later beds can move nearer (FF has 20 parts spare).
- **The OrderedDataStore budget and outages.**
  - Writes at most one per player per 30 s per store, async with retries; reads every 300 s.
  - The profile stays the truth, and boards back-fill at the next tend.
- **A dev clock leaking live.** Mitigation: `RunService:IsStudio()` guards; the preflight checks no Dev* attribute; live offset 0.
- **ShowWhen swaps and tags.** Mitigation: no tags on swapped pieces; Test 4 censuses tags; the preflight records the dressing state; d4-90 round trips account for `ShowWhen`.
- **GardenService register pressure.** +1 top-level local (about 128 of 200).
- **Fresh eyes on the first minutes.** Mitigation: no season HUD before the first weigh-in; the Prize goal only after two weigh-ins and TutorialStep 6.
- **Paid random items question** (pre-existing). Raised under questionnaire; Drop 4 adds no paid or random-for-Robux element.
- **The live v258 Jack look ends at 1 Nov 00:00 UTC, on US Halloween evening (MEDIUM).** Fixed in this drop (Mon 2 Nov). If Drop 4 slips past 31 Oct, a one-row hotfix carries `FestivalEndsAt`.
- **Audio picked by metadata.** The new uses reuse verified takes; the release ear checks.

## Mobile Checklist

- [x] Every action has a touch path: the bubble's TendButton and FaceButton, the chip tap (trail), the event chip (opens the Season tab), the Season tab's Show me, the face picker's 64 px buttons.
- [x] UI is Scale-based with 44 px targets and 14 px text at 844x390 and 667x375. Nothing new sits under the move or jump zones, and the bubble clamp includes the new HUD row items.
- [x] Parts are under budget: 824 of 880 (hard limit 1,200); client-local ≤ 100.

## Proposals for Aiden's review (not gates)

1. The player-facing name "Prize Pumpkin Season". "Harvest Season" sits close to GAG2's "Fall Harvest", and "Great Pumpkin" is a GAG seed.
2. The Grand Weigh-Off on Sat 28 Nov 18:00 UTC (Thanksgiving weekend, the Saturday traffic peak; 1 PM ET, 10 AM PT, 18:00 UK).
3. The four varieties, their weeks and prices (all within a first-hour budget so every race is open to newcomers), and the encore week.
4. Prize growth:
   - 200 lbs, +20 per tend-day;
   - up to 3 extra tends a day, 3 h apart, at a quarter each;
   - 50 lbs per missed day;
   - medals at 2,500, 7,500, 15,000 and 30,000;
   - 1 coin per lb at the finale.
5. Fair evenings hourly at :07:30-:27:30 UTC; Lantern Night every other hour in Halloween week.
6. The Jack-o'-Lantern look ends Mon 2 Nov 00:00 UTC.
7. Instant Grow-boosted pumpkins stay out of the weekly race (one Balance row flips it).
8. The six lantern faces and the costumes.
9. The cuts: weekly quests and a themed per-server weigh-off.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 4 release: once every gate passes (reviewer, mirror-gate with schema-guard S2/S3 for v3, playtester 8/8, drills D12-D16 plus the re-runs, walkthrough, blind play, fresh eyes), review the before/after board and press Alt+P by Thu 22 Oct so the season opens by itself Fri 23 Oct 16:00 UTC, then restart servers for updates. Know before you press: from this release saves are version 3, and v258 (or v173) can only show them read-only (nothing saves, purchases wait), so the undo is the Audience switch to Private plus a roll-forward fix, not a Version History restore.", "since": "2026-10-14" }
- { "gate": "spending", "ask": "The launch ad campaign: the Game Master brings the costed plan (Engagement objective for age-checked highly engaged 16+ players, a small Plays test beside it, 16:9 fall creatives); you set the daily budget and dates. The plan starts at the opening (Fri 23 Oct), judges after 7-10 days, and is read against the Manage audience count. No expedited review fee (your decision, 2026-10-14).", "since": "2026-10-14" }
- { "gate": "studio_ui", "ask": "Creator Hub, in your Chrome with your OK: create Roblox Events with Notify Me for 'Prize Pumpkin Season opens' (Fri 23 Oct 16:00 UTC), 'Lantern Nights' (Mon 26 Oct - Sun 1 Nov) and 'The Grand Weigh-Off' (Sat 28 Nov 18:00 UTC); request free Off-Platform Featuring 7+ days ahead (by Fri 16 Oct for the opening, Mon 19 Oct for Lantern Nights, Sat 21 Nov for the finale); post update announcements (60 characters, at most every 3 days) at the opening, Halloween week and finale week; swap in the fall thumbnails and icon at the opening.", "since": "2026-10-14" }
- { "gate": "questionnaire", "ask": "Confirm the 'no paid random items' answer still stands. Looks are rolled free at the weigh-in on seeds bought with coins, and coins can be bought with Robux; the research memo says to treat that as covered (unconfirmed). Drop 4 adds no paid or random-for-Robux element: the Prize Pumpkin has no roll and fair evenings are free, time-based odds for everyone. Recommended: keep the answer; if you want belt and braces, a later build can publish look odds in the Index.", "since": "2026-10-14" }
- { "gate": "studio_ui", "ask": "Build 2, once the game has 100 visits: create the experience notification string ('Your {crop} lead was passed in this week's race' style, 99 characters, no time pressure) in Creator Dashboard > Engagement > Notifications and copy its asset id to the Game Master; enable Allow HTTP Requests in Game Settings only if the Open Cloud notification package needs it.", "since": "2026-10-14" }

Sources (originality check and policy):
- [Grow a Garden 2 Atlantic Giant Pumpkin (allthings.how)](https://allthings.how/grow-a-garden-2-how-to-get-the-atlantic-giant-pumpkin/)
- [Grow a Garden 2 Atlantic Giant guide (rpgstash)](https://www.rpgstash.com/blog/grow-a-garden-2-atlantic-giant-pumpkin-guide)
- [Grow a Garden Ghoul Garden guide (findingdulcinea)](https://findingdulcinea.com/grow-a-garden-ghoul-garden-halloween-event/)
- [Grow a Garden Halloween event (rblxguide)](https://rblxguide.com/games/grow-a-garden/events/halloween-event)
- [Ghoul Garden schedule (allthings.how)](https://allthings.how/grow-a-garden-ghoul-garden-schedule/)
- [Most popular Roblox games by live players (rowatcher)](https://rowatcher.com/news/the-most-popular-roblox-games-right-now-ranked-by-live-players)
- [World Championship weigh-off 2026 (Fox 9)](https://www.fox9.com/news/anoka-travis-gienger-wins-5th-world-championship-pumpkin-weigh-off-2026.amp)
- [B.C. giant pumpkin weigh-off, 2026-10-03 (CP24)](https://www.cp24.com/news/canada/2026/10/03/oh-my-gourd-bc-giant-pumpkin-weigh-off-comes-down-to-1-pound-difference/)
- [Paid random items (Roblox docs)](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items)
- [Monetization guidance: urgency, countdowns, calls to action (Roblox docs)](https://create.roblox.com/docs/en-us/production/monetization.md)
- [Experience notifications (Roblox docs)](https://create.roblox.com/docs/en-us/production/promotion/experience-notifications)

ARCHITECTURE COMPLETE

---

## Game Master decisions at acceptance (2026-10-15)

1. **The blueprint is accepted as Drop 4's source of truth.** It is report 101 verbatim, saved as `architecture-v2-drop4.md`. Every completeness item is present:
   - HOOK; ORIGINALITY CHECK PASS (online); CONTENT LABEL TARGET Minimal; KITS USED none;
   - PART BUDGET 824 against the 880 cap and the 1,200 hard limit (Festival Field 55 of its 75);
   - world positions and dimensions in studs (the Prize Pumpkin Field table);
   - two new remotes, each with server validation in the Data Flow table;
   - schema v3 as an additive migration, with the live build's handling of a v3 save and drills D12-D16;
   - a PLAY-TEST WALKTHROUGH with an attribute proof (PrizeTendDays 2, PrizeLbs 470);
   - WAITING ON AIDEN, and the ARCHITECTURE COMPLETE trailer.
2. **Aiden's picks (2026-10-15):**
   - **Direction A, Prize Pumpkin Season** (over B, the Harvest Festival).
   - **The weekly race counts everything.** `Standings.RaceAllowsInstantGrow` is **true**: Instant Grow-boosted pumpkins enter the weekly race like any other. D16 changes to match: a boosted weigh records. The Season tab says plainly that boosts and passes count in the weekly race, in neutral words. The Prize race stays purchase-proof by design.
   - **Roblox Events: create and submit.** The Game Master creates "Prize Pumpkin Season opens" (Fri 23 Oct 16:00 UTC), "Lantern Nights" (Mon 26 Oct - Sun 1 Nov) and "The Grand Weigh-Off" (Sat 28 Nov 18:00 UTC) in Creator Hub through Aiden's Chrome, with Notify Me, and submits the free Off-Platform Featuring request for the opening by Fri 16 Oct. That resolves the architect's first studio_ui entry for the events. The thumbnails swap at the opening stays in it.
3. **The proposals stand as defaults** (Aiden named no change): the name "Prize Pumpkin Season"; the finale Sat 28 Nov 18:00 UTC; the four varieties, their weeks and prices, and the encore; the Prize growth numbers and medal weights; fair evenings at :07:30-:27:30 every hour; the Jack-o'-Lantern look ending Mon 2 Nov 00:00 UTC; the six lantern faces and the costumes; the cuts (weekly quests, a themed per-server weigh-off).
4. **Checked against the code before accepting:**
   - `GardenService.isCropActive` (line 492) gates both planting (line 1033) and the shop (`ShopService.stockFor`, line 101), so splitting "released" (planting, buglist #1) from "on sale" (the shop) touches exactly those calls.
   - The look roll's festival test is `os.time() < tuning.FestivalEndsAt` (GardenService line 943); moving `FestivalEndsAt` to 1793577600 needs no code.
   - PlayerData loads a profile newer than its SCHEMA_VERSION as `OUTCOME_NEWER` (lines 622, 781-789), so a v258 server shows a v3 save read-only, as the architect states. D12 re-proves it before any edit.
5. **The questionnaire question stays with Aiden, unchanged by this drop.** It concerns random looks on seeds bought with coins, where coins can be bought with Robux. The Game Master's recommendation: keep the current answer, and publish look odds in the Index in build 2 (cheap, and removes the doubt). Drop 4 adds nothing random for Robux.
6. **Build order, Game Master step 0:**
   - D12's capture on the v258 code, before the scripter's first edit;
   - `world/d3-90` MODE "finalize" (Drop 3 is verified live, and v3 makes a Drop 2 restore impossible anyway), then a fresh baseline `world/d4-01-baseline.json`;
   - the 37 portraits;
   - the events (decision 2).
7. **Studio sessions run one writer at a time for play.** The scripter owns play sessions while it builds. The world-builder proves in Edit (pathfinding, rays, censuses) and starts no play session while the scripter is running.
8. **Timeline:** the opening build to Aiden by Wed 21 Oct for his Alt+P by Thu 22 Oct, so the season opens by itself on Fri 23 Oct 16:00 UTC. Build 2 targets Fri 13 Nov (deadline Fri 20 Nov). If the opening build slips, the season still opens at whatever moment the build is published (every date is a config row), and the events are edited to match.
9. **Rollback after release:** Audience Private plus a roll-forward fix. Saves become v3, so a Version History restore of v258 or v173 is not an undo for anyone who played Drop 4.

### Build step 1 and its review (reports/v2/103, 105), Game Master decisions

The Game Master's check: Studio holds 42 scripts with djb2 sum 100,369,415,157, and the six changed scripts equal report 103's identity table. The repo mirror was written from the scripter's verified copy (mirror-from-copy: 42 of 42 by bytes and djb2). mirror-gate on the game folder passes with 0 findings; schema-guard reads v3 63511b45536c0867 over the v2 snapshot (gate-d4-step1.json).

10. **The step 1 review passes (report 105: 3 LOW, no CRITICAL, HIGH or MEDIUM).**
    - Its three fixes go into build step 2, sent to the running scripter:
      - #1 announceRestock skips always crops (with stockFor's sale windows);
      - #2 weekOf and dayGain fail closed on NaN;
      - #3 the singular rows PrizeBedDay, SeasonDayLeft and PrizeDay.
    - So do its seven notes for step 2:
      - (a) a finale recorded after endsAt;
      - (b) whole finale coins;
      - (c) store-name length with the Studio suffix;
      - (d) the weekly race tie within 0..999;
      - (e) the two Season types aliased apart;
      - (f) R1 on the two new remotes until step 5;
      - (g) build 2's title from a server list.
11. **This Studio session must not be published until Drop 4's gates pass.** From step 1 on, it holds schema v3. A publish would:
    - move every joining player's save to v3, so a v258 restore stops being an undo;
    - ship a half-built season, with a near-constant false cart toast once the fall crops release.

    Aiden is told in plain words. A v258 hotfix, if one is needed before the Drop 4 release (for example `FestivalEndsAt` if Drop 4 slipped past 31 Oct), is built from the v258 version, never from this session.

### The Prize Pumpkin Field (reports/v2/104, world-builder), Game Master decisions

The Game Master's check, Studio in Edit, read-only:
- Map attribute Layout "Drop4"; FestivalField Status "Open", pre-opening dressing.
- Map 820 parts, Hub 199, FestivalField 50.
- PrizeBed tagged 6; SeasonalDecor 135; Bed1-6 each with a disabled TendPrompt.
- SeasonParked holds 14: 6 CostumeHat, GateOpen, the Halloween set, ScarecrowCostume.
- Templates.LanternFaces 6; Drop4Stage.New empty; no tagged instance under ServerStorage.
- No game script reads the Map's Layout attribute.
- The fourteen captures were looked at (reports/v2/104-world-captures).

12. **The field is accepted:** zones, tags, beds, the swap contract and the d4-90 install with its undo, proven by d4-40 to d4-49. Follow-ups:
    - **#1 MEDIUM (buglist #55), fixed this drop:**
      - the field's Border pieces become solid: CanCollide true on CornRing_North, _South, _East, _West and Bales, as recorded d4-90 property rows (apply records the old value, undo restores it; the Drop 3 decision 11 pattern);
      - then d4-42, d4-46 and d4-47 re-run in the open dressing.
      - The world-builder's probe already showed every route entering at the gate (x 86.6..88.1, ratios 0.825..0.919). Before the opening the closed Gate seals the field and routes return NoPath. That is the design: no Prize goal exists before the opening, so no Trail is drawn into the field.
      - **The playtester runs the Trail check in the open dressing.**
    - **The FieldArch crossbar becomes inert** (deviation 9): the crossbar (y 11..12.5) becomes its own CanCollide-false union, a sibling named `FieldArchCrossbar` with no tag. The existing FieldArch keeps its name, class and place. Cost: +1 part (FestivalField 51 of 75). The doorway is the most-jumped spot of the drop, and a head bump at the apex there costs more than one part.
    - **The bed-walk garland reads as glowing planks, not lanterns** (open-3, halloween-4). From the walk, LanternGarland_Walk's all-Neon Lights union shows as a continuous cream bar down the middle of the walk, with cream crossbars at each gantry: a glowing cross, not a string of lanterns. Fix:
      - rebuild the Lights union as discrete lanterns (small Neon blocks, spaced, hanging under a thin dark line), and turn the gantry crossbars into dark beams;
      - same names, tags and union count per material, so the part count does not move;
      - no non-colliding piece with its lowest point under 7 studs over a route;
      - LanternString_Path keeps its look (its lanterns read as lanterns in halloween-2).
    - **#2 LOW: the Part Budget line becomes 821 before the opening and 832 in the worst state (Halloween), with the crossbar.** FestivalField is 51 before the opening and 62 at worst, of its 75 allowance; cap 880, hard limit 1,200. Nothing is removed: the extra seven are the all-Neon unions that the one-material-per-union rule separates.
    - **#3 LOW (buglist #56):** the Box gate unions in the three reserved districts and the East stubble posts get PreciseConvexDecomposition when their district opens.
    - **#4 LOW (buglist #57):** fold world/d4-capture.ps1 into tools/capture.ps1 the next time captures are wanted.
    - The CollisionFidelity-after-yield note goes into luau-notes KNOWN GOTCHAS.
    - **Order:** the world-builder's follow-up runs once the scripter's step 2 has stopped its play sessions (decision 7), alongside the step 2 review. Every proof call ends in the pre-opening dressing.
    - **d4-90 MODE "finalize"** runs only after Drop 4 is verified live.

### Build step 2, the season server (reports/v2/106, luau-scripter), Game Master decisions

The Game Master's check:
- Studio in Edit holds 44 scripts, djb2 sum 108,725,581,020. The eight new or changed scripts equal report 106's identity table: SeasonService and StandingsService (new), GardenService, ShopService, Main, Analytics, SeasonCalendar and Content.
- The repo mirror was written from the scripter's gated copy (mirror-from-copy: 44 of 44 by bytes and djb2).
- mirror-gate on the game folder fails on exactly the two expected R1 findings: `Season_Tend` and `Season_Face` have no client caller until build step 5. Every other rule is 0. schema-guard reads v3 63511b45536c0867 over v2 f8bac6048cbe344a (gate-d4-step2.json).
- The gate is not forced. It must pass before the release, once step 5 adds the callers.

13. **Step 2 goes to luau-reviewer** with the scripter's deviations 1-13 for judgement (report 110). Its server lens:
    - the purchase-proof Prize;
    - finale idempotency;
    - the race writes and Studio's store isolation;
    - the dressing swaps;
    - the look-roll arithmetic against v258.
    - **The walkthrough is amended at step 8 (report 106 #1).** Set `DevHooks Season Clock` to the player's own `PrizeNextTendAt` (read on the Server), not the absolute 1792782900. The extra tend opens 3 h after the planting tend, and that tend happens some seconds after spawn on the season clock. The expected values stand: 250 lbs after step 9; `PrizeTendDays` 2 and `PrizeLbs` 470 after step 11.
    - **Accepted for review as designed:**
      - deviation 5: the week board's Sub line carries WeekRaceNote, "Boosts and passes count in the weekly race" (decision 2, in neutral words);
      - deviation 6: an unpicked Prize wears the Jack-o'-Lantern face in Halloween week, so Lantern Night shows a row of lit giants;
      - deviation 10: the bed-sign wording.
    - **Report 106 #3** (the rollover's older-season record needs a second Seasons row) is buglist #58. **#4** (the world GUIs) is the experience-designer's build, running now (report 107).
    - **The 17 Drop 4 item portraits are rendered and uploaded:**
      - tools/portraits_drop4.py; art/portraits/items; contact-items-drop4*.png; uploaded.json, 96 files;
      - medals are metal discs with a raised enamel pumpkin; the faces are cell for cell world/d4-31.
      - The Game Master swaps all 37 Drop 4 ids into Config.Portraits once every one reads Completed with PreloadAsync Success. The 20 fall crops are already Completed.
    - **Done the same afternoon.** All 37 read Completed in the thumbnails API, and the served images are the uploaded art.
      - The Game Master wrote Config.Portraits (the module's header names the Game Master as its writer): 37 ids in, no stand-in left, 4,602 bytes, djb2 3677037634. It compiles, and the mirror equals Studio.
      - mirror-gate is unchanged: only the two R1.
      - ContentProvider:PreloadAsync in the Edit datamodel now returns Failure for every image, the shipped Coin and Bell included, so the Success check moves into a play session: the playtester's Test 6, or the Game Master's before the board. content/assets.json gains the 37 ids then.

### The field's follow-up (reports/v2/109, world-builder) and the step 2 review (110), Game Master decisions

The Game Master's check, Studio in Edit, read-only:
- Layout Drop4, Status Open; Map 822, Hub 199, FestivalField 52.
- The five Border pieces have CanCollide true.
- FieldArch is a colliding UnionOperation, 11 x 11 x 1. FieldArchCrossbar is CanCollide and CanQuery false, with no tag.
- LanternGarland_Walk keeps SeasonalDecor. Beams is non-colliding with its lowest point at y 7.75; Lights is Neon with its lowest point at y 8.0.
- SeasonParked 14, Gate at home, no tagged instance under ServerStorage, PrizeBed 6, SeasonalDecor 135.
- The four captures were looked at. From the walk, the garland now reads as lanterns hanging from a dark line under dark gantry beams.

14. **The field's follow-up is accepted.**
    - **Buglist #55 is fixed:**
      - all six gate-front routes enter by the gate in the open and Halloween dressings (worst ratio 0.937 and 0.951);
      - the decor clause finds nothing;
      - the d4-90 round trip is EQUAL on the baseline.
    - **#1 LOW is accepted as is.** It is a 3.25-stud opening west of the gate before the opening; the closed gate leaf (3.5 studs) can be jumped too.
      - The window is one day, Thu 22 to Fri 23 Oct 16:00 UTC.
      - An early visitor finds six "Prize bed" signs and disabled prompts, and the server refuses every tend before the opening.
      - No Prize goal or Trail exists then. A corn block would cost a part and would not seal the field anyway.
    - **#2 LOW:** the Part Budget line is now **822 before the opening and 833 at worst**, with the Beams union: FestivalField 52 and 63 of 75, cap 880.
    - **#3 LOW** goes into buglist #57: world/d4-62-capture-jpg.ps1 maximises Studio on the primary monitor and takes the crop as a parameter.
    - **The luau-notes candidates** (GetPartsInPart counts a touching probe; PowerShell variable names ignore case) are in KNOWN GOTCHAS (deaa66f). Two older entries were folded to stay at the 650-line cap.
15. **The step 2 review (report 110) says NEEDS FIXES: 1 HIGH, 1 MEDIUM, 2 LOW, no CRITICAL.** All four go into build step 5, with the reviewer's exact code. A focused re-review of step 5 and the three server functions follows.
    - **#1 HIGH:** the two client callers (R1 x2), plus ClientState's two Remotes rows.
    - **#2 MEDIUM:** StandingsService.writeBody re-kicks a failed write while its player is present, and checkConfig requires WriteMinGapSeconds > 0. The weekly race has no copy in the profile, so a lost write would cost a weekly best for good.
    - **#3 LOW:** readDevClock clears SeasonClockOffset first. The Game Master adds SeasonClockOffset to the preflight's attribute check, beside the Dev* names.
    - **#4 LOW:** queueWrite re-points a reused slot to the current Player.
    - **The review confirms:**
      - the purchase-proof Prize;
      - finale idempotency, with coins and keepsake in one draft;
      - the pre-opening proof, under which the season opens by itself in a running server at 16:00 UTC;
      - v258's look roll when the multipliers are 1;
      - the race budget at 20 players;
      - Studio's store isolation;
      - all 13 deviations;
      - decision 13's walkthrough amendment.
    - **Informational.**
      - The A2 table's Champion pace is tend-day 34, not 33, at most 36,210 lbs: the opening Friday holds only 3 tends.
      - Build 2's Hall of Fame snapshot must allow for an absent player's finale weight, which reaches the Prize race store only at their next join. That goes to next_planned for build 2.

### The season UI (reports/v2/107 and its handoff 108, experience-designer), Game Master decisions

The Game Master's check, Studio in Edit, read-only:
- Every UI Brief Name probed is present: the EventChip parts, TendButton and FaceButton, PrizeBanner, SeasonGui.FacePicker (DisplayOrder 30, ResetOnSpawn false), SeasonTab.Dot, SeasonPage sections, the stall's NewBadge and UntilLabel, RipeBeacon, MoonBillboard and TendBurst.
- FestivalField holds 9 SurfaceGuis.
- The five ScrollingFrames have inset None, padding 11 / 11 / 8 / 11 / 10.
- No TextBox; 44 scripts, unchanged.
- The eleven captures were looked at.

16. **The season UI is accepted. Buglist #59 (the satchel flicker) is fixed** by file 19, which the designer reproduced and re-measured. The Game Master's own play-session check follows step 5. The handoff's open questions and report 107's issues:
    - **Q1:** an unpicked Prize's FaceButton shows `Items.Event_LanternNight`, the plain jack-o'-lantern that the world shows (deviation 6). After a pick it shows `Items.Face_<id>`.
    - **Q2 and #2:**
      - The field boards get their own Text row, `RaceBoardRow` "%d. %s lbs · %s" (rank, lbs, name), so truncation eats the end of the name. `BoardRow` stays as the Records Board's.
      - The bed sign shows the medal on its days line: new Text rows `PrizeBedDaysMedal` "Tended %s days · %s" and `PrizeBedDayMedal` "Tended 1 day · %s", with the medal's display name. A2's promise stands.
    - **Q3:** in the encore week the stall card hides NewBadge and keeps UntilLabel. No new key.
    - **Q4:** the encore week's WeekCard picture is `Items.SeedBag`.
    - **Q5 and #3:** world text is accepted at "readable from the board side of the path, or two studs in front". The Season tab shows the same rows at 15 px. The playtester's Test 5 reads one real bed sign and one real board in a play session.
    - **#5:** RaceEmpty goes on the first empty board row only.
    - **#7:** new words, keys unchanged: EventLeft "{time} left", EventSoon "Starts in {time}", WeekNext "Next: {crop} · {date}".
    - Q2's text rows, #5, #7 and Q1 go to build step 5 with review 110's four fixes.
    - **#1 MEDIUM:** the lantern string stands between the FieldPath and both race boards, and its Lights read as the same cream bar the garland had (capture 08). World-builder:
      - move LanternString_Path to the path's west edge (about x 84.5), so nothing stands between the path and a board;
      - rebuild its Lights as hanging lanterns under a dark line, as the garland was;
      - re-run the trail, decor and collision proofs.
    - **#4 LOW**, folded into the same world-builder run: raise the six BedSigns by 0.5 stud, to the architecture's y 2; their SignGuis ride along. The ui-designer finisher then puts the owner line back to 76 and checks that it fits.
    - **#8 LOW:** the Game Master re-renders the six Face_* portraits as close-ups with darker carved features, so they tell apart at 65 px. Then upload and swap the ids (data only).
      - Done the same afternoon. The six faces are now seen straight on with dark carved features (tools/portraits_drop4.py), and all six are distinct at 48 px.
      - The re-render also found a tool bug: the Prize Pumpkin's own default Face voxels carried the "F" key. That did not affect the first three-quarter renders, which kept them body-coloured, and the tool now makes them plain body.
      - The six faces were uploaded and read Completed; the served images are the new art.
      - Config.Portraits' six Face_* ids are swapped in Studio: 4,603 bytes, djb2 1626500490, compiles.
      - The repo mirror catches up with step 5's mirror, because the scripter is mid-run in Studio. The superseded first ids are kept in uploaded.json.

### The lantern string and the bed signs (reports/v2/112, world-builder), Game Master decisions

The Game Master's check, Studio in Edit, read-only:
- Map 823, FestivalField 53, Layout Drop4.
- LanternString_Path's Posts, Lights and Line are all at x 85.00: Posts collide; Lights (Neon, lowest point y 8.0) and Line (lowest point y 7.75) do not.
- All six BedSigns are at centre y 2.00, each keeping its SignGui.
- 9 SurfaceGuis; SeasonParked 14.
- The new capture 08 shows both race boards read in full from the FieldPath, with nothing in front of them.

17. **The string and the signs are accepted.** The string moved to x 85 (not 84.5) to clear the open gate leaf. It has one lantern per span, and the Halloween pennants were rebuilt on the new line. The sight lines from the path to the boards are 0 of 32 blocked (6 before), and the round trip is EQUAL. **The budget line is 823 before the opening and 834 at worst.**
    - **#1 LOW:** the raised signs float 0.48 stud above the lawn, because the strip between the walk and the soil is plain terrain.
      - Fix: one non-colliding stake union for all six beds, two stakes under each board's ends. This is +1 part, so the budget becomes 824 and 835.
      - A board union cannot be rebuilt without destroying its SignGui, so the stakes are their own union.
    - **#3 LOW:** the Trail agent's first plan from a far start runs one 62-stud leg through the hay-bale pile's corner (Border.Bales) by the entrance.
      - Move Bales 4 studs east (x 100..104) as a recorded d4-90 row. No part change.
      - It is cheaper than a playtester finding later, and the piece is decor.
      - #1 and #3 go to the world-builder in one more short run (report 113). It re-runs the trail and decor proofs and the round trip.
    - **#2 LOW:** `Entrance.ArchSign.SignGui.Panel.UICorner` is renamed `Corner` by the ui-designer finisher.
    - **#4:** as decision 14.
    - The luau-notes candidates (pathfinding's long straight legs need a segment test; a bounding-box point test calls a doorway sealed) wait for the next notes pass.
18. **The stakes and the bales are accepted (report 113).**
    - The Game Master's check, Studio in Edit: Map 824, FestivalField 54, BedSignStakes non-colliding and non-queryable, Bales at x 102 and colliding, 9 SurfaceGuis.
    - The capture shows Bed1's sign standing on its two stakes from the walk.
    - The round trip is EQUAL with the new CFrame record. **The budget line is 824 before the opening and 835 at worst.**
    - **#1 LOW is accepted as is.** The Trail planner's long first leg now passes the pile at about a stud (0 crossings). It passes the race-board posts, the garland posts and the Bed6 sign by the same margin, and Client.Trail re-plans as the character moves.
    - **#2** (the planner smooths through the ring's end before the opening): informational. No Trail is drawn before the opening.
    - **#3** goes into buglist #57: world/d4-93-front-studio.ps1, because Studio does not redraw its 3D viewport while another window is in front.
    - The scripter was told that PrizeBeds now holds a non-bed child. Beds are found by the PrizeBed tag; no script mentions "PrizeBeds".

### Build step 5, the season client (reports/v2/111, luau-scripter), Game Master decisions

The Game Master's check:
- Studio in Edit holds 47 scripts, djb2 sum 105,017,761,415.
  - Every changed row equals report 111's identity table.
  - That includes the three new client modules and Config.Portraits with the Game Master's face ids.
- The repo mirror was written from the scripter's gated copy (mirror-from-copy: 47 of 47).
- **mirror-gate PASSED** on the game folder: remote-audit 0 (9 handlers, 10 callers, R1 closed), and every other rule 0. schema-guard reads v3 over v2 (gate-d4-step5.json).

19. **Step 5 goes to a focused re-review (report 114).**
    - In the scripter's play session the walkthrough passes: `PrizeTendDays` 2 and `PrizeLbs` 470 at step 11, with decision 13's step 8.
    - Also proven in play:
      - the face picker and Q1;
      - the Harvest Moon and the Lantern Night tint;
      - the boards and the signs;
      - the Seeds page with 4 seed kinds, at one card size in 60 of 60 frames. **Buglist #59 is fixed.**
    - Report 111's issues:
      - **#1:** walkthrough step 2 now reads "the EventChip shows within 2 s of the weigh-in's end (camera back to Custom)". The chip steps aside during the full moment by design.
      - **#2:** the PrizeRaceBoard's Sub line gets its own Text row, `PrizeRaceNote` "Boosts and passes never count here". It is the honest twin of the week board's note, and StandingsService.writeBoard writes it. The reviewer gives the exact code; the scripter applies it in the next fix round.
      - **#3:** the label check covers filled rows and the player's own bed. The empty rows after RaceEmpty, and an unowned bed's days line, are "" by design.
      - **#4 is fixed by the Game Master:** the six static FacePicker portraits held the superseded face ids and now hold Config.Portraits' ids (ui/gm-d4-portrait-statics.luau). Nine other keyed images are blank by design, because scripts fill them.
      - **#5:** the computer-player closes the daily gift's satchel before step 4.
      - **#6:** before any play test, check that RenderStepped is above 0. If Studio is not drawing, front it with world/d4-93-front-studio.ps1. Only if that fails, ask Aiden to restore the window.
      - **#7:** the computer-player retries a short character_navigation once.
    - The scripter's decisions 1-9 go to the reviewer. Decision 1 means S5's opt-in can only be seen live: it is skipped in Studio because Roblox's modal blocks the harness.
20. **The step 5 review (report 114) says NEEDS FIXES: 3 MEDIUM, 2 LOW, no CRITICAL or HIGH.** All five go to the scripter in one fix round with the reviewer's exact code (report 115). Each is then proven in a play session with the review's own checks.
    - **#1:** FairLife keeps each NPC's painted pieces current with DescendantAdded/Removing. A costume hat swapped in while the server runs fades with its wearer, so it no longer floats at the Halloween edges.
    - **#2:** the Season page is honest at both edges of the season.
      - An evening that is not today gets its day ("Fri 5:07 PM").
      - The WeekCard hides from the finale on.
      - Evenings hides when no evening is left.
    - **#3:** GoalBackPrize shows only while the Prize really grows tomorrow, never on the finale's day.
    - **#4:** decision 19's `PrizeRaceNote` on the Prize board's Sub line.
    - **#5:** the ripe beacon's endless bob is cancelled with its beacon.
    - **The review confirms:**
      - review 110's four fixes are byte for byte;
      - the season's edges are safe: join, the opening in a running server, Halloween's start and end, the finale and after endsAt;
      - no countdown beside a Robux price;
      - S5 is gentle;
      - 12 new connections, all bound once, and cheap per-frame and per-second work;
      - the scripter's decisions 1-9 are accepted.
    - **In the same play session** the scripter reads ContentProvider:PreloadAsync for the 37 Drop 4 portrait ids on the Client (decision 13). The Game Master then adds them to content/assets.json.
21. **Fix round 1 (report 115) goes to a focused re-review (report 116).**
    - The Game Master's check: Studio holds 47 scripts, djb2 sum 99,762,537,132, and the six changed rows equal the report. The mirror was written from the scripter's copy (47 of 47). mirror-gate PASSED with 0 findings (gate-d4-fix1.json).
    - Every fix was proven in play with the review's own checks:
      - #1: the costume hat fades with the host on all 36 mid-fade frames;
      - #2: "Fri 12:07 PM" before the opening; the WeekCard hidden at the finale; Evenings hidden after endsAt;
      - #3: the finale-day come-back reads the gift line, not GoalBackPrize;
      - #4: the Prize board's Sub reads "Boosts and passes never count here" and fits;
      - #5: a cancelled bob. The scripter also showed that Destroy alone leaves the tween running, so the fix is needed.
    - **All 37 Drop 4 portrait ids preload with Success on the Client** when passed as ImageLabels. They are now in content/assets.json (172 verified).
    - Method note, for luau-notes: PreloadAsync on bare "rbxassetid://" strings returns Failure for every image, shipped ones included. Pass ImageLabel instances.
22. **The code review passes (report 116: VERDICT PASS, 0 issues).**
    - All 11 of review 114's blocks landed verbatim, and nothing else moved.
    - The surroundings hold, and Studio equals the mirror: 47 scripts, djb2 sum 99,762,537,132.
    - The release candidate's code is the mirror at 1408c4c.
    - Next, in order:
      1. the ui-designer finisher (step 4b, report 117), Edit only;
      2. the re-run drills in play (D1, D4/D5, D7, D9, D11), by luau-scripter, which wrote the DevHooks;
      3. roblox-playtester 8/8;
      4. the walkthrough and blind play (computer-player);
      5. fresh eyes;
      6. the before/after board;
      7. the preflight.
    - Any code change after this point goes back through review.
23. **The finisher's pass is accepted (report 117).**
    - It changed 25 world-GUI elements: the six bed signs re-laid with the owner line back at 76 and the medal line at 44, and the arch's corner renamed `Corner`.
    - Nothing under StarterGui changed (all six ScreenGuis hash-identical), and no script was written.
    - Screen UI passes at 844x390, 812x375, 667x375 and 1920x1080, with 14 px text and 44 px targets. No TextBox, no gambling look.
    - The six captures were looked at: the signs, the boards with "1. 36,260 lbs · SunnyGrower" rows, and the arch.
    - **#3 is decided: keep 76.** A typical name shows whole. A long one (about 13 or more letters) shows the whole name and its 's, with "Prize Pumpkin" cut. At 56 every name fits, but the words would sit below 14 px from the walk.
    - **#1 LOW** (buglist #60): the stall's "Until …" clips for a few time zones outside the ad countries, and only on 812- and 667-wide phones.
    - **#2 LOW** (buglist #61): the planting banner's finale date clips in es/fr/pt on 667x375.
    - Both are one-line client changes. They go into a fix round if one happens before the release, else build 2:
      - #1: a TextFits fallback to the day-only "Until Sat", rather than the 24-hour clock the finisher offered, because the audience reads 12-hour times;
      - #2: FINALE_DATE_FORMAT "D MMM".
    - **#4 LOW** (buglist #62): the boards' notes are fine print on a phone; the Season tab says the same at 15 px. The next board touch takes Sub to 32.
24. **The structural test passes 8 of 8 (report 119: VERDICT PASS, 1 LOW).**
    - Studio equals the mirror at 1408c4c.
    - Six play sessions, at the three dev clocks and the running-server transitions, each booted clean: only the Memory-mode line.
    - The tends gave 200, +50 and +220 on an account that owns every pass.
    - The finale recorded once and is idempotent across rejoins.
    - Trail: 12 of 12 routes by the gate, worst ratio 0.933.
    - The weigh-in cone is clear.
    - Under the Test 7 load: server Heartbeat 0.25 ms at most, client emitters 24/s, PointLights 19, Map 824/835.
    - 37 of 37 portraits preload.
    - **#1 LOW** (the UI Brief named the marker caption one level off) is corrected in the UI Brief row: `HudGui.RoundMarker.Caption.Face.CaptionLabel`. The computer-player gets that path.
    - Two doc drifts are noted, with no gap in the game: the Connection Point text puts FestivalPath at z −53 with a 3-stud overlap, where it is built at −51.5 and meets FieldPath edge to edge at z −58. Also, before the opening the planner smooths over the ring's end (decision 18 #2).
    - The rest is "not covered by design" and goes to the computer-player: clicks, touch, walking the Trail, the Treats rule at runtime, the countdown text after a first result.
25. **The walkthrough passes (report 122: Level completed yes; `PrizeTendDays` 2 and `PrizeLbs` 470 after step 11's real E press; 0 deaths, no game error).**
    - Real clicks and keys worked: plant, water and weigh; the stall; the Treats rule; the Season tab.
    - The event chip came back in the frame the camera returned. The banner showed in 0.05 s, and the countdown caption ticks on one line.
    - Three findings:
      - **#1 MEDIUM:** the Prize goal's Trail from Patch1 runs into Patch2's gate and through its side fence and Patch3's front fence line before it re-plans. PathfindingService's long coarse legs cut thin fences and the 1.4-stud gaps between each gate's posts and its LanternPost_01. A new player would follow it 30-40 studs off the route at the moment the Prize goal appears. Test 4's "Success within 110%" cannot see it, because a shortcut is shorter.
        - **The world-builder fixes it world-side**, with no code change: invisible colliders where the navmesh misreads the patch fences and post gaps, only where no player body fits today.
        - **Proof:** a swept-body segment test of every Trail route the game draws, from each patch's ArrivalPoint, gate front and five PromptAnchors to its Prize bed, the stall's CustomerMark and the Podium ViewMark. 0 legs may cross a solid.
      - **#2 LOW:** Fairgoer4's two colliding torsos let a character climb him on the North Walk's centre line. In the same run he gets non-colliding torsos and moves off the centre line (the audit's D4 also has him hiding the Records Board).
      - **#3 LOW** (buglist #63): the Prize bubble stays under an open satchel beside a bed. It is a code item for the next client touch.
    - **Blind play follows the fix.**
    - **#6:** decided under Q2.
    - The luau-notes candidates (TextWrapped turns TextScaled off; a rotated Adornee turns a billboard's world offset; a child named like a property is shadowed; the scrollbar-inset loop; a UIScale does not scale UITextSizeConstraint) wait for the next notes pass.
26. **The Trail fences are accepted (report 125, world-builder: three invisible blockers; 0 centre-line crossings on the 126 required routes, 45 before).**
    - Built: `FairPaths.TrailFence_North` and `TrailFence_South` (one union each, 130 x 10 x 5.5: the gate ends and a 2-stud slab behind each front fence), and `FestivalField.TrailFence_PrizeBoardPost` (3 x 10 x 3 round the PrizeRaceBoard's south post, a D4 unit). All anchored and collidable, CanQuery and CanTouch off, invisible, no tag.
    - Fairgoer4 stands at (-12.5, -45.5), off the walk's centre line, and his torsos no longer collide.
    - Why it works: PathfindingService registers no obstacle under about 3 studs across. A 1-stud fence plus a 2-stud slab is a wall it sees.
    - The builder's numbers, before and after, in the open dressing:
      - legs touched by a 1-wide body: 134, then 21 (field grazes only);
      - the walkthrough route's longest leg: 47.9 studs, then 4.0;
      - Test 4's worst ratio: 0.933, then 0.918.
      - Gates, walks and standing spots keep their width.
    - **The Game Master's check** (Edit, read-only):
      - Part counts: Map 827, FairPaths 34/35, FestivalField 55/75, Hub 199/200, Patches 269/270.
      - The blockers and Fairgoer4 are as stated, and the six gate sweeps are clear.
      - 24 routes of my own (each patch's ArrivalPoint and Slot1, to the stall and to a test point at (90, -52)) all succeed; 22 have no crossing.
      - The two crossings are a 53-stud leg from Patch6 to my test point, through the thin countryside fence `Countryside.Near.FieldFences.Field_FairEdgeFence_North` (x 67.75, z -35..-6). That point is not a goal the Trail draws. Patch6's real route to Bed6 runs beside the fence at x 63-66, with 83 waypoints and a longest leg of 4.0, and never crosses it.
    - **Budget:** Map 827 before the opening and 838 in the Halloween dressing (824 and 835 before), against the 880 cap.
    - **Issues:**
      - #1 LOW, the planner grazes posts: no action.
      - #2 LOW, the other five NPC rigs' torsos still collide: buglist #64, for Drop 5's world fixes.
      - #3: none.
      - #4: blind play walks it.
      - #5: `world/d4-drop4-inventory.json` is refreshed by the world-builder after fresh eyes and before the release commit, so it records the released world.
    - **Blind play is next,** at DevSeasonClock 1792771500 (Fri 23 Oct 16:05 UTC, two and a half minutes before the first evening).
27. **Blind play (report 127; the Game Master's read-out in `reports/v2/127-blind-play-drop4-gm-readout.md`): Drop 3's gates PASS, the season's HUD rule PASS, the Prize Pumpkin not reached.**
    - **What passed:**
      - TutorialStep 6 and PumpkinsSold 2 by 529 s. Plant, water, weigh, the stall, buying and planting again were each found through the world.
      - The event chip first showed 3.5 s after the first weigh-in. No season element reached the HUD before it.
    - **What did not:** PrizeTendDays stayed 0.
      - The Trail's target was the player's own bed (Bed1) from the Season page's Show me (493 s) to 752 s.
      - The player left the North Walk with one 50-stud straight move to (119, -39), past the route's turn into the field's gate, and stood there for 116 s with the route behind its camera. That move is the agent's transport, not a real player's walk.
      - With an empty bag, it then read "Plant your Prize Pumpkin" as needing a seed and went back to the stall.
      - The second weigh-in is exactly when most new players' bags are empty, so the words have to say the Prize Pumpkin needs no seed.
    - **Fix round 2 (luau-scripter, report 128), then a focused re-review (129):**
      - **Copy rows** (keys unchanged; each must fit its place at 844x390 and 667x375 at 14 px):
        - `GoalPrizePlant` "Plant your free Prize Pumpkin";
        - `PrizeNone` "Plant it free at the Prize Pumpkin Field";
        - `HostSeasonIntro` "It's Prize Pumpkin season! Plant a free one at the Prize Pumpkin Field."
      - **The stall's silent E (report 127 #1, MEDIUM, not HIGH).**
        - The problem: `Hub.SeedStall.Counter.ShopPrompt` is always enabled with a 15-stud reach and no prompt UI. The bubble's stall mode shows only within `Stall.OpenStuds` (10) of the CustomerMark, so from 10 to 15 studs E opens the shop with nothing on screen.
        - Why MEDIUM: touch players can tap the stall or its keeper, and the Trail ends 8 studs from the mark, where the stall opens by itself on the first visit.
        - The fix: Client.ActionBubble enables the ShopPrompt only while its focus is the stall, as it does the slot prompts, and `Stall.OpenStuds` becomes 12.
        - The first-visit auto-open (`Stall.openOnce`, TutorialStep 3) and the world taps are unchanged.
    - **Then blind play runs again on the fixed build.**
    - **Logged, not fixed now** (pre-existing or cosmetic):
      - buglist #65: the "Seed stall" bubble on an empty plot gives no visible answer when the camera already faces the trail;
      - #66: on the North Walk, the camera pulls in behind the hub's corner lantern posts, bunting poles and Fairgoer4;
      - #67: from the countryside east of the field, both race boards show bare white backs.
    - **Not logged:**
      - #5 (no rank after a weigh-in) and #6 (+10 coins) are unverified: the session's 11-minute tool hang covered the weigh-off results.
      - #2's "empty field" is the countryside past the walk's end, not the Prize Pumpkin Field.
28. **Fix round 2 passes its focused re-review (report 128, scripter; report 129, luau-reviewer: VERDICT PASS, 0 issues).**
    - **The release candidate's code is now the mirror at 420b66a:** 47 scripts, djb2 sum 104,234,199,349. Only Config.Content (three copy rows), Config.Balance (`Stall.OpenStuds` 12) and Client.ActionBubble changed from 1408c4c. Mirror-gate PASS with 0 findings (gate-d4-fix2.json).
    - **The scripter's addition, accepted:** mode Stall also needs the character inside the ShopPrompt's own reach. That is the engine's rule, measured in play: the HumanoidRootPart within MaxActivationDistance (15) of the Counter's centre, in 3D. Without it, a strip east of the mark would show the bubble where E does nothing. The bubble and E now agree at every spot tested. A jump's apex blinks the bubble only near the reach's edge, where E would not reach either, as the slot bubbles already do.
    - **The words:** GoalPrizePlant shows on two lines on phones, as the old row did (14-16 px, never clipped). The handoff's rule is one or two lines at 14-17 px, so the row stays as decision 27 wrote it.
    - **Buglist:** #68 and #69 move to FIXED.
    - **Next:** blind play run 2 (report 130) on the same opening-day clock, then fresh eyes (131-132).
29. **Blind play passes on run 2 (report 130; the Game Master's read-out in `reports/v2/130-blind-play-drop4-run2-gm-readout.md`).**
    - **All three lines pass:**
      - Drop 3's gates (TutorialStep 6, PumpkinsSold 2, each step found through the world);
      - **PrizeTendDays 1 and PrizeLbs 200 at 1,540.8 s**, reached by the chip "Plant your free Prize Pumpkin" and the Trail, following every turn of the Trail into the field;
      - no season element on the HUD before the first weigh-in.
    - With decision 27's words, the player went from the second weigh-in to the field with no detour.
    - **The one difference from run 1:** the player was told to move like a thumb, in hops of 20 studs or less, aimed at the farthest point it could see. It was not told anything about the game.
    - **Fix round 3 (luau-scripter, report 131; focused re-review, 132): two MEDIUM improvements that blind play showed.**
      - **#70, your Prize Pumpkin out of view.**
        - The Trail reaches each bed's TendAnchor across the bed's soil from the FieldPath side. For Bed1 that is the bed's south edge (116, 2.5, -142); the pumpkin grows at the bed's centre (116, -129).
        - So a player who follows the Trail plants, and later tends, facing away from the pumpkin. In run 2 the camera hung over it: viewport point (1970, 1597) on a 1153-tall view. The banner showed, but the sprout's pop (signature moment 1) happened behind the camera.
        - **The fix:**
          - On the local player's PrizeTended (the planting and each tend), when the Prize model is more than `Trail.FaceMinDegrees` off the camera's flat look, the camera turns its yaw toward the pumpkin over `Trail.FaceSeconds`.
          - This is Client.Trail's Find-seeds face turn, generalized: Custom camera, pitch and zoom kept, about a vertical axis through the camera's focus.
          - The turn belongs to the plant and tend moment itself, so it must run while the PrizeBanner holds the moment lock. Trail's own stepFace stops whenever a moment runs, so the shared code needs its own rule for this case. It never runs during any other moment (the weigh-in).
      - **#71, the stall's north end.**
        - Both blind runs stopped first at the stall's north end, where the big seed-bag sign faces the North Walk: (-40.1, -12.1) and (-43.3, -12.0). Those spots are 13.1 and 14.6 studs flat from the CustomerMark, but 12.3 and 12.9 (3D) from the Counter, inside the prompt's 15-stud reach.
        - **The fix:** `Stall.OpenStuds` 12 → 15. The reach check of fix round 2 still bounds the zone at 15 studs (3D) from the Counter.
        - **The proof:** both spots show the bubble, E opens the stall there, and the first-visit auto-open fires there. East of the mark and behind the stall stay bounded by the reach, and the North Walk shows nothing.
    - **Logged LOW:**
      - #72: the bed's north half shows no bubble; the TendAnchor is on the south edge with the 12-stud prompt range;
      - #73: the daily-gift page opens by itself right as the second seed is planted;
      - #66 gains two places: the stall's frame at its porch, and the field arch's post at (91.8, -58.5).
    - **Not logged:**
      - the +10 coins at a weigh-off (its entry thanks, by design since Drop 2; the round result fell in a tool hang);
      - the evenings listed in local clock times (right live; the dev clock made them look odd).
    - **Fresh eyes follows fix round 3 (reports 133-134).** Its frames 10 (the stall) and 18 (the planting banner) show both fixes as a newcomer sees them.
30. **Fix round 3 passes its focused re-review (report 131, scripter; report 132, luau-reviewer: VERDICT PASS, 0 issues).**
    - **The release candidate's code is now the mirror at 98cc3af:** 47 scripts, djb2 sum 103,833,270,786.
      - Changed from 420b66a: Config.Balance (`Trail.FaceAsideDegrees` 20, `Stall.OpenStuds` 15), Client.ClientState (`momentRunning(except)`), Client.Trail (the face turn generalized, `Trail.faceToward`) and Client.Season (the turn on every PrizeTended).
      - Mirror-gate PASS, 0 findings (gate-d4-fix3.json).
    - **The Prize turn, as built and accepted.**
      - **When it turns:** on every PrizeTended, when the giant is more than `Trail.FaceMinDegrees` (60) off the look measured from the camera's focus.
      - **How it turns:** the camera's yaw turns over `Trail.FaceSeconds` (0.4) and stops with the giant `Trail.FaceAsideDegrees` (20) off the screen centre, beside the avatar rather than behind it. Centred, 25 of 25 rays hit the avatar; at 20 degrees, 20 of 20 were clear.
      - **What stops it:** it runs under the PrizeBanner's own moment, and stops for any other moment (the weigh-in) or a non-Custom camera.
      - **Find seeds is unchanged.**
      - **The reviewer's check:** a pure-math replay of 16 cases found no NaN or inf, no overshoot and no turn away from the giant.
      - **Decision 29's test 2 stands:** a tend facing the giant head-on does not turn.
    - **The stall at OpenStuds 15:**
      - the north end, where both blind players stopped, and the south end now show the bubble and take E, bounded by the prompt's 15-stud reach;
      - the whole back of the stall is in the zone too, on the walkable West Yard;
      - the first-visit auto-open fires at the end the player reaches first;
      - the North Walk (z -41.5) is 26.7 studs past the zone's edge.
    - **Buglist:**
      - #70 and #71 move to FIXED.
      - The scripter's three LOW notes are logged:
        - #74: head-on tends while the sprout is shorter than the avatar (a design call);
        - #75: ProximityPromptService takes E only while a prompt is on screen, pre-existing for every bubble mode since Drop 1; the bubble's own button always works;
        - #76: after an extra tend, the "Tended today" bubble covers the giant's upper right.
    - **Next:** fresh eyes (reports 133-134) on this build. Its frames 10 and 18 show both fixes.
31. **Fresh eyes on the fixed build (frames: report 133 and `reports/v2/fresh-eyes-d4/`; judge: report 134): the judge's verdict is FAIL. Triaged against the drop's own pass line ("the main loop and the next goal are never unclear, and the season is explained by the frames"), the season part passes and the rest is mostly carried from earlier drops.**
    - **The season is explained (G).**
      - From the frames alone, the judge stated that the Prize Pumpkin is free, planted in a named bed in the Prize Pumpkin Field, and tended once a day. It added that the pumpkin is ranked on a public board and weighed at the Grand Weigh-Off on Sat 28 Nov at 1:00 PM, with Bronze at 2,500 lbs.
      - The only "can't tell" answers were what tending looks like (no tend moment is framed) and what a missed day costs.
    - **The main loop:** "plant, water, weigh (01-05) is completely clear".
      - A's items are the timed weigh-off: how a pumpkin gets in, what it pays, the coins that arrive with no reason shown, and the unlabeled five-pip marker. Those are the HUD clarity items carried since Drop 2, which the Drop 3 board put first among Aiden's calls (buglist #34-#37 and their notes).
    - **The next goal:** the chip always names one ("mostly no").
      - The listed cases are capture artifacts:
        - the ribbon banner of the 107-lb weigh-in fell between captures, and blind run 1 saw it ("New Ribbon! 100 LBS +100 COINS");
        - frame 18 caught the chip 0.9 s after the planting, before its re-pick;
        - the 15-minute "New plot" stretch is the capture route walking to its next frame, while the Trail pointed at Slot 2's price sign.
      - One case is carried: the stage sign's weight against the ribbon target.
    - **Crowding:**
      - Carried: the bubble over the weight and RIPE tags (#18), the speech clipped by the screen edge and the purse (#22, #33), and the top rows' density.
      - New in Drop 4:
        - the event chip adds one more item at the top (it steps aside in moments, by design);
        - the host's two lines stack at the season intro (frame 16): buglist #78 LOW.
    - **Emptiness (new in Drop 4):** in a one-player server the Prize Pumpkin Field is six named beds with one pumpkin (frames 18 and 24). This is a feature, not a bug, so it goes to `next_planned` for build 2 or Drop 5: the fair's growers (Mabel, Theo, Fern) keep giants in the unclaimed beds, or each free bed shows a "Free bed" sign the way the patches show "Waiting for a grower". With 0 visits today, most early servers will be solo.
    - **Lantern Night reads as daylight (frame 24):** ClockTime 16.5 and a 0.2 tint are by design, since the Minimal label allows no darkness. Buglist #79 LOW: a warmer, deeper dusk grade at Lantern Night that stays light. It matters because this is the ad's frame.
    - **Logged:** #80 LOW, the chip shows "Plant your free Prize Pumpkin" for up to about a second after the planting.
    - **The 16+ question (H):** "Some would, as a two-minute daily check-in. Few would play long sessions for weeks."
      - What brings them back: the dated daily tend, the public board, the weekly varieties.
      - What sends them away: no skill, rivals that look like computer characters, and a long wait between tends.
      - Drop 5's skill games and personal bests answer the first and the last. That goes into the board as Drop 5's reason.
    - **No release blocker from fresh eyes.** The board presents the verdict as it is, with this triage. Buglist #77 (fix round 4) is the open release item.
32. **Fix round 4 passes its focused re-review (report 135, scripter; report 136, luau-reviewer: VERDICT PASS, 0 issues). Buglist #77 HIGH is fixed.**
    - **The defect, measured on the old build:**
      - an open lantern-face picker out of its bed's range re-ran its close every frame (90 UiClose calls in 2 s at 45 fps, heard as a buzz) and never hid;
      - its CloseButton could not win while out of range;
      - it hid only when the player walked back.
    - **The fix:** a pending-close latch in `Season.closeFaces`, cleared only by the hide whose token still matches or by `openFaces`. The same latch went on Stall.close, Satchel.close and Notify.closeNotice, whose X re-ran the close on a quick double press (2 UiClose on the old build, 1 now).
    - **The reviewer's proof:**
      - a latch can never stick, because only an open can void a hide and every open clears the latch;
      - no open is blocked;
      - `closePanel` runs exactly once per real close;
      - every caller is still served.
    - **The release candidate's code is now the mirror at 913f539:** 47 scripts, djb2 sum 103,880,150,313; mirror-gate PASS, 0 findings (gate-d4-fix4.json).
    - **New: buglist #81 MEDIUM.** On desktop, Roblox's chat window covers the face picker's X at the top left. It is a StarterGui layout change with no code, so it goes to the ui-designer (report 137): move `SeasonGui.FacePicker` clear of the chat area.
    - **World check (Edit, read-only):** a fresh inventory (4,190 entries) against `world/d4-drop4-inventory.json` differs only by:
      - report 125's three Trail guards and Fairgoer4's move;
      - report 117's rename of the arch sign's `UICorner` to `Corner`.
      The release copy of the inventory is taken in the preflight, once ServerStorage no longer holds the test helpers.
33. **The face picker moves clear of the desktop chat (report 137, ui-designer). Buglist #81 is fixed.**
    - **The change:** `StarterGui.SeasonGui.FacePicker` AnchorPoint (0, 0) → (0, 1), Position {0.019,0},{0.1867,0} → {0.019,0},{0.9639,0}. That puts it at the bottom left, on the Satchel's and Stall's baseline. Nothing else changed: a 1,875-line property dump of the six ScreenGuis differs in that one line, and no script reads the position.
    - **Desktop:** proven with the chat enabled. The X and all six faces take real clicks, and the panel clears the chat at every desktop height of 556 px or more.
    - **Phones:** the targets are unchanged (faces 65 px or more, the X 44 px), and the panel is now 32-44 px clear of the HUD row (5.7-9.4 before).
    - **The pumpkin** stays visible beside the picker.
    - **The Game Master's check (Edit):** the two values as reported, the 47 scripts unchanged (djb2 sum 103,880,150,313).
    - **Logged LOW for later (desktop only):** #82, the EventChip inside the chat window (a Hud layout change, code); #83, the PrizeBanner and ContestCard slot under the chat's input bar.
