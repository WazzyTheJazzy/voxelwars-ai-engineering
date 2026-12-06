# Heavyweight Harvest (Giant Pumpkin v2) Drop 4.2 "the save update": release record

Status: **live since 2026-10-23 17:54:40 UTC (place version 751),** published by Aiden.
- v751 went out before the release steps, as earlier drops did (the memory note aiden-publishes-on-gates-passed):
  - about 3.5 minutes after D17 part 2's last E4 (about 17:51 UTC), which cleared every drill attribute and lock;
  - 17 s before the mirror of Studio was written (17:54:57 UTC);
  - before the HQ board line (about 18:01 UTC), the reviewer's re-check (report 225, back about 18:22 UTC), the one-chunk clean-up (18:25 UTC), the preflight (18:27-18:29 UTC) and the ready message (about 18:31 UTC).
- It is the build the preflight describes. Nothing that saves with the place was written after that E4:
  - the reviewer only read;
  - the clean-up found no helper, stage or leftover and set no hat (all six already non-colliding);
  - the clean-up's one write cleared the scripter's install cache, a Lua global in the plugin VM that is never saved.

  So reports/v2/preflight-d42.txt and review 225 describe v751.
  - A read after the publish (22:40 UTC) found the same: 7,716 instances in the scanned services, 55 scripts at djb2 sum 119,036,505,463 and 1,439,104 bytes, no lock, no helpers.
- Aiden's words: "published" (about 22:39 UTC, after the ready message), then "yes" to the Chrome check.
- Nothing else was published since v723: the list reads v751, v723, v686, v671.

## Proof of what is live

- **Creator Hub's published-versions list** (`develop.roblox.com/v1/assets/94361761899405/published-versions`, read in Aiden's Chrome with his OK, 2026-10-23 about 23:05 UTC): **v751, 2026-10-23T17:54:40.497Z, isEqualToCurrentPublishedVersion true,** by user 45671162. Before it is v723 (2026-10-22T14:23:28.934Z).
- **v751's place file** (assetdelivery v2), read for its chunk headers only:
  - 2,497,158 bytes, 122 classes, 7,785 instances, in chunks SSTR 1, INST 122, PROP 2,476, PRNT 1, END 1. All 2,600 compressed chunks are Zstandard.
  - The script Source property chunks match the reviewed mirror at 683af02 to the byte, each found once:

    | Class | Predicted from the preflight rows | Found in v751 |
    |---|---|---|
    | ModuleScript Source | 15 + 4 × 52 + 1,362,326 = 1,362,549 | 1,362,549 |
    | Script Source (Main) | 15 + 4 + 15,885 = 15,904 | 15,904 |
    | LocalScript Source (FairClient, LoadingScreen) | 15 + 4 × 2 + 60,893 = 60,916 | 60,916 |

  - v723's ModuleScript Source size (1,359,544) is not in the file. The difference, +3,005 bytes, is PlayerSchema's +2,690 and PlayerData's +315.
  - 52 ModuleScripts means no AgentHelpers.
  - **Against v723** (2,496,338 bytes, 122 classes, 7,785 instances): the same class and instance counts. Of the three Source chunks, only the ModuleScript one differs.
- **The public games API** (22:40 UTC): updated 2026-10-23T17:54:40.539Z, which matches the publish. It also moves on Team Create saves, so it only corroborates. 0 playing, 0 public servers.

## What changed for a player

- **Nothing on screen.** A player's save moves from schema v3 to v4 on their next join. Drop 5's games will use the three new fields; each starts empty:
  - fair: the day's fair card, guess and ducks;
  - pennants: the set of pennants won;
  - bests: the best scores.
- **The code:** PlayerSchema v4 (MIGRATIONS[3]) and PlayerData's matching reconcile, seed and set handling. The other 53 scripts are identical to live v723.
- **Unchanged:** purchases, products, prices, ids and remotes; no new UI and no TextBox; the Minimal label holds.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Approval | Aiden 2026-10-18: "yes, add Drop 4.2" | GM decision 13 |
| Paper review | the drafts PASS; the D17 plan PASS after fix round 1 | reports/v2/188, 188b |
| Save drill D17 part 1 (on live v723) | every line PASS | reports/v2/223 |
| Install | the two drafts byte for byte, E1 d42 | reports/v2/224 |
| Save drill D17 part 2 (on 4.2) | every line PASS | reports/v2/223 |
| Mirror gate | PASS, 0 findings, 55 scripts at 683af02; schema-guard v4 over the v3 snapshot | reports/last-gate.json |
| Re-check as written | PASS, no code issue; four LOW record items applied | reports/v2/225 |
| Preflight | EQUAL: 55 of 55 scripts at 683af02; only PlayerData and PlayerSchema differ from live v723, both equal drafts/d42; 24 of 24 world checks; d5-74 census PASS | reports/v2/preflight-d42.txt |
| Schema baseline | v4 caffd607e8eae291, stage v751, staged commit 683af02; it replaces v3 63511b45536c0867 (stage v361). The mirror gate re-run against it is clean | releases/.schema-snapshot.json |

Not run: Script Analysis (the MCP cannot read it, and this machine has no Luau type checker). Review 225 checked every 4.2 hunk's types by hand.

## Data

- **Schema v4,** from v3. The snapshot now holds v4, and PlayerSchema.luau is frozen from here on (decision 16): Drop 5 must not touch it. The next shape change is Drop 5.2's v5, with its own drill (D27).
- **The undo is no longer a Version History restore.**
  - v723 and every older build show a v4 save read-only. D17 1B.1 proved it on v723: the session is Unsaved, SaveNow is refused and the receipt waits.
  - So a restore would leave every player who has joined 4.2 playing unsaved.
  - The undo is the Audience switch to Private plus a roll-forward fix.

## After the release

- **Restart servers:** v751 went out before the ready message, so whether servers were restarted at 17:54 is not known. At 22:40 UTC no public server ran and nobody was playing, so no v723 server is left.
- **Known and carried:** review 225 #4 (the whole-number map comment) and 188 #5 ride with Drop 5's PlayerData header edit. Neither changes behaviour.
- **Next:**
  - ads 9 and 10 join the season-opening campaign on Mon 26 Oct (Aiden's Chrome, his OK);
  - the daily ad read;
  - the video's review result;
  - Drop 5's games from stage B, for Thu 5 Nov;
  - Pumpkin Play's paper work.
