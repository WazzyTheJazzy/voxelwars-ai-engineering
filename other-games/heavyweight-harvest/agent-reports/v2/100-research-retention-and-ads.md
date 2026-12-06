# Memo: Giant Pumpkin Weigh-Off fall drop and ad launch
Sources read 14 Oct 2026. "Unconfirmed" means I could not verify it in a primary source.

## 0. The audience gate (most important)

**(a) Highly engaged players (HEPs)**
- **Criteria:** Roblox publishes no numeric minimums. An HEP has to meet requirements on three things:
  - account tenure;
  - playtime in your game;
  - platform spend: a purchase anywhere on Roblox in the last 60 days, plus time in your game in that period.

  The player doesn't need to spend in your own game (https://create.roblox.com/docs/en-us/production/publishing/kids-and-select).
- **Purchase amount:** a staff reply on 27 Jul 2026 didn't give one (https://devforum.roblox.com/t/experience-limited-to-ages-16-and-trusted-friends-despite-having-minimal-content-rating/4758340). The definition was loosened on 6 Jul 2026, with no details published (https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717).
- **Must they be 16+?** Only age-checked users count. During the trial, only age-checked 16+ users and the owner's Trusted Friends can play, and engagement from 16+ users speeds eligibility (https://create.roblox.com/docs/en-us/production/publishing/kids-and-select). Roblox doesn't say whether under-16 Trusted Friends count.
- **Threshold:** 250 HEPs within 60 days, cut from 500 on 19 Aug 2026 (https://devforum.roblox.com/t/highly-engaged-player-threshold-drops-to-250/4820164). Staying eligible needs 25 (https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717).
- **Other checks:** a safety review also applies (https://create.roblox.com/docs/en-us/production/publishing/kids-and-select). Once the game qualifies, access updates within 24 hours (https://devforum.roblox.com/t/alternate-publishing-requirements-for-roblox-kids-and-select/4630944).

**(b) Expedited review fee**
- **Amount:** the live docs say 50,000 Robux per game, for timed launches or off-platform campaigns. You pay it at Creator Hub > Audience > Reach (https://create.roblox.com/docs/production/publishing/publish-experiences-and-places).
- **Review time:** 48 hours. The clock restarts after any fix (https://create.roblox.com/docs/production/publishing/publish-experiences-and-places).
- **Refund:** you can request it after 90 days if the game is in good standing with 25 HEPs, or leave it in place to keep eligibility. It is forfeited if the game is permanently moderated (https://create.roblox.com/docs/production/publishing/publish-experiences-and-places).
- **Earlier price:** 100,000 Robux, per the 16 Jun 2026 announcement and a 26 Jul staff reply (https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717; https://devforum.roblox.com/t/experience-limited-to-ages-16-and-trusted-friends-despite-having-minimal-content-rating/4758340). I found no announcement of the cut, so check the amount on the Pay button.
- **Private games:** the review also works while the game is private (https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717).

**(c) Ads and the gate**
- **No under-16 reach before eligibility:** on 8 May 2026 a staff member said ads aren't served to users who aren't eligible for the game (https://devforum.roblox.com/t/ads-manager-updates-maximize-earnings-attribution-updates-new-tile-in-beta-other-updates/4623762).
- **Ad-acquired HEPs count:**
  - The Engagement objective (beta, for games not yet in Kids and Select) targets age-checked HEPs whose sessions count toward the threshold.
  - It costs more per play than Plays and never pauses itself.
  - Give it 3-5 days before judging it (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md; https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717).
- **Players from Plays campaigns:** Roblox doesn't say whether they count. My inference is that most won't be recent spenders.

**(d) Other routes**
- **Trusted Friends:** the owner's Trusted Friends can play at any age once the questionnaire is complete (27 May 2026: https://devforum.roblox.com/t/alternate-publishing-requirements-for-roblox-kids-and-select/4630944).
- **Parental approval:** parents can approve specific games outside their child's default account type (13 Apr 2026: https://about.roblox.com/newsroom/2026/04/introducing-roblox-kids-and-select-accounts). Whether this covers a game still in the 16+ trial is unconfirmed.
- **Creator track record:** I found no route based on it.

## Summary: five findings that matter most

1. **The audience gate (§0) comes first.** Apart from your Trusted Friends, under-16s can't play the game or see its ads until 250 HEPs have played within 60 days.
2. **Roblox rewards 28-day retention, and players who arrive through ads don't count toward ranking (§1).** Build the drop to bring players back on many days over 4+ weeks.
3. **Ads are simple, but their prices aren't published (§3).** There is one placement (Home + Search), auto-bidding, and cost per play (CPP), with no official minimum or typical CPP. Under-18s get no personalized ads, so audience, genre and gender filters skip them.
4. **Fall events that worked share a shape (§2):** 2-5 weeks, an event currency, short timed moments and a shared goal. Grow a Garden found weekly events hard to keep fresh.
5. **Policy limits FOMO (§4).** No untrue scarcity, no inaccurate or auto-restarting countdowns, and no pushy urgency aimed at minors. Paid random items need published odds and PolicyService fallbacks.

## 1. Retention in growing/simulator games

- **Ranking:**
  - Recommended for You moved from a 7-day to a 28-day view on 15 Jun 2026 (https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox).
  - The top signals are play-through, first-play bounce, play days per user (D1, D2-7, D8-28) and playtime. Co-play days and spend come next (https://create.roblox.com/docs/en-us/discovery.md).
  - Engagement from users acquired through ads is excluded (https://create.roblox.com/docs/en-us/discovery.md, updated 14 Oct 2026).
- **Grow a Garden** (released 26 Mar 2025) peaked near 21-22M concurrent users. Its cited hooks are rotating seed stock, weekly exclusives you can only claim online, and offline growth (https://en.wikipedia.org/wiki/Grow_a_Garden). Jandel credits weekly updates and crops that keep growing while players are away (GamesBeat, 7 Sep 2025: https://gamesbeat.com/janzen-madsen-interview/).
- **Strain:**
  - In Jul 2025, players called events rushed and short, and the studio added two event teams working in parallel (https://gameranx.com/updates/id/544164/article/roblox-grow-a-garden-team-apologies-to-players-and-promises-better-future-with-updates/).
  - On 12 Aug 2025, Jandel called weekly events too hard to keep fresh and announced a shift to depth: a fruit encyclopedia, 24-hour challenges and permanent cooking (https://www.nme.com/news/gaming-news/roblox-grow-a-garden-major-changes-coming-update-cooking-3884432).
- **Roblox guidance:**
  - Ship content every two weeks to a month, set limited-time goals that take most players weeks, and use season passes as a framework (https://create.roblox.com/docs/en-us/production/game-design/content-updates).
  - Appointment timers are unpopular (https://create.roblox.com/docs/en-us/production/monetization.md).
- **Numbers:** I found none for Grow a Garden or its peers.
  - GameAnalytics 2025 (SDK games), 19-24-minute sessions: D1 median 11.46% (top decile 18.20%), D7 1.61% (5.15%), D30 0.46% (1.44%). Top-decile return frequency rose from 4.5 to 6 sessions a day (https://www.gameanalytics.com/reports/2025-roblox-report).
  - Ads lifted D7-retained users by a median 10% across 21 campaigns (https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790).

## 2. Seasonal and Halloween events

- **Grow a Garden "Ghoul Garden"** (11-25 Oct 2025):
  - Players earned candy corn at a shared cauldron (with a bonus for the top contributor) and at a jack-o'-lantern that appeared for 10 minutes every 2 hours.
  - It also ran an hourly 15-minute market and an event egg with a 0.5% top pet.
  - Every event item was also sold for Robux; seeds cost 129-749 Robux (https://www.pockettactics.com/grow-a-garden-halloween).
- **Adopt Me Halloween 2025** (about 3 Oct to early Nov) came in weekly parts that added limited pets and minigames. Candy came from minigames and daily objectives (guide site, unconfirmed: https://www.rpgstash.com/blog/adopt-me-halloween-event-2025-guide).
- **Roblox Events** (https://create.roblox.com/docs/en-us/production/promotion/experience-events):
  - The best events run 7-30 days.
  - Notify Me sends an inbox alert, plus an optional push alert.
  - Trending Events needs 1,000+ RSVPs.
  - Off-Platform Featuring is free if you submit 7+ days ahead.
  - Update announcements are capped at 60 characters, once every 3 days.
- **What went badly:**
  - Garden Horizons (launched 22 Feb 2026) fell from about 1M to about 23K players in two weeks. Most of its team left, an untested update flooded the economy, and paid growth passes arrived early (guide site: https://allthings.how/garden-horizons-player-count-drop-what-happened-and-is-the-game-dead/).
  - A University of Sydney study (17 May 2026) found deceptive purchase design, including countdowns and limited-time offers, in 14 of 15 popular games (https://www.sydney.edu.au/news-opinion/news/2026/05/17/inside-the-pay-to-play-world-of-roblox-targeting-children-.html).

## 3. Roblox advertising, October 2026

- **Products:** sponsored ads appear on Home and in Search together (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md).
  - **Goals:** Plays; Earnings, for about 30,000 eligible games (https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790); and Engagement (§0).
  - **Audiences:** New, Recent (needs 10K+) and Lapsed (needs 20K+) (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md).
  - **Advanced Join Options:** send ad clicks to a chosen place, with launch data (https://devforum.roblox.com/t/advanced-join-options-in-ads-manager/4537351).
- **Billing:**
  - Robux converts to ad credits (13+, irreversible).
  - Cards are 18+, with a $1 hold and $5 charged at first submission.
  - Credits are billed daily (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md).
  - The rate of 1 credit = $1 is only community-reported (unconfirmed: https://devforum.roblox.com/t/how-to-boost-your-roblox-game/3906885).
- **Minimums:** you must buy at least 1 credit (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md). The setup minimum was 10 credits in May 2025 (https://devforum.roblox.com/t/more-ads-manager-upgrades/3659656). No current figure is published.
- **Bidding and costs:** auto-bid only; bid caps were removed in Feb 2026 (https://devforum.roblox.com/t/ads-manager-ui-targeting-enhancements/4333400). The metric is CPP, and no CPC or CPM option is documented. **No typical CPP is published.**
  - In Earnings campaigns, about two-thirds of games reinvesting up to 4% of earnings beat 100% ROAS (https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790).
  - Anecdote: one developer's test at 5 credits a day saw ~2.6-2.7% CTR, and CPP of 1.695 vs 0.044 credits depending on the thumbnail (https://devforum.roblox.com/t/need-advice-on-my-games-ad-performance-and-next-steps/4760265).
- **Targeting:** country, device, age group (13-17, 18-24, 25+), gender and genre (https://create.roblox.com/docs/cloud/guides/advertising). Under-18s get no personalized ads, and audience, genre and gender filters reach only adults who opted in (https://devforum.roblox.com/t/ads-manager-ui-targeting-enhancements/4333400).
- **Age rules:**
  - Ads to all ages have been allowed since 4 May 2026, but rewarded formats are barred for under-13s (https://devforum.roblox.com/t/new-advertising-policies-standards/4527365).
  - Sponsored tiles have reached users 13 and under since 2 Oct (https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790).
  - Rewards for joining through an ad are barred for under-13s (https://devforum.roblox.com/t/advanced-join-options-in-ads-manager/4537351).
- **Creative:**
  - Up to 25 thumbnails per campaign, shown at 16:9 (https://devforum.roblox.com/t/ads-manager-updates-maximize-earnings-attribution-updates-new-tile-in-beta-other-updates/4623762; https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md).
  - Thumbnails should ideally be 1920x1080 and under 3 MB; videos must be authentic. Rotating thumbnails averaged +8.5% qualified play-through (https://create.roblox.com/docs/en-us/production/publishing/thumbnails.md).
  - Games that aren't unique may get no spend (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md).
- **Review:** the docs say about 24 h for campaigns and 48 h for assets (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md). Roblox now says minutes (https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790).
- **Launch practice:**
  - Run a small daily budget for 3-7 days, then scale, with targeted and untargeted campaigns side by side (https://devforum.roblox.com/t/ads-manager-ui-targeting-enhancements/4333400).
  - Judge after 7-10 days, and don't pause in the first 24-48 hours (https://devforum.roblox.com/t/ads-manager-updates-maximize-earnings-attribution-updates-new-tile-in-beta-other-updates/4623762).
- **Measurement:**
  - Ads Manager reports plays, playtime, CPP and ROAS, with 30-day attribution (https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md).
  - Retention by acquisition source is available (https://devforum.roblox.com/t/analytics-view-retention-by-acquisition-source-and-select-your-benchmark-set/4010157), and launch data lets you build your own cohorts (https://devforum.roblox.com/t/advanced-join-options-in-ads-manager/4537351).
  - Anecdote: one developer's ad players averaged 5.4 minutes, vs 12 for organic players (https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790).

## 4. Policy for a Minimal, young-audience game

- **Urgency:** discounts must be genuine and fair. Don't make untrue claims that something is available only briefly, or use inaccurate or auto-restarting countdowns. Keep calls to action neutral for minors (https://create.roblox.com/docs/en-us/production/monetization.md).
- **Notifications:** personalized notifications go only to opted-in users 13+, at most one per day per experience. False time pressure is banned, and the game can't require notifications to play (https://create.roblox.com/docs/en-us/production/promotion/experience-notifications).
- **Paid random items:**
  - Anything random bought directly or indirectly with Robux counts, including luck boosts. Show all outcomes with % odds before purchase.
  - If ArePaidRandomItemsRestricted is true, offer a free path, a direct sale or a fixed order, or hide the item. Trading needs IsPaidItemTradingAllowed.
  - Free random rewards need no odds (https://create.roblox.com/docs/en-us/production/monetization/paid-random-items).
  - The policy doesn't mention seeds, so whether random looks on seeds bought with Robux count is unconfirmed. Treat them as covered.
  - Brazil bars under-18s from paid random items (Help Center, via search excerpt: https://en.help.roblox.com/hc/cs/articles/48706630819476-Brazil-Digital-ECA-Updates).
- **Daily rewards:** I found no specific rule.
- **Fear:**
  - The questionnaire's Mild examples are creepy-looking NPCs, jump scares, ominous music and suspense; Moderate is gore. Frequency is either Occasional or Repeated (https://create.roblox.com/docs/en-us/production/promotion/content-maturity.md).
  - ESRB (Aug 2025) and the Help Center (via search excerpt) put occasional mild fear in Minimal (https://www.esrb.org/blog/what-parents-need-to-know-about-roblox-2/). The creator docs list fear only from Mild up, so the sources conflict (unconfirmed).
  - Mild games still reach Kids and Select (https://create.roblox.com/docs/en-us/production/publishing/kids-and-select).
  - No guidance mentions jack-o'-lanterns, friendly ghosts or costumes. My inference: cute décor shouldn't count as fear, but answer the questionnaire for the scariest content in the game.

## Open questions

1. The playtime and purchase minimums for an HEP.
2. Whether under-16 Trusted Friends or players from Plays campaigns count toward the 250.
3. Which expedited review fee is current.
4. Whether parental approval covers games still in the 16+ trial.
5. Typical CPP, CTR and minimum budget.
6. The Robux-to-credit rate.
7. Whether billboard or portal ads are self-serve.
8. Whether random looks on seeds bought with Robux are paid random items.
9. How occasional mild fear maps to a label.
10. Whether ad costs change in the holiday season.
11. D1/D7/D30 figures for farming games.
12. The effect of collections, leaderboards and battle passes.