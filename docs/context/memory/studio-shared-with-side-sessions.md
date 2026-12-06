---
name: studio-shared-with-side-sessions
description: "Aiden runs other Claude sessions (e.g. \"Heavyweight Harvest video content\") in the same Roblox Studio; their DevPlayLock blocks Studio writes; find them with ListAgents and coordinate by SendMessage"
metadata:
  node_type: memory
  type: project
  originSessionId: 0f8eab21-8a65-4353-814e-054003be0777
  modified: 2026-10-26T16:59:17.058Z
---

Aiden sometimes runs a separate Claude session that drives the same Studio as the Game Master. The first one, on 2026-10-26, was "Heavyweight Harvest video content", which made a front-page gameplay video.

It follows the house play-lock protocol:
- `ServerStorage.DevPlayLock = "video-v2 <unix time>"`, re-taken for each recording;
- Memory mode, a DevSeasonClock and a DevSeedJson;
- **DevD51Dark on Balance**, so the picture matches live while a drop is still dark.

While it held the lock (about 64 minutes), Studio was mostly in Play. Both of the GM's Studio agents waited out their 15-minute limit and came back blocked.

It is easy to misread:
- A foreign lock name that is none of my agents' names means another session, not a bug.
- The public games API `updated` moved 7 s after it took the lock. That was a Studio save, not a publish.

**Why:** two sessions writing to one live place can collide. A release clean-up or a preflight run under someone else's Dev* attributes would be wrong.

**How to apply:**
- Before Studio work, read `ServerStorage.DevPlayLock`.
- If the lock name isn't one of mine, find its owner with ListAgents or `list_sessions`, and message it with SendMessage to its `uds:` address. Ask it to say when it releases the lock, and to clear its own Dev* attributes (DevD51Dark included).
- Never clear or override another session's lock.
- Brief Studio agents to finish their analysis and write replay scripts (apply / undo / status) when a lock blocks them. The GM can then apply those after the lock clears, as with 257 and 258 on 2026-10-26. Check a replay's assert messages first: `assert(cond, "..." .. bad[1])` crashes when bad[1] is nil.
- Before a release clean-up, tell the other session that Studio is frozen until Aiden's Alt+P. Tell it again when Studio is free.

Related: [[aiden-publishes-on-gates-passed]], [[aiden-declines-studio-computer-use]].
