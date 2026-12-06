---
name: claude-weekly-usage-limit
description: "Aiden's Claude account has a weekly usage limit that resets Sundays 2 PM ET; heavy parallel subagent waves hit it on 2026-10-24 and stopped all work for ~38 hours"
metadata:
  node_type: memory
  type: project
  originSessionId: 0f8eab21-8a65-4353-814e-054003be0777
  modified: 2026-11-02T16:27:42.261Z
---

Aiden's Claude account has a weekly usage limit. It resets on Sundays at 2 PM America/New_York; the API error reads "You've hit your weekly limit · resets <date>, 2pm". It applies to the Game Master's session and to every subagent.

**Why:** On 2026-10-24, during Drop 5's fast build ([[aiden-publishes-on-gates-passed]] lists the release habits), three parallel subagents used about 1.5 M tokens in about 2 hours, on top of a long release day. At about 04:00 UTC Sat the limit stopped every agent and the session. Work resumed only after the reset at 18:00 UTC Sun 25 Oct.

It hit again during the VoxelWars fidelity build, with parallel art, world and code agents, and that wave was stopped until the reset on Sunday 2026-11-01 (1 PM ET by then, because US clocks had changed). Resuming the stopped scripter with SendMessage worked after that reset.

**How to apply:**
- Plan big builds with the allowance in mind. Parallel waves are fast but spend it quickly.
- Keep agent briefs efficient: no duplicate dumps or re-reads, and one cycle per run.
- If a run fails with the weekly-limit error:
  - tell Aiden when it resets;
  - resume each stopped agent with SendMessage (its transcript is kept) rather than starting a new one;
  - re-check Studio's state first.
- When giving release dates, leave room for a possible pause; Aiden asked for Drop 5 "asap".
