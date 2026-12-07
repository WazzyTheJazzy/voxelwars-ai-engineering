# Screenshots

## app-window/

577 real captures of the Claude desktop app, from 24 sessions. Start here. The folder has its own
[index](app-window/README.md), which says how they were taken and what they cover.

Three sets of prompt pages: `prompts/` for VoxelWars, `prompts-studio/` for the games before it, and `prompts-laptop/` for the sessions on my second PC. 533 typed prompts in all. `orchestration/` holds the prompts that ran with nobody typing.

## gemini/

Five full-page captures of Gemini chats I used for direction, outside the Claude sessions. Each is the
public share page as it loaded on 2026-12-06; the "Created" date on the page is Gemini's. What each
led, and my 14 prompts in them, are in [`../docs/context/gemini/README.md`](../docs/context/gemini/README.md).

| Capture | Chat created | What it is |
|---|---|---|
| [01](gemini/gemini-01_2026-10-16_ad-prompts.png) | 2026-10-16 | Ad prompts; the "Pumpkin Acres ad campaign" board that started the cast refresh |
| [02](gemini/gemini-02_2026-10-21_rename-heavyweight-harvest.png) | 2026-10-21 | Renaming Giant Pumpkin Weigh-Off; I pick Heavyweight Harvest |
| [03](gemini/gemini-03_2026-10-24_incubator-concepts.png) | 2026-10-24 | Game concepts; I drop the one I liked and ask for another set |
| [04](gemini/gemini-04_2026-10-30_market-data-analysis.png) | 2026-10-30 | Market data on 15 top games |
| [05](gemini/gemini-05_2026-10-31_fishing-prompt-fix.png) | 2026-10-31 | Gemini rewrites my bug prompt for Hooked After Dark; its suggested cause was wrong |

## prompts-laptop/

The 55 prompts I typed on my laptop, 22 October to 2 November 2026, numbered L001 to L055 on 6 pages:
the whole Hype Drop build (L001 to L053) and the start of Hooked After Dark (L054, L055). Exported
from that PC's saved transcripts on 6 December and rendered the same way as the other pages; the text
is in [`../docs/context/prompt-log-laptop.md`](../docs/context/prompt-log-laptop.md). The questions
Claude asked me there, my answers, and the story plan I rejected are in
[`../other-games/hype-drop/docs/decisions/`](../other-games/hype-drop/docs/decisions/).

| Page | Prompts | Notable |
|---|---|---|
| [01](prompts-laptop/laptop-01_2026-10-22_L001-L009.png) | L001 to L009 | Kick-off; "I want to plan everything possible before we start building"; the Meshy budget and the cap of 200 credits |
| [02](prompts-laptop/laptop-02_2026-10-22_L010-L019.png) | L010 to L019 | Meshy key set up without pasting it into chat; handing the Studio import to computer use |
| [03](prompts-laptop/laptop-03_2026-10-22_L020-L029.png) | L020 to L029 | "You have a total limit of 1000" credits; production phases inside the credits left |
| [04](prompts-laptop/laptop-04_2026-10-23_L030-L039.png) | L030 to L039 | Saves; "can I test it?"; asking for cutscenes and picking 11 of the ideas offered |
| [05](prompts-laptop/laptop-05_2026-10-26_L040-L049.png) | L040 to L049 | More character variety; "We need cutscenes, we need a reason the player is djing. Write a story." |
| [06](prompts-laptop/laptop-06_2026-10-27_L050-L055.png) | L050 to L055 | Character picks; "No, keep every agent on its current model."; Hooked After Dark handed in |

## prompts/

All 239 prompts I typed to Claude Code for VoxelWars, in order: P001 to P236 on 25 pages, and three more (P002a, P010a, P037a) on an addendum page. Those three were sent with image attachments and were missed by the first extraction.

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

## prompts-studio/

The 232 prompts for everything outside VoxelWars, 22 September to 28 October 2026, numbered S001 to
S232 on 28 pages. Each is tagged with its game. Rendered the same way as the VoxelWars pages, from
the saved session transcripts; the text is in
[`../docs/context/prompt-log-studio.md`](../docs/context/prompt-log-studio.md).

