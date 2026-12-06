# Retention and revenue research — what we take, what we refuse

Written 2026-10-26 from five papers Aiden named plus two outside sources. Numbers are from the
papers' own text unless marked *(abstract only)* or *(secondhand)*. Read before the architect
writes a blueprint; the "Rules" section is meant to be pasted into architect prompts.

## Sources

| # | Paper | Read | One-line result |
|---|---|---|---|
| 1 | Ascarza, Netzer, Runge (IJRM 2025), *Personalized Game Design for Improved User Retention and Monetization in Freemium Games* | full PDF | RCT on 300k+ players: an easier game cut per-round purchases but raised retention and long-run spend. |
| 2 | Park, Cha, Kwak, Chen (WWW '17), arXiv 1702.08005, *Achievement and Friends* | abstract | 51k players: achievement drives retention early to late; social ties dominate at max level. |
| 3 | Drachen et al. (AIIDE '16), arXiv 1607.03202, *Rapid Prediction of Player Retention in F2P Mobile Games* | abstract | First session, day and week behaviour predict short-term retention with simple rules. |
| 4 | Chen et al. (CHI '26), arXiv 2603.16136, *Change is Hard* | abstract | Players keep their habits across games with opposite incentives. |
| 5 | Lee, Imteyaz, Savage (2025), arXiv 2504.10714, *Playing to Pay* (Korean mobile) | full PDF | Top-40 audit: daily login in 95% of games, gacha in 92.5%, battle pass 78%. Raises ethics flags. |
| 6 | Hamari (2015, IJIM), 2,791-player survey; Hamari and Keronen (2017) meta-analysis | search summaries | Enjoyment raises playing time but lowers willingness to buy; peer attitude and satisfaction with virtual goods drive buying. |
| 7 | Top Eleven churn study (Tampere PlayLab, ~2M players) | search summary | Day-1 behaviour predicts churn; over 70% of new players play one day only. |

Not found: the researchgate link returned 403, so paper 5 was read from arXiv (same title).
No usable official Roblox retention guidance turned up in search (only spam mirrors); check
Creator Hub docs directly before quoting Roblox numbers.

## What the evidence says

1. **Retention is the revenue lever; progress is the retention lever.** In paper 1 only 47.5%
   of players returned on day 1 and 9% on day 28. Of players who churned in the first 28 days,
   over 99% never paid; of those who stayed, 4.1% paid. Players who progressed a lot one day
   were likelier to return the next, and a failed level made players 14% likelier to quit for
   10+ minutes.
2. **Making early play easier paid for itself.** Lowering difficulty for at-risk players reduced
   spend in that round, but raised engagement, retention and later purchases: about +$0.07 to
   +$0.08 per user in 30 days, 79-82% of it from purchases, 18-21% from ads. Effects were
   strongest for players near a gate or frustrated, and for past spenders (more than double the
   average uplift). Counter-intuitive and the single most useful finding here.
3. **Early signals are enough to act on.** Papers 3 and 7: the first session and first day
   predict who will leave. Most losses are in day 1, so the first two minutes carry the game.
4. **Retention levers change by stage.** Paper 2: goals and achievements early, social ties
   late. A game with one lever has a cliff where it runs out.
5. **Enjoyment and spending pull in different directions.** Paper 6: players who enjoy the game
   play more but are *less* willing to pay; payment is driven by what the item means to them
   and their peers. So sell identity, status and convenience around the fun, never the fun itself.
6. **Loss aversion works, and it is the ethical line.** Paper 5: daily-login streaks, time
   gates, first-purchase bonuses (an extra 13% on later buys vs a bigger first-time bonus) and
   competitive pressure are everywhere in Korean top-40 games. The authors flag opaque odds,
   exploiting competition and weak protection of vulnerable players.
7. **Habits travel.** Paper 4: players behave the same across games, so design for the
   audience's existing habit (short sessions, mobile, social sharing) instead of retraining it.

## Rules for our games (paste into architect and scripter prompts)

Adopt:
- **R1 First-minute win.** The first goal is reachable in under 60 seconds with no text wall;
  one visible progress bar from second one. (Evidence 1, 3.)
- **R2 Rubber-band the early game.** Config-driven dynamic difficulty: after N failures or a
  stall near a gate, quietly raise drop rates, shorten the gap, or add a grace bonus; reset
  when the player recovers. All knobs live in `Balance`. Never announced as a rescue offer.
  (Evidence 2.)
- **R3 Gate-adjacent generosity.** The point where players are about to quit is where we give
  something free, then sell the *next* convenience. Spenders respond most; do not hide
  generosity from them. (Evidence 2.)
- **R4 Staged retention ladder.** Minutes 0-5 progress bar; day 1 first unlock plus a return
  reason; week 1 collection or mastery goals; later social (friends' boards, co-op goals,
  shared events). Write the ladder into the blueprint's retention design. (Evidence 4.)
- **R5 Return hooks without punishment.** Daily reward that *accumulates* and never zeroes on a
  missed day (a "bank" that caps, not a streak that breaks). Gets habit without loss-aversion
  harm. (Evidence 6, kid-safety.)
- **R6 Sell around the fun.** Passes and products: cosmetics, identity, convenience,
  doubling/auto-features, and slots for gear. Never a pay-to-unfreeze on the core loop.
  (Evidence 5.)
- **R7 Telemetry that matches the papers.** Log with `AnalyticsService`: session 1 length,
  time-to-first-goal, D1/D7 returns, fail streaks, first-purchase day, funnel steps. Dashboards
  decide R2 thresholds; the first live week is for tuning, not guessing. (Evidence 3, 7.)
- **R8 Fair, readable pricing.** Show exactly what a purchase gives; the 13%-style extra-value
  bundle is fine, a hidden-odds box is not.

Allowed from 2026-10-26 (Aiden's decision: games stay below the 250 CCU discovery threshold, so
the pre-scale phase is for testing the full monetization stack). Roblox-enforced guardrails
stay on regardless of traffic:
- Gacha, loot boxes, paid random items (92.5% prevalence in paper 5): allowed. Must publish
  odds in the UI, check `PolicyService:GetPolicyInfoForPlayerAsync` (`ArePaidRandomItemsRestricted`)
  per player and fail closed, grant only in `ProcessReceipt`, idempotent ledger. Pricing is
  still Aiden's `pricing` gate.
- Pay-for-advantage competition (62.5% of Korean games): allowed. Keep matchmaking or
  separate boards so a free player is not the only target; every price is a Balance row.
- Streak-loss pressure, countdown offers: allowed. Still no shame mechanics or fake scarcity
  (timers must be real server timers).
- Free-form player text: allowed only through `TextChatService` or `TextService:FilterStringAsync`
  per recipient; never display unfiltered text. Nothing stores or forwards raw text.
- Consequence to decide before any public release: the content-label questionnaire and the
  16+ audience gate. Random paid items, chat and PvP spending raise the label above Minimal and
  the audience stays 16+. `waiting_on_aiden` gate `questionnaire` covers it.
- Low CCU does not hide a game: anyone with the link can play, and Roblox moderation applies
  from the first visit.

## How this changes the current design (HYPE DROP)

Not yet applied; for the architect's revision 3 and Aiden's say on gates.
- R1: confirm walkthrough step 1 earns the first Cheers/Headline Drop inside 60 s.
- R2: add a `Balance.Assist` table (fail streak, grace window, drop-quality bonus) and a
  server-side tracker keyed on the player's streak of missed drops.
- R5: check the daily reward is a capped bank; the spec currently has no stated rule.
- R7: add the telemetry list above to the scripter task; not previously specified.
- Pricing, passes and any spending stay Aiden's `pricing` gate.

Next steps worth a session: have the architect add an "Evidence-based retention" section to the
blueprint template, and read the Roblox Creator Hub analytics docs for real benchmarks.
