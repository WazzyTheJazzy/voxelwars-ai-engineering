---
name: verify-published-roblox-version
description: "How to prove which place version is live and what it contains, from Aiden's Creator Hub tab (read-only), when the CI key may not be used"
metadata:
  node_type: memory
  type: reference
  originSessionId: 0b16eaeb-709a-42a2-a23b-600d78c66e29
  modified: 2026-11-24T16:50:24.533Z
---

For a public game (no Open Cloud key allowed), work from a Creator Hub tab in Aiden's Chrome, read-only and with his OK:

- `fetch("https://develop.roblox.com/v1/assets/<placeId>/published-versions?limit=10&sortOrder=Desc", {credentials:"include"})` lists published versions with `isEqualToCurrentPublishedVersion`.
  - The Version History page's "Published Version" column is an icon, so its innerText looks empty.
  - Team Create saves also appear on that page as versions.
- `https://assetdelivery.roblox.com/v2/assetId/<placeId>/version/<n>` gives a CDN location for that version's .rbxl. Fetch it into memory in the page and walk the chunks:
  - a 32-byte header;
  - then per chunk: name(4), compressedLen u32, uncompressedLen u32, reserved u32, data.
- Every chunk is Zstandard (magic 28b52ffd), and Chrome has no zstd DecompressionStream.
  - Since 2026-10-13 the Claude-in-Chrome extension blocks any javascript_tool result that looks like encoded data ("[BLOCKED: Base64 encoded data]"), so chunk bytes cannot be brought back for local decompression. Do not try to slip past that block.
  - Instead, match the PROP chunks' uncompressedLen against sizes predicted from Studio.
  - A string property chunk is 4 (classId) + 4 + len(propName) + 1 (type) + Σ(4 + len(value)) over that class's instances. For example, ModuleScript Source = 15 + 4·count + total source bytes, and ModuleScript Name = 13 + 4·count + total name bytes.
  - Then re-run the Studio inventory after the publish to show nothing changed.
  - Asset ids (proven 2026-11-24, VoxelWars v787 beanie): MeshPart MeshId and TextureID are saved as Content (0x22) chunks "MeshContent" and "TextureContent". The size is 4 + 4 + len(name) + 1 + 4·N + 4 + Σ(4 + len(uri)) over the non-empty URIs + 8, where N counts the saved MeshParts. Leave out CoreGui (Studio's own meshes) and non-Archivable ones. Both predictions matched exactly.
  - Diff two versions by chunk (name, uncompressedLen, FNV hash of the compressed bytes): a new id of a different length shows as a size change; a same-length id shows as a same-size byte change.
- The games API `updated` field moves on Team Create saves too, so it only corroborates.
- `.../v1/assets/<placeId>/saved-versions?limit=10&sortOrder=Desc` lists saves, with `isPublished`.
- On Team Create a publish marks the latest saved version as published and makes no new version. published-versions' `created` is that version's save time: VoxelWars v561 (2026-11-12) reads 20:12:56 (an autosave), but the press was at 23:12:03 by Studio's log.
- In Studio's log a publish is `publish request routing through state machine (publishType=1)`, then `Sent message to server to publish.` and `Published new changes in "<place>" to Roblox.` A save is `publishType=2` with `Saving to Roblox...`. Grep those lines for press times.
- Studio's log (`%LOCALAPPDATA%\Roblox\logs\*_Studio_*_last.log`) on a Save to Roblox:
  - It writes `Publish succeeded ... marking as published` even for a plain save, so only the API proves a publish (VoxelWars 2026-11-02: v91 saved, live still v53).
  - `No changes to the place detected. Did not save.` is what a save reports after scripted edits and command-bar edits that touched no script. Every save that did land followed a script `Source` edit, so a small real script edit gets one through. Team Create also autosaves a version every few minutes (v86-v90 that day).

Used on Giant Pumpkin:
- 2026-10-12: proved v99 held 30 ModuleScripts (no AgentHelpers), from INST chunks; the extension still allowed that then.
- 2026-10-13: proved v173's ModuleScript, Script and LocalScript Source blocks were exactly 665,223, 14,257 and 8,621 bytes, the reviewed build's sizes.

Related: [[creator-hub-background-tab]], [[aiden-publishes-on-gates-passed]].
