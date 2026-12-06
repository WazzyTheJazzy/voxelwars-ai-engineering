---
name: studio-play-stills
description: "How to take in-play Studio stills over the MCP without fighting the camera (VoxelWars, 2026-11-09)"
metadata:
  node_type: memory
  type: reference
  originSessionId: 94fadc9d-5e59-47b4-a9aa-58fbfa912076
  modified: 2026-11-13T00:51:34.970Z
---

What worked for the VoxelWars in-play stills on 2026-11-09:
- **Capture:** a scratchpad `cap2.ps1` takes a PrintWindow capture of the Studio window and crops it to the visible child window whose size equals `CurrentCamera.ViewportSize` (it was 1651x877). PrintWindow takes no focus, but it needs Studio drawing; see [[studio-render-needs-display-on]].
- **Holding the camera:** execute_luau sets the CameraType back to what it was when each call started. The console says "The execute_luau changed camera type. Resetting…".
  - To hold a shot: BindToRenderStep at priority Last+10 and set Scriptable and the CFrame every frame.
  - To hand the camera back: unbind, then set Custom with a delay. A plain set gets undone when the call ends. 0.6 s was caught and reverted on 2026-11-13 (K3a rerun, after C133Close); `task.delay(4, …)` held. Follow it with a Server-only wait of about 7 s, then read Custom in a fresh Client chunk.
- **First-person matches:** VoxelWars matches put the player in CameraMode LockFirstPerson. The local character is then hidden (LocalTransparencyModifier 1) and turns to face the camera's direction, so a scripted front shot shows an empty spot or the character's back. Set CameraMode to Classic and CameraMinZoomDistance to 12 first.
- **Prompts:** a ProximityPrompt fires on a simulated E only while it is on camera. A camera left elsewhere looks exactly like "E at the statue does nothing", which was the cause of S67-8.
- **Harness matches:** harness matches apply no class loadout or gear unless `match.Data.Meta` is set. To show gear in a match, use a real queued match from a statue.
- **TNT Run:** a player standing still drops through the floor within about 2 s, and idle bots fall at once. For a wide shot, anchor the player's root 4 studs up and undo it afterwards.
