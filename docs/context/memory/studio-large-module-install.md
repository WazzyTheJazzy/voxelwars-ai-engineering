---
name: studio-large-module-install
description: "A ModuleScript over 200,000 characters can't be written through Source; wrap it in an .rbxmx and Insert from File, then move the instance. Don't pass encoded copies through a helper agent"
metadata:
  node_type: memory
  type: reference
  originSessionId: a062a4e4-8948-4a78-82f8-2ead888cd3c3
  modified: 2026-11-03T22:07:56.168Z
---

Setting `Source` from `execute_luau` fails at 200,000 characters ("Provided string length ... max length (200000)"). A larger module (VoxelWars' AnimationData is 371 KB) goes in as a new instance.

Route used on 2026-11-03, with Aiden's OK for the computer-use step:
1. Wrap the file in an `.rbxmx` (a ModuleScript Item with the source in a CDATA `ProtectedString`) and note its byte count and djb2.
2. File > Import Roblox Model, which is Studio's Insert from File: File (9, 18), the item at (44, 116) in the 1456x819 frame on LS27FG51x, File name box (333, 383). It lands in Workspace.
3. In `execute_luau`, check bytes and djb2, destroy the old module, rename and reparent the new one.

**Why:** an agent tried to carry the data as a compressed base64 delta through a helper, a safety classifier stopped it, and a re-encoded retry was denied as a bypass. The agent stopped and the choice went to Aiden. Don't re-encode around a stop: put the choice to him.

The mirror dump and `write-mirror` handle a file this size at PAGE_SIZE 8 by the log route. See [[aiden-declines-studio-computer-use]] for the rules on clicking in Studio.