Not here: prompts from before 22 September. Their transcripts no longer exist; the app's input history keeps five from the night of 21 September, the first being "Read T-Interactive/docs/prompts/phase1-kickoff.md and execute it." and the last "Studio is open now, run the smoke cycle" (both files are in `docs/context/`). The Hype Drop build sessions ran on a second PC; they are in `prompts-laptop/`, below.

| Page | Dates | Prompts | Notable |
|---|---|---|---|
| [01](prompts-studio/studio-01_2026-09-22_S001-S009.png) | 2026-09-22 to 09-24 | S001 to S009 | Studio setup, Hold Fast. S002 Run the smoke cycle; S004 The Hold Fast vision; S005 Limit what can be stolen; S008 All games voxel |
| [02](prompts-studio/studio-02_2026-09-24_S010-S019.png) | 2026-09-24 to 09-25 | S010 to S019 | Hold Fast. S019 Published to the wrong place |
| [03](prompts-studio/studio-03_2026-09-25_S020-S029.png) | 2026-09-25 to 09-26 | S020 to S029 | Hold Fast. S029 Arrows not visible; reference image |
| [04](prompts-studio/studio-04_2026-09-26_S030-S039.png) | 2026-09-26 to 09-27 | S030 to S039 | Hold Fast. S031 An asset library; S032 Blender or Claude Design? |
| [05](prompts-studio/studio-05_2026-09-27_S040-S049.png) | 2026-09-27 to 09-28 | S040 to S049 | Hold Fast. S049 Explain the gameplay first |
| [06](prompts-studio/studio-06_2026-09-28_S050-S058.png) | 2026-09-28 | S050 to S058 | Hold Fast, Hold Fast pitch. S056 Investor pitch deck |
| [07](prompts-studio/studio-07_2026-09-29_S059-S068.png) | 2026-09-29 to 10-06 | S059 to S068 | Hold Fast pitch, Hold Fast.  |
| [08](prompts-studio/studio-08_2026-10-06_S069-S078.png) | 2026-10-06 to 10-08 | S069 to S078 | Hold Fast. S077 Cannons only damage ships |
| [09](prompts-studio/studio-09_2026-10-08_S079-S088.png) | 2026-10-08 to 10-11 | S079 to S088 | Hold Fast, Heavyweight Harvest. S084 Can bots test it?; S088 The one-shot brief (planning) |
| [10](prompts-studio/studio-10_2026-10-11_S089-S095.png) | 2026-10-11 | S089 to S095 | Heavyweight Harvest. S095 UI built for the AI developer |
| [11](prompts-studio/studio-11_2026-10-11_S096-S096.png) | 2026-10-11 | S096 to S096 | Heavyweight Harvest. S096 The handoff prompt for v2 (planning) |
| [12](prompts-studio/studio-12_2026-10-12_S097-S105.png) | 2026-10-12 to 10-15 | S097 to S105 | Heavyweight Harvest, Studio HQ. S100 Space the environment out; S101 Content for months |
| [13](prompts-studio/studio-13_2026-10-15_S106-S113.png) | 2026-10-15 to 10-16 | S106 to S113 | Studio HQ, Heavyweight Harvest. S107 One interface for all projects; S108 More modular |
| [14](prompts-studio/studio-14_2026-10-16_S114-S122.png) | 2026-10-16 to 10-17 | S114 to S122 | Heavyweight Harvest, Studio, Studio tools. S118 Gemini characters look better; S121 Install Meshy; no key in chat |
| [15](prompts-studio/studio-15_2026-10-17_S123-S132.png) | 2026-10-17 to 10-18 | S123 to S132 | Heavyweight Harvest.  |
| [16](prompts-studio/studio-16_2026-10-18_S133-S142.png) | 2026-10-18 to 10-20 | S133 to S142 | Heavyweight Harvest. S136 Push back ads |
| [17](prompts-studio/studio-17_2026-10-20_S143-S152.png) | 2026-10-20 to 10-21 | S143 to S152 | Heavyweight Harvest. S145 Plan the layout first (planning) |
| [18](prompts-studio/studio-18_2026-10-21_S153-S161.png) | 2026-10-21 | S153 to S161 | Heavyweight Harvest, Hype Drop. S153 Custom NPCs through Meshy; S159 Already been made |
| [19](prompts-studio/studio-19_2026-10-21_S162-S171.png) | 2026-10-21 to 10-22 | S162 to S171 | Heavyweight Harvest, Hype Drop. S166 HYPE DROP; keep the gear |
| [20](prompts-studio/studio-20_2026-10-22_S172-S180.png) | 2026-10-22 | S172 to S180 | Heavyweight Harvest. S173 Make pumpkins engaging |
| [21](prompts-studio/studio-21_2026-10-22_S181-S190.png) | 2026-10-22 to 10-23 | S181 to S190 | Heavyweight Harvest.  |
| [22](prompts-studio/studio-22_2026-10-23_S191-S200.png) | 2026-10-23 | S191 to S200 | Heavyweight Harvest. S195 Keep the exaggerated video |
| [23](prompts-studio/studio-23_2026-10-23_S201-S210.png) | 2026-10-23 to 10-24 | S201 to S210 | Heavyweight Harvest. S208 Why wait until the 5th? |
| [24](prompts-studio/studio-24_2026-10-25_S211-S218.png) | 2026-10-25 to 10-26 | S211 to S218 | Heavyweight Harvest. S218 Video rejected |
| [25](prompts-studio/studio-25_2026-10-26_S219-S225.png) | 2026-10-26 | S219 to S225 | Heavyweight Harvest, Studio research. S219 Play notes on feel; S222 Read the retention papers; S223 Lift the monetization limits |
| [26](prompts-studio/studio-26_2026-10-26_S226-S230.png) | 2026-10-26 to 10-27 | S226 to S230 | Heavyweight Harvest, Hype Drop music. S228 Backburner; S229 Music model sheets |
| [27](prompts-studio/studio-27_2026-10-28_S231-S231.png) | 2026-10-28 | S231 to S231 | Hype Drop music. S231 Music batch log (10 of 40 failed) |
| [28](prompts-studio/studio-28_2026-10-28_S232-S232.png) | 2026-10-28 | S232 to S232 | Hype Drop music.  |

