---
name: studio-45hz-visible-on-180hz-monitor
description: "Studio's whole loop (Edit and play server) drops to 45 Hz while it is the visible window on Aiden's 180 Hz Samsung; covered by another window it runs at 60 Hz. Timing tests need it covered."
metadata:
  node_type: memory
  type: project
  originSessionId: 4ea8ef1c-fa61-4962-8ab1-cd1b133fce43
  modified: 2026-11-29T23:24:30.691Z
---

Aiden's main monitor is a 2560x1440 Samsung LS27FG51x at 180 Hz (DISPLAY2, primary). The second one is a portrait Dell P2425H at 60 Hz. Win32_VideoController reports only "1920x1080 @ 60", which is the wrong source. Read the real rates with EnumDisplaySettingsW for each Screen.

Studio sits maximised on the Samsung. While it is the visible foreground window, its loop runs at four refresh intervals a frame: Heartbeat and RenderStepped are 22.2 ms (44.8-45 Hz) in Edit and on the play server, with RenderCPU about 21.5 ms and GPU 0.1 ms. Covered by another window (not minimised), it runs at 60 Hz: F5 read 16.66 ms with Opera in front (2026-11-29). The one 59.8 Hz reading with Studio in front came right after a restart, with Aiden active.

A restart does not fix this. Ask 104's restart was spent on it, and four Session 1 attempts were void at IDLE 22.2 ms.

**Why:** run-sheet frames need IDLE at most 20 ms, and C174 p95 needs at least 55 Hz. A visible Studio voids every timing session.

**How to apply:**
- Before any timed play session, GAMECHECK must show a non-game window other than Studio in front. Treat Studio in front like a game in front: wait for it to change.
- Never cover, minimise or move a window yourself. Ask Aiden to keep a browser in front (ask 105).

Related: [[studio-render-needs-display-on]], [[mirror-dump-studio-behind]], [[studio-gpu-crash-with-games]].
