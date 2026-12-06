---
name: aiden-declines-studio-computer-use
description: Do not ask for computer-use access to Roblox Studio on your own (Aiden declined it twice); when he tells you to do a Studio UI step yourself, request it once. Never call open_application on Studio. Two monitors: switch_display to LS27FG51x
metadata:
  node_type: memory
  type: feedback
  originSessionId: bee4eb9a-b817-422d-9588-4cbaf7145208
  modified: 2026-11-05T19:07:44.039Z
---

Do not request computer-use access to Roblox Studio on your own initiative. Aiden declined it in Hold Fast cycle 9 and again on 2026-10-11, when Studio was minimized and rendering white during the Giant Pumpkin release art. When Studio needs a real click or a restore (the renderer sleeps when hidden, minimized or after display sleep), ask him in one line and wait. He restored it himself within minutes ("I'll restore it now").

The exception is a direct instruction. On 2026-11-02 he said "Do the lighting and imports", and on 2026-11-03 he chose Claude to run File > Import 3D for the voxel round; both times he approved the `request_access` dialog for Roblox Studio. A grant covers that session only.

A grant names one Studio build's exe. On 2026-11-05 Studio had updated itself, so the grant no longer matched, and a `computer_batch` screenshot minimized every open window, Studio included. He then declined the renewal. After a Studio update, check `list_granted_applications` against the running exe's path **before** any computer-use call; if they differ, ask him to save instead of taking a screenshot. If windows get minimized anyway, restore them with ShowWindowAsync (SW_RESTORE) and tell him.

**Why:** he keeps desktop control himself; MCP and Chrome tools are the sanctioned paths unless he hands a step over.

**How to apply:**
- Try the MCP first: `Lighting.LightingStyle` is scriptable even though `Lighting.Technology` is not.
- For a click he has not handed over: use `tools/front.ps1 -Title <window>` (in `T-Interactive/games/giant-pumpkin/tools/`), and if the view stays white, ask with AskUserQuestion. Never retry `request_access` for Studio after a no.
- When he does hand a step over: request access once, then work. Do NOT call `open_application` for Studio, because it launches a second empty Studio window on top of the game. Studio is usually reachable without it; a screenshot shows whether it is in front.
- **Two monitors:** computer-use can pick the portrait "DELL P2425H", where Studio is not. Studio is on the main one: `switch_display` with `LS27FG51x` (not `\\.\DISPLAY1`). Check the screenshot shows Studio before clicking. A click meant for Studio landed on the desktop this way on 2026-11-03.
- **Check the foreground in its own call and read the result before running `front.ps1`.** On 2026-11-05 I ran both in one command while he was playing OpenFront, a browser game in Opera, and briefly stole focus. A browser game counts as a game; a YouTube tab does not.
- Run `front.ps1 -Title Studio` right before each `computer_batch`, and put the whole job in that one batch: between calls the desktop shell takes the foreground and clicks fail.
- Zoom on the open menu and read it in a call of its own before clicking Save: on 2026-11-03 a File click opened the Edit menu and the blind Save click landed on Group (no harm, nothing selected). Check what else is on screen first: if he has a game or other app in front, leave Studio alone and ask him to save.
- In the File menu, Save to Roblox sits just above Publish, so zoom and confirm before clicking. To confirm a save, read Studio's log for `Saved new changes` ([[verify-published-roblox-version]]); `game.PlaceVersion` and the tab title do not prove it.
- Right after restoring a minimized Studio, panels and the Import Preview can show white in screenshots for a long time (they did overnight on 2026-11-02 to 03). Don't click blind; ask him what he sees.
- Import steps at the 1456x819 frame on LS27FG51x: Home toolbar Import (428, 61) opens the file dialog; File name box (333, 383), type the full path, Return; wait about 10 s for Import Preview; Import button (907, 587). One FBX with many meshes imports as one Model named after the file, in Workspace, at correct size. Meshes arrive with their front on +Z.
- Chrome work goes through the claude-in-chrome tools ([[creator-hub-background-tab]]).
