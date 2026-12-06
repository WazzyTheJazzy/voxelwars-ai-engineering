---
name: studio-render-needs-display-on
description: "Studio stops rendering (viewport 1x1, RenderStepped 0, screen_capture times out) whenever Aiden's display sleeps; not a Studio fault, no restart needed"
metadata:
  node_type: memory
  type: project
  originSessionId: 2e6aece3-47ad-4c2d-9265-312eb0917ee1
  modified: 2026-11-19T17:28:09.578Z
---

When Aiden's PC sits idle long enough for the display to sleep (seen 2026-11-06 at about 2 h 20 min idle, and earlier that morning), Roblox Studio stops drawing: play client viewport 1 x 1, RenderStepped 0 frames a second, Edit RenderStepped 0, screen_capture times out. The PC is not locked (no LogonUI). On 2026-11-05/06 this was misread as "Studio's play view is broken, restart it"; Aiden said "screen is back on. Studio never closed", and it drew again at once.

**Why:** stills, InteriorFade/camera checks, C117Client, C118Client, C120 client marks, C122 and anything needing frames fail silently or time out while the display sleeps.

**How to apply:** before any frame-dependent step, read RenderStepped for 1 s (Edit or Client). If 0, check idle time (GetLastInputInfo) and LogonUI; if idle and unlocked, the display is asleep: run every frame-free check, list the rest as PENDING FRAMES, and ask Aiden to wake the screen; never ask for a Studio restart for this, and never move his mouse to wake it. Process StartTime printed as HH:mm hides the date: read the newest Studio log's name (it carries the start timestamp) before claiming Studio restarted. Related: [[studio-shared-with-side-sessions]], [[aiden-declines-studio-computer-use]].

2026-11-19: the plan's display-off timeout was 15 min on AC (powercfg VIDEOIDLE 0x384), which cut a retake at 17:04Z. Aiden then set it himself ("turned off screen saver"): AC VIDEOIDLE reads 0 (never), DC still 10 min. Read it (powercfg /query SCHEME_CURRENT SUB_VIDEO VIDEOIDLE, read-only) before a long frame session; if it is back above 0, tell him the session length. Never change it yourself.
