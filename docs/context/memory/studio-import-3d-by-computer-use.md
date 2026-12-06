---
name: studio-import-3d-by-computer-use
description: "How File > Import 3D went by computer use when Aiden handed it over (2026-11-24 beanie); screenshot lag, clipboard typing, the 49 route paste"
metadata:
  node_type: memory
  type: reference
  originSessionId: 4ea8ef1c-fa61-4962-8ab1-cd1b133fce43
  modified: 2026-11-24T16:38:04.697Z
---

Worked on 2026-11-24 (W0B_Hat_Beanie.fbx), only because Aiden handed the step over ("you import"); see [[aiden-declines-studio-computer-use]].

- Studio's File menu did not show up in screenshots; the Home tab's **Import** button (toolbar, right of Script) opens "Open 3D File (FBX, OBJ, GLB, GLTF)" and the Import Queue panel.
- Screenshots lag 1-2 s behind Studio: wait, then screenshot, before deciding a click failed. A Win32 window list (class #32770) confirms a dialog is open.
- computer-use `type` goes through the clipboard, so it overwrites Aiden's clipboard. Say so in the report.
- Type the full path in File name, then Open. The Import Preview shows File General / Rig General / File Transform / File Geometry: check No Rig, Front/Top, Stud, factor 1, Merge Meshes off and the polygon count against the build, then Import. Upload to Roblox stays ticked (it creates the mesh asset).
- Then world/46 by the 49 route: a generator in scratchpad writes part calls that check each part's bytes and djb2 before writing the temporary ModuleScript. Hand-pasting 40 KB once dropped six rows; the check caught it before any write, and a resend passed.
