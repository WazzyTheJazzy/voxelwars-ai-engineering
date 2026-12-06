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
  - About 3 min (after the second weigh-in): the season intro. The host at the gate says "It's Prize Pumpkin season!", the chip says "Plant your Prize Pumpkin", and a trail leads to the field.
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
  - HostSeasonIntro "It's Prize Pumpkin season! Plant yours at the Prize Pumpkin Field.";
  - HostGoldenHour "Golden Hour! More Golden pumpkins for a while.";
  - HostFirstFrost "First Frost! More Frosted pumpkins for a while.";
  - HostHarvestMoon "The Harvest Moon is up! More Moonlit pumpkins for a while.";
  - HostLanternNight "Lantern Night! More Jack-o'-Lanterns for a while.";
  - KeeperNewVariety "New this week: {crop}!".
- **`Copy`** (keys; the designer may change words, never keys):
  - Goals: GoalPrizePlant "Plant your Prize Pumpkin", GoalPrizeTend "Tend your Prize Pumpkin", DonePrizePlant "Prize Pumpkin planted!", DonePrizeTend "+{lbs} lbs for your Prize Pumpkin!", GoalBackPrize "Your Prize Pumpkin grows again tomorrow".
  - Bubble: ButtonPrizePlant "Plant", ButtonTend "Tend", ButtonTended "Tended today", TendNext "Next tend in {time}", TendCount "{n} of 4 today", ButtonFace "Lantern face", FaceTitle "Pick a lantern face".
  - Banner: PrizeBannerPlanted "Your Prize Pumpkin!", PrizeBannerPlantedDetail "Tend it once a day · Grand Weigh-Off {date}", PrizeBannerTend "Day {n} · {lbs} lbs", PrizeBannerMedal "{medal} medal reached!".
  - Countdowns and evenings: MarkerCountdown "Weigh-off in {time}", MarkerNow "Weigh-off now!", EventLeft "{event} · {time} left", EventSoon "{event} in {time}", EventLook "More {look} pumpkins".
  - Stall: StallNew "New this week", StallUntil "Until {date}".
  - Season tab:
    - TabSeason "Season", SeasonTitle "Prize Pumpkin Season", SeasonFinale "Grand Weigh-Off · {date}", SeasonDaysLeft "{n} days to go", SeasonClosed "The Grand Weigh-Off is done";
    - PrizeWeight "{lbs} lbs", PrizeDays "Tended {n} days", PrizeReady "Ready to tend", PrizeShowMe "Show me", PrizeNone "Plant it at the Prize Pumpkin Field", PrizeWaiting "It waits for you when a patch is free";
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
| Marker countdown | `HudGui.RoundMarker.Caption.CaptionLabel` | Re-laid to hold "Weigh-off in 10:00" on one line at 14 px at both phone sizes |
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