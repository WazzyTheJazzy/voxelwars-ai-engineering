# Audience gate and content labels

Verified 2026-08-28, thresholds updated through 2026-09-21. Re-check before relying on
a number.

## Every new experience starts at "Ages 16+ and trusted friends"

To reach under-16 players (Roblox Kids 5-8, Roblox Select 9-15) a game needs:

- Publisher: ID verification, 2FA, and either an active Plus/Premium subscription or a
  1,000 Robux per-game fee (refunded after 90 days if the game stays eligible). The
  account is subscription-exempt today.
- The content maturity questionnaire, answered honestly (Aiden's declaration).
- **250 highly engaged players in a 60-day window** (cut from 500 on 2026-08-19), then
  **25 per 60 days** to keep eligibility. Highly engaged = age-checked, made a purchase
  anywhere on Roblox in the last 60 days, and played this game in that window. Reach is
  per experience; a sibling game's reach does not carry over.

Expedited review: 100,000 Robux per game (about $1,000). Sources disagree on whether it
is refunded, so budget it as a cost.

Ads Manager's Engagement objective (beta) targets HEP-qualifying players and is offered
only to games not yet in Kids and Select. Third-party benchmark for sponsored plays:
about $0.45 per play. The plays-to-HEP conversion rate is published nowhere; a small
test campaign is the only way to learn it.

## What the label does

| Label | Reachable audiences |
|---|---|
| Minimal, Mild | Roblox Kids (5-8), Roblox Select (9-15), 16+ |
| Moderate | Roblox Select (9-15), 16+ |

- **Free-Form User Creation forces 16+.** It is why Brush Your Pet shows "Not
  applicable", and it is the risk in the PetSim kit's custom trade chat.
- Paid random items and paid item trading do **not** force a label. They are regional
  compliance descriptors: implement `PolicyService` (`ArePaidRandomItemsRestricted`,
  `IsPaidItemTradingAllowed`) and declare them. An honest PetSim declaration costs ages
  5-8 at most; the 9-15 core pet-sim audience stays reachable.
- Doomscroll rule (Aug 2026): media feed + autoplay or infinite scroll + rewards for
  viewing = removed from Kids and Select. Rewarded video ads are fine.

## Consequence for strategy

Each new game starts at 0/250, must find qualifying players within 60 days, and cannot
borrow reach. Fewer games pushed hard beat many shots on goal.
