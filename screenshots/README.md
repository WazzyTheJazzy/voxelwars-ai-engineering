# Screenshots

## prompts/

All 236 prompts I typed to Claude Code for VoxelWars, in order, numbered P001 to P236, on 25 pages.

**What these images are.** They are rendered from the saved Claude Code session transcripts (the
`.jsonl` files the app keeps), word for word, on 2026-12-06. They are not captures of the app
window: the sessions ran for five weeks and were not screenshotted at the time. The same text is in
[`../docs/context/prompt-log.md`](../docs/context/prompt-log.md). Times are UTC.

Two things are not in them: my answers to option questions the AI asked (those are quoted in
`docs/project-records/state.json`), and the first build conversation, which happened in claude.ai
chat (P001 links to it).

Most prompts are short approvals. The ones that carry direction are named in the last column.

| Page | Dates | Prompts | Notable |
|---|---|---|---|
| [01](prompts/prompts-01_2026-10-28_P001-P010.png) | 2026-10-28 to 10-29 | P001 to P010 | P001 Start from a claude.ai share link; P005 "Fix all 19" review findings |
| [02](prompts/prompts-02_2026-10-29_P011-P020.png) | 2026-10-29 | P011 to P020 | P012 Ground textures, image reference |
| [03](prompts/prompts-03_2026-10-29_P021-P029.png) | 2026-10-29 to 10-30 | P021 to P029 | P023 Price ceiling and audience; P027 Fidelity round |
| [04](prompts/prompts-04_2026-10-30_P030-P038.png) | 2026-10-30 to 11-04 | P030 to P038 | P034 UI from my screenshots; P036 3D items and chest cutscene |
| [05](prompts/prompts-05_2026-11-04_P039-P047.png) | 2026-11-04 to 11-05 | P039 to P047 | P039 Play notes 1; P041 Play notes 2; P044 Bow correction |
| [06](prompts/prompts-06_2026-11-05_P048-P057.png) | 2026-11-05 to 11-06 | P048 to P057 | P051 Sound and Shop scroll |
| [07](prompts/prompts-07_2026-11-06_P058-P066.png) | 2026-11-06 to 11-07 | P058 to P066 | P058 Bigger hub, layout first (planning); P061 Premium loot room |
| [08](prompts/prompts-08_2026-11-07_P067-P075.png) | 2026-11-07 to 11-10 | P067 to P075 | P067 Revert the islands; P071 Bots do not spawn; Blender assets |
| [09](prompts/prompts-09_2026-11-10_P076-P085.png) | 2026-11-10 | P076 to P085 |  |
| [10](prompts/prompts-10_2026-11-10_P086-P094.png) | 2026-11-10 | P086 to P094 | P089 New area not live |
| [11](prompts/prompts-11_2026-11-10_P095-P103.png) | 2026-11-10 to 11-11 | P095 to P103 | P095 Phone test; "help me compile a plan" (planning); P097 Direction A; no voxel hats; P102 Kit pricing |
| [12](prompts/prompts-12_2026-11-11_P104-P113.png) | 2026-11-11 | P104 to P113 |  |
| [13](prompts/prompts-13_2026-11-11_P114-P123.png) | 2026-11-11 to 11-12 | P114 to P123 |  |
| [14](prompts/prompts-14_2026-11-12_P124-P133.png) | 2026-11-12 | P124 to P133 |  |
| [15](prompts/prompts-15_2026-11-12_P134-P143.png) | 2026-11-12 to 11-13 | P134 to P143 |  |
| [16](prompts/prompts-16_2026-11-13_P144-P153.png) | 2026-11-13 to 11-14 | P144 to P153 |  |
| [17](prompts/prompts-17_2026-11-14_P154-P163.png) | 2026-11-14 | P154 to P163 | P163 Soften the start |
| [18](prompts/prompts-18_2026-11-15_P164-P173.png) | 2026-11-15 to 11-16 | P164 to P173 | P167 Pricing around kits |
| [19](prompts/prompts-19_2026-11-16_P174-P183.png) | 2026-11-16 to 11-18 | P174 to P183 |  |
| [20](prompts/prompts-20_2026-11-18_P184-P193.png) | 2026-11-18 to 11-19 | P184 to P193 |  |
| [21](prompts/prompts-21_2026-11-19_P194-P203.png) | 2026-11-19 to 11-20 | P194 to P203 |  |
| [22](prompts/prompts-22_2026-11-21_P204-P213.png) | 2026-11-21 to 11-22 | P204 to P213 | P210 Phone UI broken |
| [23](prompts/prompts-23_2026-11-22_P214-P223.png) | 2026-11-22 to 11-24 | P214 to P223 | P216 Cut-off text; P220 Deadline; feature-switch rule (planning) |
| [24](prompts/prompts-24_2026-11-24_P224-P232.png) | 2026-11-24 to 11-30 | P224 to P232 | P225 Beanie bug from a clip; P226 Scalability to 50 players (planning) |
| [25](prompts/prompts-25_2026-11-30_P233-P236.png) | 2026-11-30 to 12-01 | P233 to P236 |  |

## planning/

Planning prompts are in the pages above (P058, P095, P220, P226). This folder holds the pictures
that plans were approved from.

| Files | What |
|---|---|
| `HubIsland.png`, `ClassesHall.png`, `ShopStall.png`, `CrateStage.png`, `Leaderboard.png`, `AutumnCorner.png`, `Textured_*.png` | Renders from the first hub direction board, made before anything was built |
| `arena-look-*.png` | The look approved for each arena's decor |

The written plans are in [`../docs/planning/`](../docs/planning/).

## development/

Intermediate steps.

| Files | What |
|---|---|
| `rollout-desktop-*.jpg`, `rollout-phone-*.jpg`, `rollout-signs.jpg` | The cartoon UI rolled out across every panel, desktop and phone |
| `art-check-*.jpg`, `icon-board.jpg`, `pack-sheet-*.jpg` | UI art checks and icon sheets |
| `slice-*.jpg` | Shop and chest reveal at the end of a slice |
| `crouch-play-*.jpg` | The re-authored crouch, in play |

## app/

The application. All taken from the real build in Studio play sessions, except the phone capture.

| Files | What |
|---|---|
| `01-spawn.png` to `20-bed-destroyed-notice.png` | Look pass 1 (2026-10-29): the first hub, every panel, the match HUD |
| `hub-look-01` to `13` | The hub town at dusk (2026-11-06) |
| `vault-look-01` to `04` | The Vault |
| `arena-play-*.jpg` | Each of the seven arenas in play (2026-11-09) |
| `gear-look-*.jpg` | Class gear and cards |
| `aiden-phone-hub-v451.png` | My phone on live v451: the layout I rejected (P094) |
| `touch-arc-01.jpg` | The phone touch buttons after Release 1 |
| `icon-512.png`, `thumb-1.png` to `thumb-3.png` | Store icon and thumbnails |
