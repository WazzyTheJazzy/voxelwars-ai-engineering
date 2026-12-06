---
name: oneshot-release-strategy
description: "Giant Pumpkin Weigh-Off shipped Public in one session (2026-10-11) as a deliberate break from Hold Fast's long cycles; how the one-shot mode works"
metadata:
  node_type: memory
  type: project
  originSessionId: bee4eb9a-b817-422d-9588-4cbaf7145208
  modified: 2026-10-11T20:05:44.266Z
---

On 2026-10-10/11 Aiden switched from Hold Fast (19 cycles, never public) to a one-shot game, built and made Public in one session. It shipped as Giant Pumpkin Weigh-Off: universe 10770294697, place 94361761899405, Public 2026-10-11 16:01 ET, v39, label Minimal. Hold Fast is paused at cycle 19 (#42, waiting on Alt+P).

**Why:** the full Game Master cycle cost about 10M tokens a cycle and kept the scope too big to release. Aiden wanted proof the studio can ship. The finish line was "Public on Roblox", not "staged".

**How to apply:**
- A one-shot lives in its own folder (`T-Interactive/games/<slug>/`, with its own state.json, mirror, foreman.json, reports and releases) and never touches `gamemaster/`.
- Pass the folder flags every time: `write-mirror.mjs --out <folder>/src-mirror` and `foreman.mjs mirror-gate <folder>`.
- Cut scope and design rounds, never verification: reviews, mirror-gate, drills and the play-through stay at full strength.
- roblox-publisher and the CI key are skipped: a public universe never goes in STAGE_TARGETS.
- Release is Aiden's Alt+P, then Creator Hub done in his Chrome with his per-step yes. See [[creator-hub-background-tab]] and [[aiden-declines-studio-computer-use]].
- Next for this game: Aiden's live rejoin check (A4), then read D1/D7 retention before any v1.1.
