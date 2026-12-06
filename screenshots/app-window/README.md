# Real screenshots of the Claude app

589 captures of the actual Claude desktop app window (Code tab), taken on 2026-12-06 from 25 of
the sessions this project was built in. These are not renders: each is a crop of the app's own window showing the
session title at the top, the conversation as the app draws it, and the model line at the bottom.

**How they were made.** Each past session was opened beside the working one and scrolled from its end to its
start by a script; the window was saved after every step. A frame was kept when it shows one of my prompt bubbles
(the grey box on the right), together with the frame just below it, which holds Claude's reply. Within a folder,
frame 001 is the oldest and the numbers run forward in time. Consecutive frames overlap.

**What they do and do not cover.**
- The app does not load very long sessions in full. At the top of the main VoxelWars session it says "Earlier
  messages aren't shown. This session is too large to load in full." So these frames cover the part of each session
  the app will still display. Every prompt, including the ones the app no longer shows, is in
  [`../prompts/`](../prompts/) and [`../prompts-studio/`](../prompts-studio/), rendered from the saved transcripts.
- Each frame is cropped to the conversation pane. The app's sidebar is left out because it lists unrelated projects.
- Some sessions had a file panel open beside the conversation; those frames are narrower. They are marked "Narrow".
- Sessions that Claude started with my approval have no prompt bubble of mine at the top (Claude wrote the brief),
  so they were captured in full rather than by prompt.
- One frame (in `hold-fast-pitch-game-design-document/`) has my email address covered with a grey bar. Nothing
  else in any frame was edited.
- Tool calls are collapsed, as the app shows them by default ("Ran 4 commands, used Roblox_Studio 5 times").

| Game | Folder | Session title in the app | Frames | Kept | Notes |
|---|---|---|---|---|---|
| VoxelWars | [`voxelwars/`](voxelwars/) | One shot game session | 108 | frames with my prompts | The main VoxelWars session. The app loads only its later part ("This session is too large to load in full"), about 15 November to 1 December |
| VoxelWars | [`voxelwars-side-chat-load-balancing/`](voxelwars-side-chat-load-balancing/) | btw: How do we load balance players… | 141 | frames with my prompts | A side chat forked from the main session; it carries a long stretch of the VoxelWars conversation with it |
| VoxelWars | [`voxelwars-store-page/`](voxelwars-store-page/) | Voxelwars engaging page | 1 | frames with my prompts | Store page side session (Fable 5.2) |
| VoxelWars | [`voxelwars-side-wardrobe-art/`](voxelwars-side-wardrobe-art/) | VoxelWars: wardrobe art (kitlib, W0 and F0 boards) | 55 | every frame | A session Claude started with my approval; captured in full. Narrow: its file panel was open |
| VoxelWars | [`voxelwars-side-dressing-room-board/`](voxelwars-side-dressing-room-board/) | VoxelWars: dressing-room design board | 14 | every frame | A session Claude started with my approval; captured in full |
| VoxelWars | [`voxelwars-side-crouch-animations/`](voxelwars-side-crouch-animations/) | VoxelWars: re-author the crouch animations | 5 | every frame | A session Claude started with my approval; captured in full |
| VoxelWars | [`voxelwars-side-remote-audit-fix/`](voxelwars-side-remote-audit-fix/) | Fix remote-audit blind spot for Net.Get remotes | 4 | every frame | A session Claude started with my approval, in its own worktree; captured in full |
| Heavyweight Harvest | [`heavyweight-harvest-oneshot/`](heavyweight-harvest-oneshot/) | One-shot Roblox game concept | 14 | frames with my prompts | The one-session build, from "Let's try something new" |
| Heavyweight Harvest | [`heavyweight-harvest-v2/`](heavyweight-harvest-v2/) | Giant Pumpkin v2: player-first, Drop 1 | 90 | frames with my prompts | The v2 session through the drops; the part the app loads |
| Heavyweight Harvest | [`heavyweight-harvest-video/`](heavyweight-harvest-video/) | Heavyweight Harvest video content | 2 | frames with my prompts | The real-gameplay video after Roblox rejected the first |
| Hold Fast | [`hold-fast-sea-of-thieves-concept/`](hold-fast-sea-of-thieves-concept/) | Sea of Thieves game concept | 5 | frames with my prompts | Where Hold Fast began. Narrow: its file panel was open |
| Hold Fast | [`hold-fast-design-system/`](hold-fast-design-system/) | Design system extraction | 62 | frames with my prompts | Voxel direction, design system and the first build cycles |
| Hold Fast | [`hold-fast-voxel-assets-list/`](hold-fast-voxel-assets-list/) | Fast Hold voxel assets list | 3 | frames with my prompts | Top 30 assets. Narrow |
| Hold Fast | [`hold-fast-asset-library/`](hold-fast-asset-library/) | Asset library for pirate game | 2 | frames with my prompts | Asset library and the Blender question |
| Hold Fast | [`hold-fast-pirate-voxel-environment/`](hold-fast-pirate-voxel-environment/) | Pirate voxel environment design | 3 | frames with my prompts | Reference pack and concept renders. Narrow |
| Hold Fast | [`hold-fast-gameplay-system/`](hold-fast-gameplay-system/) | Gameplay system explanation | 6 | frames with my prompts | "Explain the gameplay system before we keep going further". Narrow |
| Hold Fast | [`hold-fast-pitch-game-design-document/`](hold-fast-pitch-game-design-document/) | Game design document | 3 | frames with my prompts | The investor pitch. One frame has my email address covered with a grey bar |
| Hold Fast | [`hold-fast-continue/`](hold-fast-continue/) | Continue previous session | 21 | frames with my prompts | The later build cycles; the part the app loads |
| Hype Drop | [`hype-drop-design-2d-research/`](hype-drop-design-2d-research/) | Roblox 2D/2.5D game success rates | 12 | frames with my prompts | Research, the two rejected pitches, HYPE DROP. Narrow |
| Hype Drop | [`hype-drop-music-yue2/`](hype-drop-music-yue2/) | YUE2/GROOVE sheet requirements | 6 | frames with my prompts | The music model run. Narrow |
| Studio | [`studio-yesterdays-recap/`](studio-yesterdays-recap/) | Yesterday's recap | 6 | frames with my prompts | The first sessions: recap and the smoke cycle |
| Studio | [`studio-project-organization-hq/`](studio-project-organization-hq/) | Project organization strategy | 7 | frames with my prompts | The HQ dashboard |
| Studio | [`studio-meshy-mcp-setup/`](studio-meshy-mcp-setup/) | Meshy MCP server setup | 2 | frames with my prompts | Installing Meshy without pasting a key into chat |
| Studio | [`studio-retention-research/`](studio-retention-research/) | Video game retention and monetization | 5 | frames with my prompts | The retention papers and the policy change |
| Studio | [`submission-session/`](submission-session/) | Roblox games final project data collection | 12 | frames with my prompts | The session that assembled this submission; the part the app loads |
