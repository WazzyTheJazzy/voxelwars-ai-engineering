# Blind play 171: the Game Master's read-out (2026-10-17)

Build: a95dda4 (all of 4.1's code through review, re-check 170).
Setup by the Game Master:
- DevPlayLock;
- DevSeasonClock 1792772400 (Fri 23 Oct 16:20 UTC, the season's opening day, Golden Hour);
- a fresh Memory profile, with no DevSeedJson.

The blind player ran 30 rounds, about 11 minutes, and left the session running. The Game Master read both recorders (Server `_G.BlindTrack`, Client `_G.BlindHud`) and the hooks, then stopped play. The next Edit call removed DevSeasonClock and DevPlayLock and found no Dev* attribute, no SeasonClockOffset and no ClientFx left.

## The blind pass (architecture, BLIND PLAY): PASS

| Criterion | Read | Result |
|---|---|---|
| The programme left by itself or by Skip within 15 s | LoadingScreen: ClosedBy "Ready", ShownSeconds 4.01, FirstRow "eveningnow", Rows 5, PreloadDone 17/17; FairClient LoadingMomentEnd "Done" after 3.41 s; LoadingGui gone at the recorder's first sample (0.5 s) | PASS (left by itself in 4.0 s) |
| The host's HostWelcome came after it | Host LastLineKey "HostWelcome" at the recorder's first sample, with LoadingPhase already "Done" | PASS on the line. The order against "Done" falls before the recorder could see it; report 154 proved it for a fresh profile (+1.11 s) |
| Drop 3's gates, found through the world | Server track: TutorialStep 1 at 71.6 s, 2 at 81.2, 3 with PumpkinsSold 1 at 121.4, 4 at 330.1, 5 at 530.5 and 6 at 534.5 | PASS (TutorialStep 6 ≥ 5; PumpkinsSold 1 ≥ 1) |

## Informational (4.1's liveliness)

- **Walkers:** noticed. Round 16 had "two fair-goers walked near the lamp post". The log shows Walking up to 6 and Shown up to 8.
- **The gathering:** seen at the player's own first weigh-in: "about 8-9 people near the stage".
  - The log shows Gathered 4 → 5 at 120.9-122.0 s, then FirstWeighIn, HostCall at 141.4, HostWinners and LastCheer "Podium" at 203.4.
  - A second gathering came at 720.7-721.7, with HostCall at 741.1.
- **A wave or a notice:** none.
  - People.LastNotice and LastLine were never set in 994 s: no FolkTalk line and no standing person's notice.
  - The player never stood inside a standing person's glance once lines were allowed (TutorialStep 3 at 121 s). It spent that time at its plot, at the stall from the west lawn, and in the notch by Patch 1.
  - Walkers greet with a head glance only (decision 30), which no stills could show.
  - "I found no way to talk to anyone": no person came within Ui.PromptDistanceStuds and in front while the bubble had nothing else to offer.
- **A giant:** the field was not visited. The podium's grower pumpkins were seen.
- **Real player:** "None looked like a real player."
- **Advert:** "It did not feel like an advert."

## The track at the player's stuck points

- **The stall from the west (blind #3).**
  - 215-303 s at (−45.4, −15.7), on the Countryside floor beside the booth: 18 studs from Hub.SeedStall.CustomerMark (−34.85, −0.86), with no prompt.
  - The stall opened by itself at (−38.5, −10.5), 10.3 studs from the mark, at 311 s.
- **The notch by Patch 1 (blind #1).** 371-503 s at (−32.8, −47.2) on FairPaths (NorthWalk). The colliding parts within 4 studs:
  - Patch1.FenceRun_FrontLeft (−31.5, 2.1, −48.5), size 11 x 4.2 x 1, 0.8 studs south;
  - Patch1.Decor.LanternPost_01.Post (−35.5, 4.0, −46.5), 2.8 studs west;
  - Hub.Decor.RecordsBoardRearFill (−22.0, 3.5, −48.0), size 16 x 5 x 3, from x −30, 2.8 studs east.
  - The notch is open to the north. The player left it with W.
- **"E PLANT" with no E (blind #2).** The only E prompt within 20 studs was Patch1.Slot1.PromptAnchor.ActionPrompt: Enabled, MaxActivationDistance 12, RequiresLineOfSight false, 11.0 studs away.
  - The camera sat behind the rails, with the plot "at the bottom edge of the screen". The engine offers E only for a prompt whose part is on screen, while ActionBubble clamps its bubble to the screen edge.
  - This is buglist #75 ("pre-existing since Drop 1"), seen again. 4.1 did not change the bubble's clamp or the prompts.

## None of the blind issues is a 4.1 regression

- **#1:** the notch is Drop 3 and Drop 4 geometry, related to #66. New buglist #86.
- **#2:** this is #75.
- **#3:** the stall's west approach, of the #71 class. New buglist #85.
- **#4:** this is #65.
- **#5:** the seed-cart chip. New #87.
- **#6:** the Golden Hour chip. New #88.
- **#7:** this is #73.

4.1 adds no collidable part and no prompt, and its ActionBubble changes (the Talk provider, and the Prize focus with no panel open) do not touch the slots' offers.
