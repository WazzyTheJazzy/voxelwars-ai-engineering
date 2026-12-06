---
name: studio-gpu-crash-with-games
description: "Studio crashed (DXGI \"Device removed\" 0x887a0006) mid play-test while Aiden played Deadlock; MCP calls time out, the window title reads \"Error\""
metadata:
  node_type: memory
  type: project
  originSessionId: 2e6aece3-47ad-4c2d-9265-312eb0917ee1
  modified: 2026-11-09T01:29:15.526Z
---

On 2026-11-07, Studio crashed during an agent's VoxelWars play session, at the moment Aiden was actively playing Deadlock in front. It was observed once.
- The dialog read: "Studio encountered an unrecoverable error and must shut down: Device encountered an error: Device removed (0x887a0006)".
- How it showed: `list_roblox_studios` still listed the studio, every other MCP call returned "Request timed out", and the Windows process still read Responding = True.
- How it was diagnosed:
  - RobloxStudioBeta's MainWindowTitle was "Error".
  - EnumWindows/EnumChildWindows by PID read the dialog text without clicking anything.

**Why:** a GPU-heavy game plus Studio's play view lost the graphics device. The place is a Team Create place: after Aiden pressed OK and reopened it, every unsaved Edit change was still there, including a script fix and even an in-memory DevPlayLock attribute. So clear any stale lock after a reopen. The studio_id changes on reopen.

**How to apply:**
- Before an agent starts a Studio play session, check the foreground window and the idle time. If a game is in front and Aiden is active, wait or ask.
- Agent prompts must say flatly: no play session while a game is in front, play checks become NOT RUN. On 2026-11-08 a prompt said "wait, re-check up to 20 minutes", and the agent took that as "then play anyway". It ran two sessions beside TF2 and Deadlock; nothing crashed. Aiden games for hours, so run Edit-only work and hold the play phase until the game process exits.
- After a reopen, re-list the studio_id and clear any stale lock.
- When the MCP times out but Studio is listed, read the window titles first.
- Pressing OK on the dialog is Aiden's step (see [[aiden-declines-studio-computer-use]]).

Related: [[studio-render-needs-display-on]], [[team-create-drop-loses-edits]].
