---
name: studio-starved-by-gpu-jobs
description: "A GPU-heavy app of Aiden's (Spirula Studio splat job, ~70% GPU 3D) starves Roblox Studio: play start 6.5 min, server Script timeouts, heartbeat ~29 ms; Edit chunks still work"
metadata:
  node_type: memory
  type: project
  originSessionId: 4ea8ef1c-fa61-4962-8ab1-cd1b133fce43
  modified: 2026-12-01T07:01:23.485Z
---

2026-12-01 ~06:52Z (Aiden idle 2 h, 2 AM local): with `spirula` (Spirula Studio, Aiden's Gaussian-splat tool, running since 2026-11-30 10:40 local, 45 CPU-hours) in front and using ~70% of the GPU 3D engine, a Studio play start took 395 s (log: `PlaySoloPlayableTotalTime`), the log showed `StudioHangMonitor ... MainThreadHangs` and `D3D Frame query much longer than expected`, the server boot hit `Script timeout: exhausted allowed execution time` in ClassService, LobbyService and even CorePackages SharedFlags (Main:241 errored), and Server Heartbeat read mean 28.9 ms / p95 160 ms. Studio's own CPU use was tiny (0.07 core): it was waiting on the GPU, not busy. Edit-only chunks (A00, a 25 KB lib load, a claim) ran fine minutes before.

**Why:** a play session in that state is void (F5 and a broken boot), and `start_stop_play false` answers "Start play hasn't finished yet" until the start completes.

**How to apply:** before any play session, read per-process GPU load (read-only `Get-Counter '\GPU Engine(*engtype_3D)\Utilization Percentage'`, map `pid_N` to a process). If another app holds most of the GPU, do Edit-only work and hold the sessions; never stop or pause Aiden's job, and tell him what is waiting on it. Related: [[studio-gpu-crash-with-games]], [[studio-render-needs-display-on]], [[mirror-dump-studio-behind]].
