---
name: mirror-dump-studio-behind
description: "Studio behind a game still runs Edit chunks, yields included (Heartbeat 60/s, rendering ~15 fps); only a minimised Studio or a sleeping display stops frames"
metadata:
  node_type: memory
  type: reference
  originSessionId: 4ea8ef1c-fa61-4962-8ab1-cd1b133fce43
  modified: 2026-11-14T19:33:00.189Z
---

Measured 2026-11-14:
- With Overwatch in front and Studio behind it, an Edit `execute_luau` with `task.wait(2)` returned on time. Heartbeat ran at 59.5/s, RenderStepped at 14.9/s, and the viewport was 2554x1153.
- The earlier belief that yielding chunks fail with Studio behind came from runs where Studio was **minimised** (the W4 stills were skipped for that). Behind is not minimised.
- The no-yield VWDUMP mirror dump also ran with Opera in front: 7,154 lines, 0 missing, twice. `mirror_from_log` reports any missing chunk.

**How to apply:**
- Edit-mode work (dumps, hash checks, multi_edit, mirror) runs with Aiden's game in front; there's no need to ask him to bring Studio forward for it.
- Play sessions behind a game work. On 2026-11-14, with Aiden's OK, a full Training session for C81 ran behind Overwatch with no crash, and C81 passed.
  - Training was entered with no real input: a server PivotTo near the gate prompt, then TrainingProbe "Enter".
  - Frame-timed checks may still flake at about 15 rendered fps.
- The GPU crash once seen beside Deadlock ([[studio-gpu-crash-with-games]]) is still the reason to ask before playing behind a game.
- Related: [[studio-render-needs-display-on]].