## Other games

Each game under [`../other-games/`](../other-games/) has its own `screenshots/` folder.

| Folder | What |
|---|---|
| `other-games/heavyweight-harvest/screenshots/` | The live store page, UI previews, walkthrough and play captures, my play notes of 26 October, and `meshy-voxelized/`: the AI-generated characters after being rebuilt as voxel models |
| `other-games/hold-fast/screenshots/` | Captures by cycle (tutorial trail, ship, panels) and `voxel-kit-renders/`: 50 code-generated voxel models |
| `other-games/hype-drop/screenshots/` | `gameplay/`, `meshy-concepts/` (AI concept sheets for stage gear, the DJ and the crowd), `meshy-images/`, `boards/` |
| `other-games/hooked-after-dark/screenshots/` | Icon, thumbnails and asset renders |

## interactions/

54 exchanges: one of my prompts with the reply Claude closed the turn with, and how much work came
between them (tool calls, subagents launched). These are the prompts that carried direction. Every
exchange, 473 in all, is in [`../docs/context/interaction-log.md`](../docs/context/interaction-log.md)
as text. Replies longer than 5,200 characters are cut and say so.

| Exchange | Date | Game | Work between prompt and reply |
|---|---|---|---|
| [P001](interactions/exchange-P001_2026-10-28.png) | 2026-10-28 | VoxelWars | 6 tool calls |
| [P005](interactions/exchange-P005_2026-10-28.png) | 2026-10-28 | VoxelWars | 2 tool calls, 1 subagents |
| [P012](interactions/exchange-P012_2026-10-29.png) | 2026-10-29 | VoxelWars | 16 tool calls |
| [P023](interactions/exchange-P023_2026-10-29.png) | 2026-10-29 | VoxelWars | 13 tool calls, 1 subagents |
| [P027](interactions/exchange-P027_2026-10-30.png) | 2026-10-30 | VoxelWars | 10 tool calls, 1 subagents |
| [P034](interactions/exchange-P034_2026-11-02.png) | 2026-11-02 | VoxelWars | 172 tool calls, 13 subagents |
| [P036](interactions/exchange-P036_2026-11-03.png) | 2026-11-03 | VoxelWars | 208 tool calls, 6 subagents |
| [P039](interactions/exchange-P039_2026-11-04.png) | 2026-11-04 | VoxelWars | 79 tool calls |
| [P041](interactions/exchange-P041_2026-11-04.png) | 2026-11-04 | VoxelWars | 34 tool calls |
| [P044](interactions/exchange-P044_2026-11-04.png) | 2026-11-04 | VoxelWars | 84 tool calls |
| [P051](interactions/exchange-P051_2026-11-05.png) | 2026-11-05 | VoxelWars | 10 tool calls |
| [P058](interactions/exchange-P058_2026-11-06.png) | 2026-11-06 | VoxelWars | 160 tool calls, 6 subagents |
| [P061](interactions/exchange-P061_2026-11-07.png) | 2026-11-07 | VoxelWars | 91 tool calls, 4 subagents |
| [P067](interactions/exchange-P067_2026-11-07.png) | 2026-11-07 | VoxelWars | 68 tool calls, 1 subagents |
| [P071](interactions/exchange-P071_2026-11-09.png) | 2026-11-09 | VoxelWars | 35 tool calls, 6 subagents |
| [P089](interactions/exchange-P089_2026-11-10.png) | 2026-11-10 | VoxelWars | 3 tool calls |
| [P095](interactions/exchange-P095_2026-11-10.png) | 2026-11-10 | VoxelWars | 28 tool calls, 4 subagents |
| [P097](interactions/exchange-P097_2026-11-10.png) | 2026-11-10 | VoxelWars | 136 tool calls |
| [P102](interactions/exchange-P102_2026-11-11.png) | 2026-11-11 | VoxelWars | 14 tool calls |
| [P163](interactions/exchange-P163_2026-11-14.png) | 2026-11-14 | VoxelWars | 65 tool calls, 2 subagents |
| [P167](interactions/exchange-P167_2026-11-15.png) | 2026-11-15 | VoxelWars | 33 tool calls, 4 subagents |
| [P210](interactions/exchange-P210_2026-11-22.png) | 2026-11-22 | VoxelWars | 26 tool calls |
| [P216](interactions/exchange-P216_2026-11-22.png) | 2026-11-22 | VoxelWars | 47 tool calls, 5 subagents |
| [P220](interactions/exchange-P220_2026-11-23.png) | 2026-11-23 | VoxelWars | 240 tool calls, 10 subagents |
| [P225](interactions/exchange-P225_2026-11-24.png) | 2026-11-24 | VoxelWars | 21 tool calls, 1 subagents |
| [P226](interactions/exchange-P226_2026-11-24.png) | 2026-11-24 | VoxelWars | 22 tool calls, 3 subagents |
| [S004](interactions/exchange-S004_2026-09-23.png) | 2026-09-23 | Hold Fast | 5 tool calls |
| [S005](interactions/exchange-S005_2026-09-23.png) | 2026-09-23 | Hold Fast | 21 tool calls |
| [S008](interactions/exchange-S008_2026-09-24.png) | 2026-09-24 | Hold Fast | 59 tool calls |
| [S019](interactions/exchange-S019_2026-09-25.png) | 2026-09-25 | Hold Fast | 1 tool calls |
| [S029](interactions/exchange-S029_2026-09-26.png) | 2026-09-26 | Hold Fast | 20 tool calls, 1 subagents |
| [S031](interactions/exchange-S031_2026-09-26.png) | 2026-09-26 | Hold Fast | 12 tool calls |
| [S032](interactions/exchange-S032_2026-09-26.png) | 2026-09-26 | Hold Fast | 1 tool calls |
| [S049](interactions/exchange-S049_2026-09-28.png) | 2026-09-28 | Hold Fast | 9 tool calls |
| [S084](interactions/exchange-S084_2026-10-09.png) | 2026-10-09 | Hold Fast | 0 tool calls |
| [S088](interactions/exchange-S088_2026-10-11.png) | 2026-10-11 | Heavyweight Harvest | 80 tool calls, 5 subagents |
| [S095](interactions/exchange-S095_2026-10-11.png) | 2026-10-11 | Heavyweight Harvest | 23 tool calls |
| [S096](interactions/exchange-S096_2026-10-11.png) | 2026-10-11 | Heavyweight Harvest | 1080 tool calls, 33 subagents |
| [S100](interactions/exchange-S100_2026-10-13.png) | 2026-10-13 | Heavyweight Harvest | 876 tool calls, 22 subagents |
| [S101](interactions/exchange-S101_2026-10-15.png) | 2026-10-15 | Heavyweight Harvest | 82 tool calls, 2 subagents |
| [S107](interactions/exchange-S107_2026-10-15.png) | 2026-10-15 | Studio HQ | 21 tool calls |
| [S108](interactions/exchange-S108_2026-10-15.png) | 2026-10-15 | Studio HQ | 6 tool calls |
| [S118](interactions/exchange-S118_2026-10-17.png) | 2026-10-17 | Heavyweight Harvest | 490 tool calls, 8 subagents |
| [S136](interactions/exchange-S136_2026-10-18.png) | 2026-10-18 | Heavyweight Harvest | 9 tool calls, 1 subagents |
| [S145](interactions/exchange-S145_2026-10-20.png) | 2026-10-20 | Heavyweight Harvest | 27 tool calls, 2 subagents |
| [S153](interactions/exchange-S153_2026-10-21.png) | 2026-10-21 | Heavyweight Harvest | 24 tool calls |
| [S159](interactions/exchange-S159_2026-10-21.png) | 2026-10-21 | Hype Drop | 8 tool calls |
| [S166](interactions/exchange-S166_2026-10-21.png) | 2026-10-21 | Hype Drop | 11 tool calls, 1 subagents |
| [S173](interactions/exchange-S173_2026-10-22.png) | 2026-10-22 | Heavyweight Harvest | 9 tool calls, 4 subagents |
| [S208](interactions/exchange-S208_2026-10-24.png) | 2026-10-24 | Heavyweight Harvest | 19 tool calls, 3 subagents |
| [S219](interactions/exchange-S219_2026-10-26.png) | 2026-10-26 | Heavyweight Harvest | 18 tool calls |
| [S222](interactions/exchange-S222_2026-10-26.png) | 2026-10-26 | Studio research | 18 tool calls |
| [S223](interactions/exchange-S223_2026-10-26.png) | 2026-10-26 | Studio research | 2 tool calls |
| [S228](interactions/exchange-S228_2026-10-26.png) | 2026-10-26 | Heavyweight Harvest | 12 tool calls |

