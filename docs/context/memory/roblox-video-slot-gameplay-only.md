---
name: roblox-video-slot-gameplay-only
description: "Roblox's game-page Videos slot takes real gameplay previews only; the exaggerated Marmalade cut was refused (reported 2026-10-26); how the real-gameplay cut was made"
metadata:
  node_type: memory
  type: project
  originSessionId: 427dd23c-e280-4ada-926a-19e70abc66f3
  modified: 2026-10-26T16:26:18.804Z
---

Roblox refused Heavyweight Harvest's 23 Oct "Marmalade's big day" video (stunt-double cat, added effects) as not actual gameplay; Aiden reported it 2026-10-26. The 26 Oct replacement is real Studio play-session footage of his own avatar: `art/video-2026-10-26/`, pipeline in `tools/video/gameplay/` (README section "The gameplay preview").

**Why:** Roblox's video guidelines allow camera angles, highlight cuts, light grading and the logo, but no mechanics or visuals the game lacks, no exaggeration, text only to describe gameplay, no voice or lyrics, no claims. A refusal still uses one of the 3 monthly uploads.

**How to apply:**
- Any future store video: film real play (game prompts, real HUD), Drop-in-progress content kept dark and its world pieces hidden client-side so the picture matches what is live.
- Filming needs Studio in front of the main monitor (~22 fps; 15 fps when covered) and holds the shared `DevPlayLock` for the whole shoot. It blocks other sessions' Studio writes, so tell the active game session before and after.
- Aiden's own avatar and his username appear in the footage. He owns every game pass, so the footage shows a pass owner's patch.

Related: [[heavyweight-harvest-rename]], [[aiden-publishes-on-gates-passed]].
