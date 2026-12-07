# The build: VoxelWars version 806

[`VoxelWars-v806.rbxl`](VoxelWars-v806.rbxl) is the Roblox place file of the version that is public:
the whole game in one file (world, interface, and every script).

| | |
|---|---|
| Version | 806, published 30 November 2026; public since 6 December 2026 |
| Where it came from | Downloaded from Roblox's own version history for the place on 6 December 2026, not exported from my working copy |
| Size | 1,641,984 bytes |
| SHA-256 | `1b3287e194f7b824687984bdc0f7592c22f5f2899457ca7dd41c79889b562526` |
| Contents | 16,390 objects of 114 kinds, among them 3,638 parts, 2,976 mesh parts and 163 scripts (160 ModuleScripts, 2 LocalScripts, 1 Script; 4,947,992 bytes of source) |

## How it was checked

- Roblox's published-versions list named 806 as the current published version on the day of the download.
- The file's three script-source blocks are 4,930,688, 7,495 and 10,506 bytes. Those are the figures
  recorded when version 806 was published (the first entry for v806 in
  [`../docs/project-records/commit-log.txt`](../docs/project-records/commit-log.txt)).
- Every text block in the file was scanned for email addresses, keys, tokens and web addresses. None were found.

## How to open it

Roblox Studio > File > Open from File. It needs Roblox Studio and a Roblox account; nothing else.

What I have not tested: opening it under another account. Models, images and sounds are not stored
in the file. It holds their Roblox asset ids, and Roblox decides whether another account may load
them. Saved progress and purchases belong to the live game and do not work from a local file. To
play the game as players see it, use the public page:
https://www.roblox.com/games/102398406188704/VoxelWars

## How it relates to `src/`

[`../src/`](../src/) is my working copy of 1 December: version 806 plus the start of the next
release (Release 4 Wave B), which is switched off and not published. Of its 166 script files, 146
are byte for byte the scripts in this build. The other 20 are newer than the build:

- Three new files: `ReplicatedStorage/Shared/VoxelCell.luau`, `ServerScriptService/Server/MapRows.luau`,
  `ServerStorage/VoxelTest/MapHarness.luau`.
- Seventeen changed files: `Shared/Config`; `Server/Kit`; `Server/Bots/Brains/Common`, `Hub` and
  `SkyWars`; `Server/Modes/BedWars`, `SkyWars` and `Training`; `Server/Services/ArenaDecor` and
  `VoxelService`; the test harnesses `ArenaHarness`, `BotHarness`, `LoopHarness`, `MetaHarness` and
  `WorldHarness`; and the client controllers `AudioBlocks` and `Interact`.

So this file is what players get, and `src/` is where the work stood when I stopped.

## Use

This file is here so the coursework can be reviewed. Please do not republish it as a game.