## decisions/

78 sets of questions Claude put to me with options and a recommendation, and what I chose, D001 to
D078 on 17 pages. The same choices as text, with each option lettered and my pick marked, are in [`../docs/decision-log.md`](../docs/decision-log.md). This is where much of my direction went: I often overruled the
recommended option. These answers are not in the prompt pages, because they were clicked or typed
into a question card, not sent as a chat message.

## planning/

| Files | What |
|---|---|
| [`plan-01_2026-09-25_hold-fast-top-30-voxel-assets-to-add.png`](planning/plan-01_2026-09-25_hold-fast-top-30-voxel-assets-to-add.png) | Hold Fast: top 30 voxel assets to add |
| [`plan-02_2026-09-28_plan-expand-hold-fast-s-content-roadmap.png`](planning/plan-02_2026-09-28_plan-expand-hold-fast-s-content-roadmap.png) | Plan: expand Hold Fast's content roadmap |
| [`plan-03_2026-10-06_cycle-16-plan-hold-fast-m5b2-party-routing-dark-on-live-serv.png`](planning/plan-03_2026-10-06_cycle-16-plan-hold-fast-m5b2-party-routing-dark-on-live-serv.png) | Cycle 16 plan: Hold Fast M5b2 Party routing (dark on live servers) |
| [`plan-04_2026-10-11_one-shot-game-giant-pumpkin-build-it-and-make-it-public-in-o.png`](planning/plan-04_2026-10-11_one-shot-game-giant-pumpkin-build-it-and-make-it-public-in-o.png) | One-shot game "Giant Pumpkin": build it and make it Public in one session |
| [`plan-05_2026-10-29_voxelwars-hub-meta-systems-assets-and-ui.png`](planning/plan-05_2026-10-29_voxelwars-hub-meta-systems-assets-and-ui.png) | VoxelWars hub, meta systems, assets and UI (revision 2 of 2 I was shown) |
| [`plan-06_2026-11-03_voxelwars-cartoon-ui-and-reward-moments.png`](planning/plan-06_2026-11-03_voxelwars-cartoon-ui-and-reward-moments.png) | VoxelWars: cartoon UI and reward moments (revision 2 of 2 I was shown) |
| [`plan-07_2026-11-04_voxelwars-play-fixes-training-arena-and-the-quality-round.png`](planning/plan-07_2026-11-04_voxelwars-play-fixes-training-arena-and-the-quality-round.png) | VoxelWars: play fixes, Training arena, and the quality round |
| [`plan-08_2026-11-05_voxelwars-slice-5-the-autumn-dusk-hub-up-to-the-look-check-g.png`](planning/plan-08_2026-11-05_voxelwars-slice-5-the-autumn-dusk-hub-up-to-the-look-check-g.png) | VoxelWars Slice 5: the autumn dusk hub, up to the look check (Gate B) (revision 2 of 2 I was shown) |
| [`plan-09_2026-11-06_voxelwars-hub-v3-a-town-twice-as-wide-with-walk-in-buildings.png`](planning/plan-09_2026-11-06_voxelwars-hub-v3-a-town-twice-as-wide-with-walk-in-buildings.png) | VoxelWars hub v3: a town twice as wide, with walk-in buildings |
| [`plan-10_2026-11-07_voxelwars-slices-6-and-7-together-match-maps-blender-class-g.png`](planning/plan-10_2026-11-07_voxelwars-slices-6-and-7-together-match-maps-blender-class-g.png) | VoxelWars: Slices 6 and 7 together (match maps + Blender class gear), as ultracode workflows (revision 4 of 4 I was shown) |
| [`plan-11_2026-11-09_voxelwars-bots-fix-blender-items-and-cosmetics-16-monetizati.png`](planning/plan-11_2026-11-09_voxelwars-bots-fix-blender-items-and-cosmetics-16-monetizati.png) | VoxelWars: bots fix, Blender items and cosmetics, 16+ monetization |
| [`plan-12_2026-11-10_voxelwars-touch-combat-bed-wars-bridging-crouch-fix-dressing.png`](planning/plan-12_2026-11-10_voxelwars-touch-combat-bed-wars-bridging-crouch-fix-dressing.png) | VoxelWars: touch combat, Bed Wars bridging, crouch fix, dressing room and the full cosmetics revamp (revision 3 of 3 I was shown) |
| [`plan-13_2026-11-23_voxelwars-release-3-block-game-physics-and-what-makes-each-m.png`](planning/plan-13_2026-11-23_voxelwars-release-3-block-game-physics-and-what-makes-each-m.png) | VoxelWars Release 3: block-game physics, and what makes each mode fun (revision 6 of 6 I was shown) |
| [`plan-14_2026-11-24_voxelwars-release-4-50-player-servers-no-one-left-waiting-ma.png`](planning/plan-14_2026-11-24_voxelwars-release-4-50-player-servers-no-one-left-waiting-ma.png) | VoxelWars Release 4: 50-player servers, no one left waiting, maps fitted to the new movement (revision 3 of 3 I was shown) |
| `HubIsland.png`, `ClassesHall.png`, `ShopStall.png`, `CrateStage.png`, `Leaderboard.png`, `AutumnCorner.png`, `Textured_*.png` | Renders from the first hub direction board, made before anything was built |
| `arena-look-*.png` | The look approved for each arena's decor |

