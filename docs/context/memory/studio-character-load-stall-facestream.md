---
name: studio-character-load-stall-facestream
description: "A ~250 ms server Heartbeat stall at each real-player character load in Studio play is Roblox's client FacialAnimationStreaming CoreScript in the shared frame loop, not server work; judge server load bands with tLoad player = false"
metadata:
  node_type: memory
  type: project
  originSessionId: 4ea8ef1c-fa61-4962-8ab1-cd1b133fce43
  modified: 2026-11-30T05:43:43.140Z
---

In VoxelWars R4 Wave A (2026-11-30), C174's build band failed on one frame of about 281 ms, twice. That frame comes 23-52 ms after the real player's CharacterAdded (arena entry, respawn or hub return), and it reproduces in an idle hub with no build running.

The MicroProfiler, with side markers, put 245-263 ms of it in WaitingHybridScriptsJob > Script_CoreScripts/FacialAnimationStreaming > $namecall. That is Roblox's own client avatar-chat CoreScript; it runs only when the user is voice- or camera-eligible and the place has microphone or camera on. The server's own jobs in those frames took 0.06-2.10 ms. Studio play solo runs the client and the server in one frame loop, so the client's work shows up as a long server Heartbeat. Bots never trigger it.

**Why:** an unexplained frame over 150 ms in a Studio load test with the real player in it is probably this, not the code under test. The strike rule almost switched A4 off over it.

**How to apply:**
- Judge server-capacity bands on `tLoad {player = false}`.
- To attribute a stall, use the LibMP chunks with SrvHB and CliHB markers (repo: games/voxelwars/reports/v1/r4-wave-a/mp-diag).
  - At 56 participants a frame is about 6.7 MB of log, so captures lose the stall frame. Profile at idle or low load.
  - The first LibMP require costs about 0.7-1.8 s in a fresh DataModel; arm before any measured window.
- Still open (ask 106): whether every client pays it on other players' spawns, and the Communication settings.

Related: [[studio-45hz-visible-on-180hz-monitor]], [[studio-shared-with-side-sessions]].
