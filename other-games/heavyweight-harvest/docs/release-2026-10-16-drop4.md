# Giant Pumpkin Weigh-Off v2 Drop 4 "Prize Pumpkin Season": release record

Status: **live since 2026-10-16 08:40:49 UTC (place version 361),** published by Aiden.
- The build that was published is the pre-flighted one. The helpers and the dev clock were removed at about 08:40 UTC, in one Studio write.
- Every later step was a read: the preflight, the script rows, and the world inventory.

## Proof of what is live

- Creator Hub's published-versions list (`develop.roblox.com/v1/assets/94361761899405/published-versions`, read in Aiden's Chrome with his OK, 2026-10-16): **v361, 2026-10-16T08:40:49.688Z, isEqualToCurrentPublishedVersion true.**
- v361's place file (assetdelivery v2), read for its chunk headers only:
  - 1,464,403 bytes: SSTR 1, INST 123, PROP 2,524, PRNT 1, END.
  - The script Source property chunks match the reviewed mirror at 913f539 to the byte:

    | Class | Predicted | Found in v361 |
    |---|---|---|
    | ModuleScript Source | 15 + 4 × 45 + 960,913 = 961,108 | 961,108 |
    | Script Source (Main) | 15 + 4 + 15,885 = 15,904 | 15,904 |
    | LocalScript Source (FairClient) | 15 + 4 + 10,150 = 10,169 | 10,169 |

  - The two AgentHelpers modules (15,303 bytes of source) would have changed the first figure, so no test tooling shipped.
- The public games API's `updated` reads 2026-10-16T08:40:49.73Z (corroboration only).

**An earlier publish, found in the same list:** v294 at 2026-10-15T17:05:38Z (13:05 Aiden's time).
- It was the Drop 4 build in progress, before the reviews passed. It was live until v361 replaced it.
- The game shows 0 visits, so Aiden was the only player on it. His satchel flicker recording at 13:17 his time (buglist #59) was made on it.
- Its saves are schema v3, the same schema v361 runs, so nothing needs repair.

## What changed for a player (Aiden's picks, 2026-10-14 and 2026-10-15)

- **The Prize Pumpkin Season, Fri 23 Oct to Mon 30 Nov.** Every date is a config row, so the season opens by itself on Fri 23 Oct at 16:00 UTC.
  - Every player grows one free Prize Pumpkin in a named bed at the Prize Pumpkin Field.
  - The first tend plants it, and each day's first tend grows it more than the last (200, +220, +240 lbs ...). Up to three extra tends, three hours apart, add a quarter of that day's growth.
  - A missed day never kills it, and nothing bought touches it.
- **The Grand Weigh-Off on Sat 28 Nov, 18:00 UTC.** Every Prize Pumpkin is weighed across all servers: Bronze 2,500, Silver 7,500, Gold 15,000, Champion 30,000, with coins for every grower and a global top 10.
- **A weekly variety and race.** A new variety goes on sale each Friday (Porcelain Doll first), with a weekly race for the heaviest of it. The race counts everything, Instant Grow included, and says so. The Prize race is purchase-proof.
- **Fair evenings** run twenty minutes each hour, with a chip that counts down. **Halloween week** brings Lantern Nights, the dressed field, costumes and lantern faces.
- **The Season tab** in the bag. The **three Roblox Events** were submitted for off-platform featuring.
- **Found by the last tests and fixed before the release:**
  - the Trail cutting a patch fence (three invisible guards);
  - the stall's E working with no cue;
  - "Plant your free Prize Pumpkin";
  - the camera turning to your pumpkin when you plant or tend;
  - the face picker that stuck open, and its move clear of the desktop chat.
- Nothing new to buy, no change to coins, seeds, passes or prices.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Code review | 7 reviews to PASS: step 1, step 2 and step 5, then fix rounds 1-4 | reports/v2/105, 110, 114, 116, 129, 132, 136 |
| Mirror gate | PASS, 0 findings. Schema-guard v3 63511b45536c0867 over v2, with its migration | gate-d4-step5.json, gate-d4-fix1..4.json |
| Structural playtest | 8 of 8 | reports/v2/119 |
| Drills | D12 (the migration on both builds), D13-D16, re-runs of D1, D4, D5, D7, D9 and D11 | drills-d4.md, reports/v2/118 |
| Walkthrough player | Level completed: yes (PrizeTendDays 2, 470 lbs) | reports/v2/122 |
| Trail fences | 0 centre-line crossings on 126 routes (45 before) | reports/v2/125 |
| Blind player | Run 1 did not reach the Prize; run 2 planted it through the chip and the Trail | reports/v2/127, 130 and the GM read-outs |
| Fresh eyes | Verdict FAIL, triaged: the season explained, the loop "completely clear", the rest the carried HUD items and two new notes | reports/v2/133, 134; decision 31 |
| Preflight | Clean | reports/v2/preflight-d4.txt |
| Before/after board | Published (private): https://claude.ai/artifact/JDZGJkDp9Tg5mKBXW8R2aw | art/review-drop4, tools/review/content-drop4.json |

## Data

- **Schema v3**, one additive migration (MIGRATIONS[2]: season, keepsakes, title).
- The baseline is recorded for v361: `releases/.schema-snapshot.json` (stage v361, staged commit 913f5395f6ab5ade7a590c2e2dcfe7c0978794af).
- **The undo is not a Version History restore.** v258 and v173 read a v3 save without saving it. The undo is the Audience switch to Private plus a fix rolled forward.
- **Unchanged:** product and pass ids, prices, ProcessReceipt and its ledger.

## After the release

- Restart servers: not needed. The game had no servers running except the owner's.
- Next:
  - Drop 4.1, "the fair comes alive": NPC life and a loading screen. Aiden's request and pick are of 2026-10-16. The target is his Alt+P by Thu 22 Oct, before the season opens.
  - Drop 4's build 2 (the Hall of Fame and the finale ceremony; by Fri 20 Nov).
  - Drop 5 "the fair's games".