Each plan was built with Claude in plan mode from my request and approved by me before any build.
The images show the first 9,000 characters; the full text is in
[`../docs/planning/approved-plans/`](../docs/planning/approved-plans/). Planning prompts of mine
are P058, P095, P220, P226 and S088, S096, S145.

## orchestration/

Prompts built from my direction that started or steered work without me typing. The thought came from
me (I asked for them, approved them or set the rule they follow) and Claude supplied the words. The page
headers say "written by Claude", which is the wording only. Text in
[`../docs/context/orchestration-prompts/`](../docs/context/orchestration-prompts/).

| Files | What |
|---|---|
| `scheduled-task-01` | The standing prompt the scheduler ran 44 times (17 October to 22 November) to keep the HQ page in step |
| `wakeups-01` to `13` | 38 prompts the Game Master scheduled for itself: usage guards, season openings, checks after a publish |
| `briefs-01` to `06` | The briefs that opened six side sessions, each started when I approved it |
| `messages-01` to `14` | 19 messages one session sent another |

Seven typed prompts found on a second pass (A001 to A007, most typed inside side sessions) are on
[`prompts/prompts-27_addendum-01_2026-10-22_A001-A007.png`](prompts/prompts-27_addendum-01_2026-10-22_A001-A007.png).

## delegation/

