---
name: creator-hub-background-tab
description: "Creator Hub automation in Aiden's Chrome when the tab is hidden (screenshots time out, uploads stall); the workarounds that worked on 2026-10-11 and where settings live"
metadata:
  node_type: memory
  type: reference
  originSessionId: bee4eb9a-b817-422d-9588-4cbaf7145208
  modified: 2026-10-11T20:05:51.599Z
---

Aiden's Chrome window is usually hidden behind other windows. Creator Hub then gets no animation frames: screenshots time out with "renderer may be frozen" and several controls stall. `javascript_tool` still works.

What worked on 2026-10-11 (Giant Pumpkin release):
- **Upload ignored:** the shared file uploader acts only after its button calls `openFileBrowser`. Stub the hidden input's `click`, press the page's Upload button with a DOM `click()`, then `file_upload` to the input.
- **Upload stuck after that:** the status poll is a React Query retry, paused while the document is hidden. Override `document.visibilityState` to `visible`, then dispatch `visibilitychange` to resume it.
- **Clicks not landing:** use a DOM `.click()` on off-screen buttons such as Save Changes. `computer` ref-clicks may not land.
- **Reorder stuck:** dnd-kit's drop animation never finishes, but Save still stores the order. Verify with `games.roblox.com/v2/games/<universe>/media`.
- **Missing request entries:** the resource-timing buffer fills at 250. Call `performance.setResourceTimingBufferSize(2000)` before watching network calls.
- **Where settings live:** Max Players is under the place's Access page ("Maximum Visitor Count"). Creator Hub has no avatar page; read `develop.roblox.com/v1/universes/<id>/configuration` for `universeAvatarType`. The questionnaire now lives on the experience's **Content rating** page (`/dashboard/creations/experiences/<universeId>/content-rating`, sidebar "Content rating"); it shows the label and descriptors, and a Restart button reopens the questions. The old `/questionnaire` and `/experience-questionnaire` addresses are dead (Aiden: "invalid link", 2026-11-10). Picking No auto-advances, and "Submit and publish" publishes the label only. Activity History gives exact times for publish and privacy events.

Full notes: `T-Interactive/games/giant-pumpkin/releases/release-2026-10-11.md`. Related: [[oneshot-release-strategy]].