Nine prompts written by the orchestrator (Claude) for its subagents, one per agent role. I did not
write these; they show what my short prompts were expanded into. The list of all 1,281 is in
[`../docs/context/delegation-prompts/all-delegations.md`](../docs/context/delegation-prompts/all-delegations.md).

| Agent | Date | Task | Characters |
|---|---|---|---|
| [roblox-architect](delegation/delegation_roblox-architect_2026-11-12.png) | 2026-11-12 | K2 amendment: unlock text and walkthrough | 5285 |
| [luau-scripter](delegation/delegation_luau-scripter_2026-11-16.png) | 2026-11-16 | Slice 11 step 3 prep | 5343 |
| [luau-reviewer](delegation/delegation_luau-reviewer_2026-11-15.png) | 2026-11-15 | Review FEEL fix round 2 | 4906 |
| [world-builder](delegation/delegation_world-builder_2026-11-03.png) | 2026-11-03 | Build the vault room | 3211 |
| [ui-designer](delegation/delegation_ui-designer_2026-11-12.png) | 2026-11-12 | Judge class card start-item tiles | 3259 |
| [experience-designer](delegation/delegation_experience-designer_2026-11-15.png) | 2026-11-15 | Slice 11 step 1 freeze | 3573 |
| [roblox-playtester](delegation/delegation_roblox-playtester_2026-11-16.png) | 2026-11-16 | FEEL final regressions | 3924 |
| [computer-player](delegation/delegation_computer-player_2026-11-21.png) | 2026-11-21 | Release 2 walkthrough and C125 | 3436 |
| [roblox-publisher](delegation/delegation_roblox-publisher_2026-10-10.png) | 2026-10-10 | Stage cycle 19 (expect Path B block) | 3528 |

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
| `live-2026-12-06_01` to `09` | Taken the day the game went public, in a Studio play session: hub, mode picker, classes, Bed Wars, Duels result, Sky Wars, Murder Mystery, the dressing room and effects. These are the pictures at the top of the main README |
| `r4-wave-a_*.jpg` | Four arena captures from the Release 4 test sessions (2026-11-30), the newest pictures of the build that is live |
| `aiden-phone-hub-v451.png` | My phone on live v451: the layout I rejected (P094) |
| `touch-arc-01.jpg` | The phone touch buttons after Release 1 |
| `icon-512.png`, `thumb-1.png` to `thumb-3.png` | Store icon and thumbnails |
