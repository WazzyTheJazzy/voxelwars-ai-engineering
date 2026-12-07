# VoxelWars, and the studio that built it

**Final project, AI-Assisted Software Engineering.**

The application is **VoxelWars**, a complete Roblox game for PC and phone. It is the fourth game I
built by directing a team of AI agents through every stage of the software life cycle. The three
before it are in this repository too, because they are where the method was worked out: each one
failed in a way that changed how the next was built.

| | |
|---|---|
| Application | **VoxelWars** ([play it on Roblox](https://www.roblox.com/games/102398406188704/VoxelWars)): a voxel minigame network on Roblox. Six modes, bots, a hub town, a saved account, a store |
| VoxelWars size | 166 Luau scripts, 159,272 lines (about 40% is test code) in the working copy; 500 commits, 28 Oct to 1 Dec 2026. The public version, v806, has 163 scripts and is here as a place file: [`build/`](build/) |
| The other games | [Hold Fast](other-games/hold-fast/), [Heavyweight Harvest](other-games/heavyweight-harvest/) (public: [play it on Roblox](https://www.roblox.com/games/94361761899405/Heavyweight-Harvest)), [Hype Drop](other-games/hype-drop/), [Hooked After Dark](other-games/hooked-after-dark/) |
| All four agent-built games | 323 scripts, about 289,000 lines, 22 Sep to 1 Dec 2026 |
| My prompts | 533 typed, every one shown in [`screenshots/`](screenshots/); plus the scheduled, session-start and delegation prompts that ran without me typing |
| AI tools | Five Claude models in ten agent roles, plus Meshy, Nano Banana 2, Blender, a local music model, Gemini and five tool bridges (section 3) |
| AI work records | About 1,850 agent reports and gate results across the four games |

[![VoxelWars: the town hub, where every player arrives](screenshots/app/live-2026-12-06_01-hub-arrival.jpg)](https://www.roblox.com/games/102398406188704/VoxelWars)

<sub>The town hub. Click the picture to play. All nine pictures here were taken on 6 December 2026, the day the game went public, in a play session of the current build in Roblox Studio.</sub>

<table>
<tr>
<td width="50%"><a href="screenshots/app/live-2026-12-06_03-mode-picker.jpg"><img src="screenshots/app/live-2026-12-06_03-mode-picker.jpg" alt="PLAY: six modes, and bots fill every match"></a><br><sub>PLAY: six modes, and bots fill every match</sub></td>
<td width="50%"><a href="screenshots/app/live-2026-12-06_02-classes.jpg"><img src="screenshots/app/live-2026-12-06_02-classes.jpg" alt="Eight classes, each with a kit"></a><br><sub>Eight classes, each with a kit</sub></td>
</tr>
<tr>
<td width="50%"><a href="screenshots/app/live-2026-12-06_04-bedwars.jpg"><img src="screenshots/app/live-2026-12-06_04-bedwars.jpg" alt="Bed Wars: my home isle and the item shop"></a><br><sub>Bed Wars: my home isle and the item shop</sub></td>
<td width="50%"><a href="screenshots/app/live-2026-12-06_06-skywars.jpg"><img src="screenshots/app/live-2026-12-06_06-skywars.jpg" alt="Sky Wars: loot your chest, then the centre isle"></a><br><sub>Sky Wars: loot your chest, then the centre isle</sub></td>
</tr>
<tr>
<td width="50%"><a href="screenshots/app/live-2026-12-06_07-murder-mystery.jpg"><img src="screenshots/app/live-2026-12-06_07-murder-mystery.jpg" alt="Murder Mystery in the manor (the murderer got me)"></a><br><sub>Murder Mystery in the manor (the murderer got me)</sub></td>
<td width="50%"><a href="screenshots/app/live-2026-12-06_05-duels-result.jpg"><img src="screenshots/app/live-2026-12-06_05-duels-result.jpg" alt="Duels: the result screen after losing to a bot"></a><br><sub>Duels: the result screen after losing to a bot</sub></td>
</tr>
<tr>
<td width="50%"><a href="screenshots/app/live-2026-12-06_08-locker.jpg"><img src="screenshots/app/live-2026-12-06_08-locker.jpg" alt="The dressing room: skins, hats, capes on my character"></a><br><sub>The dressing room: skins, hats, capes on my character</sub></td>
<td width="50%"><a href="screenshots/app/live-2026-12-06_09-locker-effects.jpg"><img src="screenshots/app/live-2026-12-06_09-locker-effects.jpg" alt="Effects: an Emerald Dust trail, live as I move"></a><br><sub>Effects: an Emerald Dust trail, live as I move</sub></td>
</tr>
</table>

## Grade this in ten minutes

One link per rubric line, each to the strongest single piece of evidence.

| Rubric line | Open this | What you will see |
|---|---|---|
| **Prompt Quality** | [`docs/best-prompts.md`](docs/best-prompts.md) | My twelve best prompts in full, what each was doing, what came of it, and three that failed |
| Prompt Quality, iteration | [`docs/prompt-engineering.md`](docs/prompt-engineering.md), section 2 | A prompt rewritten after a bad result, word for word, and how "continue" became a handoff brief |
| **Engineering Rigor** | [`docs/testing.md`](docs/testing.md), sections 10 and 11 | Ten defects the tests caught, then where testing failed |
| Engineering Rigor, security | [`docs/security.md`](docs/security.md), section 4 | What code review found in AI-written code, and what was done about each finding |
| **AI Orchestration** | [Section 3](#3-ai-models-and-tools-used) below | Every model and tool, what it was for, what shipped, and the evidence for each claim |
| AI Orchestration, in practice | [`screenshots/delegation/`](screenshots/delegation/), [`screenshots/orchestration/`](screenshots/orchestration/) | The prompts the orchestrator wrote for its nine specialist agents; the scheduled task, wake-ups and session briefs that ran work with nobody typing |
| **System Completeness** | [`docs/submission-checklist.md`](docs/submission-checklist.md) | Every assignment line, where it is met, and every gap stated plainly |
| **Critical Reflection** | [Section 4](#4-ai-engineering-analysis) and [Section 5](#5-engineering-reflection) below | 16 AI failures, 17 times I overruled it, and what I would change |
| **Play it** | [VoxelWars on Roblox](https://www.roblox.com/games/102398406188704/VoxelWars); also [Heavyweight Harvest](https://www.roblox.com/games/94361761899405/Heavyweight-Harvest) | The submitted application, public since 6 December 2026 (version 806), and the earlier public game. Both need a Roblox account; Roblox limits new games to players 16 and over |
| The real thing | [`screenshots/app-window/`](screenshots/app-window/) and [`screenshots/app/`](screenshots/app/) | 577 captures of the actual Claude sessions; the game itself |

## Where to find each required item

| Requirement | Where |
|---|---|
| Source code | VoxelWars: [`src/`](src/) (my working copy of 1 December), [`studio-build/`](studio-build/), [`tools/`](tools/). Other games: [`other-games/`](other-games/) |
| A build of the application | [`build/VoxelWars-v806.rbxl`](build/VoxelWars-v806.rbxl): the public version as one Roblox place file, downloaded from Roblox. What it holds and how it was checked: [`build/README.md`](build/README.md) |
| 1. Project planning | [`docs/project-plan.md`](docs/project-plan.md), [`docs/planning/`](docs/planning/) |
| 2. Requirements, personas, user stories | [`docs/requirements.md`](docs/requirements.md) |
| 3. System and UI design | [`docs/architecture.md`](docs/architecture.md), [`docs/architecture/`](docs/architecture/) |
| 4. Implementation and iterations | Section 2 below; [`docs/project-plan.md`](docs/project-plan.md) section 6; [`other-games/README.md`](other-games/README.md) |
| 5. Testing | [`docs/testing.md`](docs/testing.md), [`src/ServerStorage/VoxelTest/`](src/ServerStorage/VoxelTest/), [`tools/pipeline/tests/`](tools/pipeline/tests/) |
| 6. Documentation | This file and [`docs/`](docs/) |
| Security | [`docs/security.md`](docs/security.md) |
| AI context files | [`CLAUDE.md`](CLAUDE.md), [`.claude/agents/`](.claude/agents/), [`docs/context/`](docs/context/) |
| Every prompt, word for word | [`screenshots/prompts/`](screenshots/prompts/) (VoxelWars, P001 to P236) and [`screenshots/prompts-studio/`](screenshots/prompts-studio/) (the other games, S001 to S232), [`screenshots/prompts-laptop/`](screenshots/prompts-laptop/) (my laptop, L001 to L055), and seven found on a second pass (A001 to A007, the last page in `screenshots/prompts/`). 533 in all. Index: [`screenshots/README.md`](screenshots/README.md) |
| **Real screenshots of the Claude app** | [`screenshots/app-window/`](screenshots/app-window/): 577 captures of the actual app window across 24 sessions, showing my prompts and the replies as the app draws them |
| Prompts with the AI's replies | [`screenshots/interactions/`](screenshots/interactions/): 54 key exchanges. All 473 as text: [`docs/context/interaction-log.md`](docs/context/interaction-log.md) |
| Planning screenshots | [`screenshots/planning/`](screenshots/planning/): the 14 plans I approved. [`screenshots/decisions/`](screenshots/decisions/) and [`docs/decision-log.md`](docs/decision-log.md): 78 sets of options the AI put to me, with my answers |
| Prompts built for the specialist agents, from my requests | [`screenshots/delegation/`](screenshots/delegation/), [`docs/context/delegation-prompts/`](docs/context/delegation-prompts/) |
| Prompts that ran on a schedule or opened a session | [`screenshots/orchestration/`](screenshots/orchestration/), [`docs/context/orchestration-prompts/`](docs/context/orchestration-prompts/) |
| My best prompts, in full | [`docs/best-prompts.md`](docs/best-prompts.md) |
| How prompts were improved; course practices | [`docs/prompt-engineering.md`](docs/prompt-engineering.md) |
| Test run output | [`docs/test-results/`](docs/test-results/): 967 checks, 0 failures, 2026-12-06 |
| Application screenshots | [`screenshots/app/`](screenshots/app/); each other game has its own `screenshots/` |
| Requirement-by-requirement checklist | [`docs/submission-checklist.md`](docs/submission-checklist.md) |
| AI mistakes, corrections, rejections | Section 4 below. Cited records: [VoxelWars](docs/ai-engineering-evidence.md), [the other games](docs/ai-engineering-evidence-studio.md) |

---

## 1. Project overview

**Name:** VoxelWars, by T-Interactive (my one-person studio).

**Purpose.** A new multiplayer game on Roblox has no players, so nobody can start a match. VoxelWars
is a set of six block-building PvP minigames where a match always starts: server-side bots, always
labelled `[BOT]`, fill any empty seat and play by the same server rules as people. Matches pay into
a saved account that the player spends in a walk-in hub town.

**Main features**

- Six modes in one place: Bed Wars, Sky Wars, Duels, TNT Run, Spleef, Murder Mystery; plus a
  Training arena.
- Block placing and breaking on a voxel grid; sword, bow, TNT, knockback, crits, fall damage.
- Bots that queue, path, fight and bridge, at most 16 a server.
- A saved account: Gold, Gems, XP, classes, upgrades, chests with shown odds, an Index, leaderboards.
- A hub town with six buildings the player walks into, and statues that join a queue.
- A dressing room with 38 hand-modelled hats, capes and outfits, and Class Kits.
- Phone support: touch controls, bridge assist, a phone layout held to a measured budget.
- A store: five Gem products and three passes, nothing above about $5, one receipt handler.

**Originality.** VoxelWars is in a crowded genre and I chose it knowing that. The architect agent's
own originality check came back RISK against the largest Bed Wars game on Roblox, and the blueprint
records that the risk "follows from Aiden's genre choice". What is taken from the block-game PvP
genre is mechanics: grid building, beds, bridging, knockback, a hold-to-draw bow. What is mine is
the answer to the empty-server problem (honest, server-owned bots that fill any seat and obey the
same rules), the walk-in hub town and account layer, all code, all models, the names and the
branding. From Release 3 the written rule is "no Minecraft name, logo, textures, mobs, sounds or
music, and no borrowed upgrade names". Review found two borrowed names after that: one block was
renamed, and one item name is still in a mode description and is listed as open. One
early item is not clean: a starter skin and item look came from a reference pack; I was told the
takedown risk and accepted it, and I would not make that choice again. The other games started
from references too (my first Hold Fast prompt says "Sea of Thieves clone"), and each time the
first thing the AI did was check what already existed: two Hype Drop pitches were dropped because
they were already on Roblox.

**Running it.** VoxelWars is a Roblox place, so it runs inside Roblox, not from a clone of this
repository. The live build is v806, and the experience has been public since 6 December 2026:
[play VoxelWars](https://www.roblox.com/games/102398406188704/VoxelWars). Roblox limits new games to
players aged 16 and over until they reach 100 highly engaged players, so a grader needs a Roblox
account of that age. Heavyweight Harvest, the second game, is also public. The screenshots in
[`screenshots/app/`](screenshots/app/) are of the real VoxelWars build, taken in play sessions.
The public build is also in this repository as one file, [`build/VoxelWars-v806.rbxl`](build/VoxelWars-v806.rbxl),
which opens in Roblox Studio; [`build/README.md`](build/README.md) says what does and does not work from it.
What does run from a clone is the tooling: `node tools/pipeline/tests/gates.test.mjs` and the other
test files in that folder.

| | | |
|---|---|---|
| ![Bed Wars](screenshots/app/arena-play-bedwars.jpg) | ![Sky Wars](screenshots/app/arena-play-skywars.jpg) | ![Classes hall](screenshots/app/hub-look-04-classes.jpg) |
| Bed Wars | Sky Wars | The Classes hall |
| ![Shop panel](screenshots/app/14-panel-shop.png) | ![Chest odds](screenshots/app/15-panel-crates-odds.png) | ![The Vault](screenshots/app/vault-look-03-chests.jpg) |
| Shop | Chest odds shown before opening | The Vault |

**The games before it.** Details and what each taught are in
[`other-games/README.md`](other-games/README.md).

| Game | Dates (2026) | Reached | The failure that changed the method |
|---|---|---|---|
| Hold Fast | Sep 23 to Oct 10 | Playable, 19 cycles, 13 private versions, never public | A correct process that never shipped |
| Heavyweight Harvest | Oct 10 to Oct 26 | **Public** since Oct 11; 21 published versions | Every gate passed and the UI was built for the AI, not the player |
| Hype Drop | Oct 21 to Oct 28 | Playable, private | Generated music ran the GPU out of memory |
| Hooked After Dark | Nov 2 | 52 of 52 headless tests, never run in the engine | Tests outside the engine prove less than they seem to |
| **VoxelWars** | Oct 28 to Dec 1 | Live v806, 17 published versions | |

Before these, from June to September, I published three small games, the largest a reskin of a
purchased kit, and built a fourth that never went live. None found players. Their notes are in
[`docs/project-records/earlier-games/`](docs/project-records/earlier-games/); their code is not
here because it contains third-party kit source.

---

## 2. Architecture summary

Full version: [`docs/architecture.md`](docs/architecture.md).

**Technologies.** Roblox and Luau (`--!strict` on every script). Roblox Studio driven through the
Roblox Studio MCP server. Git, with every Studio script dumped, hash-checked and committed as a
file. Roblox DataStore for saves. A custom Node tool ("Foreman") plus Selene and StyLua for static
checks. Blender and Python scripts for models, animation and icons.

**Structure.**

```
ReplicatedStorage/Shared   28 modules   Config, MetaConfig, Theme, Net (all 43 remotes), data
ServerScriptService/Server 60 modules   Main, 37 Services, 7 Modes, 11 Bots files, Participant, RateLimiter
StarterPlayer              57 modules   ClientMain, 55 Controllers (HUD, menus, input, camera, audio, cosmetics)
ServerStorage/VoxelTest    21 modules   test harnesses, loaded only in Studio
```

**Design decisions that mattered**

| Decision | Why |
|---|---|
| The server decides everything saved or scored | A Roblox client can be modified; see [`docs/security.md`](docs/security.md) |
| A bot is a server-owned `Participant`, the same type as a player | Bots cannot cheat, and every bot match exercises the real rules |
| One module owns the save; writes are operations replayed in one `UpdateAsync` | The first build's whole-profile `SetAsync` was a HIGH review finding |
| One place for all modes | Teleports cost 5 to 15 s and cannot be tested in Studio |
| Every new feature sits behind a switch that is on only in Studio | A Roblox place cannot be branched, and I may publish at any time |
| Studio is the source of truth, mirrored to git | The agents work in Studio; the mirror gives every AI edit a diff |
| All tunables are config rows | New content is a row, not a new system |

**How the implementation evolved.** The first version came out of a chat session as 27 scripts that
looked finished. The studio's reviewer found 19 issues in it the same day. From there:

| Iteration | What changed | Live |
|---|---|---|
| Review fix round 1 | 19 fixes: rate limits, server checks, safe saves, strict typing | |
| Bots | 13 new scripts, checks C01 to C19 | |
| Hub and account | Economy, chests, store; first publish | v53 |
| Fidelity, cartoon UI, 3D icons | The look, three rounds | |
| Polish slices 1 to 7 | Controls, bow, motion, audio, the town, the Vault, arena decor, gear | v447, v451 |
| Release 1 "Controls" | Phone touch buttons, bridging, crouch | v488 |
| Release 2 "Wardrobe" | Dressing room, 38 wearables, effects, kits, save format v4 | v746 to v757 |
| Release 3 | Knockback, crits, fall damage, Bed Wars upgrades, TNT | v771 to v787 |
| Release 4 Wave A | Scale to 60 players a server | v806 |

Seventeen published versions are on record. The dated timeline with commit hashes is in
[`docs/project-plan.md`](docs/project-plan.md).

**How the process evolved**, across the games, is the larger iteration:

| Stage | Process | What forced the change |
|---|---|---|
| June to August | I led; a kit reskin with Claude applying fixes | Kit exploits; no players |
| August | A CI tool (Foreman) and an unattended weekly run | A build shipped pitch black; a green test suite ran on a server that never started |
| Sep 21 | An orchestrator and nine specialist agents; one cycle per run; every claim checked in Studio | I wanted "name a genre, get a game" |
| Hold Fast | Design rounds checked by adversarial verifiers; stage proof by fingerprint; slices shipped switched off | Blueprints drifted; "published" twice did not reach the stage |
| Oct 10 | One-shot mode: cut scope and design rounds, never verification | 19 cycles and nothing public |
| Oct 11 | A tenth agent for the player's experience; boards I pick from; "fresh eyes" and "blind play" gates | The UI was built for the AI |
| Oct 12 on | Review board first, clean-up last; read the published version every time | I press Publish the moment it looks ready |
| Oct 24 on | Parallel agents budgeted against the weekly limit | A 38-hour stop |
| VoxelWars | Per-feature switches; a feature that fails its check twice ships off; control-first tests | My deadline; tests that could not fail |

---

## 3. AI models and tools used

"Evidence" says what the claim rests on. *Recorded* means files in this repository. *Transcripts*
means tool calls counted in the saved Claude Code sessions on 2026-12-06. *Prompt only* means I
used it and said so in a prompt, but its output is not in the repository. *My account* means I am
stating it from memory and nothing in the repository records it.

### Language models

| Model | Role | Used on | Evidence |
|---|---|---|---|
| **Claude Opus 5.5** | The orchestrator ("Game Master") in every session; and the subagents `roblox-architect`, `luau-scripter`, `luau-reviewer`, `experience-designer` | All games | Recorded: 1,161 of 1,172 commit trailers. Transcripts: about 270,000 subagent turns |
| **Claude Sonnet 5 and 5.5** | Subagents `world-builder`, `ui-designer`, `roblox-playtester`, `computer-player`, `roblox-publisher` | All games | Recorded: agent files. Transcripts: about 77,000 subagent turns |
| **Claude Haiku** | `luau-notes`, the shared reference agent | Studio | Recorded: agent file. I found no record of it being called as an agent; the others read its file |
| **Claude Opus 5, Fable 5.1, Fable 5.2** | Side sessions: the studio dashboard, a store page, assembling this submission | Studio | Recorded: commit trailers |
| **Claude (claude.ai chat)** | The first VoxelWars build, 27 scripts, in one conversation | VoxelWars | Recorded: prompt P001 and the 27-script backup the reviewer then tore apart |
| **Gemini** | My second opinion and a decision-maker on direction. I used it myself, outside the Claude sessions. When a game got a large overhaul, Gemini often led it: I worked the new direction out with Gemini first, then brought it to Claude to build. See "Gemini's part" below | Heavyweight Harvest, VoxelWars, Hooked After Dark | Recorded: five chats captured in `screenshots/gemini/`, and prompt S118. Anything beyond those is my account |

### Generative media

| Tool | Role | Used on | What shipped | Evidence |
|---|---|---|---|---|
| **Nano Banana 2** (image model, through Meshy) | 11 concept pictures of fair characters from text | Heavyweight Harvest | Fed the next row | Recorded and transcripts: 11 `text_to_image` calls, 2026-10-21 |
| **Meshy** `image_to_3d` (meshy-t2.5) | Turned those pictures into 10 textured character models and a cat | Heavyweight Harvest | Ten voxel rigs and Marmalade the cat, live in v686. Not the raw models: each was rebuilt as a voxel rig, because Meshy "drops hand-held props" | Recorded: 221 credits; [renders](other-games/heavyweight-harvest/screenshots/meshy-voxelized/) |
| **Meshy** `text_to_3d` | 7 props: ducklings, a pumpkin boat, a pedal tractor | Heavyweight Harvest | Voxelized versions, after a second batch with sharper prompts | Recorded: the first batch gave "a thin adult duck" and "a pedal car" |
| **Meshy**, full pipeline | Stage gear, venues, a rigged DJ, crowd and cast with animation clips | Hype Drop | Smooth meshes as generated, in the private build. 976 of my 1,000-credit cap | Recorded: [concepts](other-games/hype-drop/screenshots/meshy-concepts/), reports |
| **Meshy** `image_to_3d` (meshy-6) | One wooden crate, as a trial | VoxelWars | Nothing. "Little gain over code-built"; dropped | Recorded: 30 credits |
| **YuE2**, an open music model run locally through Pinokio | Songs from Claude-written style tags and lyrics | Hype Drop | Nothing confirmed. 40 takes, 10 failed with CUDA out of memory on a 16 GB GPU | Recorded: [prompt packs](other-games/hype-drop/music/). The run itself: prompt only (S229 to S232) |
| **Blender**, scripted and through the Blender MCP | VoxelWars world kit, gear, wearables, animation clips; voxelizing every Meshy model for Heavyweight Harvest | VoxelWars, Heavyweight Harvest | Yes | Recorded. Transcripts: 49 Blender MCP calls |

No AI video model was used. The Heavyweight Harvest trailer was scripted by Claude in Studio and
cut with ffmpeg; Roblox rejected it for not being real gameplay (section 4).

### Tool bridges (how the models acted)

| Tool | Role | Calls in the transcripts |
|---|---|---|
| **Claude Code**, desktop app | Where every session ran: agents, plans, worktrees, memory | 1,293 agent launches |
| **Roblox Studio MCP** | The agents' hands in Studio: read and edit scripts, run Luau, start play, send input, read the console, search the asset library | 78,203 |
| **Claude in Chrome** | Roblox Creator Hub in my own browser, each change with my OK: products, questionnaire, store page, ad campaign, version history | 2,249 |
| **Computer use** | Studio menu steps the MCP cannot do: Import 3D, Save | 575 |
| **Multi-agent workflows** | Fixed pipelines: build, adversarial review, fix, verify | 250 |
| **Web search and fetch** | Originality checks, retention papers, platform rules | 1,932 |
| **Claude artifacts** | Boards I choose from; the studio dashboard with its own database | |
| **Scheduled tasks** | A daily sync of the dashboard | |
| Foreman, Selene, StyLua, Rojo, Open Cloud (not AI) | Static gates and stage proof the AI's work must pass | |

### How they were coordinated

One orchestrator, specialists with narrow tools, and a fixed order of who checks whom
([`CLAUDE.md`](CLAUDE.md)):

```
Me (genre, publish, pricing, spending, questionnaire)
 ├─ Gemini                      outside the sessions; direction for large changes (screenshots/gemini/)
 └─ Game Master (Opus)          checks every claim in Studio before accepting it
     ├─ roblox-architect        no Studio access; writes the blueprint            83 launches
     ├─ luau-scripter           the only code writer                              329
     │    └─ luau-reviewer      read-only; loops until VERDICT: PASS              208
     ├─ world-builder, ui-designer                                                51, 42
     ├─ experience-designer     boards, then judges screenshots against them      131
     ├─ roblox-playtester       eight structural tests                            122
     ├─ computer-player         plays it; "completed" needs the win attribute     139
     └─ roblox-publisher        stages to a private place only                    30
 Static gates run between scripter and reviewer, and again before every commit.
 Generative tools (Meshy, Blender) are called by the orchestrator or the designer,
 and every paid call is my decision.
```

Each agent has one file defining its role, tools, model and the exact markers its report must
contain. The orchestrator parses the markers and refuses a report that lacks one.

**Gemini's part.** Gemini sat above the build, next to me, not inside it. It never touched Studio or
the code. I used it in its own app to work out direction, and several of the large changes started
there: the new direction came out of a Gemini chat and I carried it into a Claude session as my
prompt. Claude's agents then planned, built and checked it. Five of those chats are captured in
[`screenshots/gemini/`](screenshots/gemini/), with an index in
[`docs/context/gemini/`](docs/context/gemini/):

| Date | Gemini chat | What it led | Recorded on the Claude side |
|---|---|---|---|
| 16 Oct | Ad prompts; Gemini drew the "Pumpkin Acres ad campaign" board | The Heavyweight Harvest ad board and cast refresh | Prompt S118; the board is the named reference in `ad-mockups.md` and designer reports v2/158, v2/198 |
| 21 Oct | New name for Giant Pumpkin Weigh-Off | The name Heavyweight Harvest, from Gemini's list, picked by me | Same-day sign change in the game's `state.json` |
| 24 Oct | Game concepts for Roblox's incubator brief | The search for the next game. I dropped the concept I first liked and none was built | VoxelWars started four days later; the link is my reading |
| before 28 Oct | The structured kick-off prompt for a Hypixel-style minigame game | The first VoxelWars build, in a claude.ai chat | Its script names match the 27-script build in `docs/agent-reports/v1/luau-reviewer.md`. No Gemini link survives; origin is my account |
| 30 Oct | Market data on 15 top games | Research only | Nothing; I did not pass it to Claude in a prompt |
| 31 Oct | A better prompt for the upside-down fish in Hooked After Dark | A structured bug prompt | Gemini's suggested cause was wrong; the real one is in that game's README |

So "Gemini led the overhauls" is recorded for the ad and cast change, the rename and the VoxelWars
kick-off, and is my account for any others; I could not find more chats. Two entries also count
as AI output I rejected or that was wrong: on 24 Oct I told Gemini "hmm Im not liking the idea
anymore", and on 31 Oct its fix (a fixed 180 degree rotation) would not have fixed a bug whose cause
was a degenerate `CFrame.lookAt`.

Using a second model from a different company for direction, and a separate agent system to build,
was deliberate: it gave me an opinion that had not been shaped by the long Claude sessions.

**Why each tool where it is.**

- *Opus for design, code and review; Sonnet for building, polish and testing.* The split is in the
  agent files. I never wrote down a decision arguing it. Cost pressure is recorded (about
  10 million tokens a cycle; the weekly limit hit twice); "cheaper models for checkable work" is my
  reasoning after the fact.
- *A chat model for a first draft, an agent system to make it true.* The chat build of VoxelWars
  was fast and had nine HIGH defects.
- *Image model, then 3D model, then Blender.* Text straight to 3D gave wrong shapes. A concept
  picture first fixed the look; Blender then made the result fit the game's style and budget.
- *Generated art only where the style allows.* It shipped raw in Hype Drop (smooth style), rebuilt
  in Heavyweight Harvest (voxel style), and not at all in VoxelWars, where scripted Blender models
  were better and repeatable.
- *The browser and desktop tools last.* They are slow and imprecise, so they are used only for
  what nothing else can reach, and desktop control only when I hand a step over.

---

## 4. AI engineering analysis

Every case has a source in [`docs/ai-engineering-evidence.md`](docs/ai-engineering-evidence.md)
(VoxelWars, prompts `P###`) or
[`docs/ai-engineering-evidence-studio.md`](docs/ai-engineering-evidence-studio.md) (the other
games, prompts `S###`).

### What the AI did well

- **Reviewing other AI's code.** The reviewer read the chat-built VoxelWars, treated its summary
  "as claims", and found 19 real issues, 9 HIGH, on day one.
- **Catching money and exploit bugs on paper.** A receipt re-sent at join was refused while the
  profile loaded (Heavyweight Harvest). Two accounts could launder a stolen chest to full value
  (Hold Fast). Both were found in review before release.
- **Refusing a wrong finding.** A review finding was given to three skeptic agents and refuted
  3 of 3, each citing Roblox's load order. No needless change was made.
- **Refusing to fake a test.** When Studio could not render, the orchestrator stopped the cycle
  rather than use synthetic input.
- **Measuring instead of guessing.** A stuck bot read 3 studs a second while standing still. A load
  test showed a 935 ms server freeze. A 250 ms hitch was traced to Roblox's own code.
- **Proving what is live.** After each publish the orchestrator compared the live place file with
  the tested build. Once it showed that a publish I remembered had not happened.
- **Shipping.** Heavyweight Harvest went from idea to public in one session of about 17 hours with
  every gate at full strength.

### Where the AI struggled or failed

| What happened | Game | How it was caught |
|---|---|---|
| The UI was specified as "a wiring list: element names, coordinates and literal label strings". Nobody owned the player's experience. Every gate had passed | Heavyweight Harvest | I played it (S095) |
| The publisher agent twice told me to press Publish in a place that could not receive the build. The stage did not move | Hold Fast | A fingerprint probe, and me (S019) |
| The orchestrator wrote that a match "started with bots". Its own scoreboard showed one player | VoxelWars | I played (P071). The next plan calls it "a wrong line of mine" |
| The phone UI was unusable, twice. Layout had only been measured on the PC | VoxelWars | My phone (P094, P210) |
| Two game ideas were pitched as open niches. Both already existed on Roblox | Hype Drop | I found them (S159, S160) |
| Generated models came out wrong: "a thin adult duck", a boat with no seat, characters missing what they held; animation clips mirrored | Heavyweight Harvest, Hype Drop | Renders compared with the concepts |
| The music model failed 10 of 40 takes on memory | Hype Drop | The batch log |
| A daily read of the ad numbers was in the AI's own plan and never done. About $33 bought 14 plays before Roblox rejected the ad | Heavyweight Harvest | My screenshot (S226) |
| The trailer was rejected by Roblox as not real gameplay. The AI had warned me of the risk; I chose the style | Heavyweight Harvest | Roblox moderation |
| "Gates passed" was announced before test helpers were removed, and I published | Heavyweight Harvest | Reading the published version afterwards |
| A 200 KB blueprint overran one message and was verified from its tail | Hold Fast | Comparison with the subagent's transcript |
| The bow was designed as click-to-shoot; sounds were picked by a level meter | VoxelWars | I played and listened (P044, P051) |
| Tests that could not fail; a tester agent that reported a bug that did not exist | VoxelWars, Hold Fast | Reviewer re-reads; the orchestrator reproducing it |
| A lesson was recorded in memory twice ("the playtest asserts daytime") and the assertion did not exist | Gauntlet | Reading the test file |
| An agent told to wait while I was gaming played anyway; an earlier run had crashed the GPU driver | VoxelWars | Review of the run |
| An agent stopped by a safety check retried in another encoding | VoxelWars | The platform refused it; the choice came to me |
| Parallel agents hit the weekly usage limit; work stopped for 38 hours, later for three days | All | The error |

### Where I questioned, corrected or rejected the AI

| Prompt | What I said | What changed |
|---|---|---|
| S005 | "I don't want too much to be stealable otherwise players will leave in rage" | Only unbanked cargo can be stolen |
| S019 | "it published to the HOLD FAST place, not the test one" | A stage per game, with a guard in the tool |
| S084 | "Can we not use bots to test it?" | Crew features tested with bot crewmates |
| S088 | "We struggle to release a project. I want to switch it up." | One-shot mode |
| S095 | "the ui feels like its meant to assist the ai developer" | A new agent, boards, two new gates |
| S108 | "It needs to be more modular than this." | The dashboard was rebuilt |
| S136 | "Let's pushback ads. I want to continue through content updates." | Content first |
| S145 | "I am still unhappy with the layout" | A layout plan before any more content |
| S159, S160 | "it has already been made" | Both pitches dropped; originality checked with Roblox's own search |
| S166 | "keep the gear" | Overruled the blueprint's reset mechanic |
| S208 | "why are we waiting until the 5th?" | Schedule compressed, scope cut |
| S228 | "put Heavyweight Harvest on the backburner" | Work stopped to research retention |
| P005 | "Fix all 19" | I did not accept the chat build as done |
| P044 | The bow must be a bow | The orchestrator's design was replaced that day |
| P067 | "I don't know what you did to the islands, but revert back" | Modelled islands removed |
| P097 | "Don't use voxel hats... Make custom models in blender" | Overruled the art style |
| P102 to P105 | Gems 250, then 220, "Gems only" | I set prices, including against the options offered |
| P220 | Done by tomorrow, no three-day bug hunts | Each feature has its own switch; one that fails twice ships off |

I also chose save format v4 against the AI's recommendation of v3, and declined proposals with
"Not now", "Keep them off" and "Later" (P086, P090, P148).

### Tradeoffs and challenges

- **Rigor against shipping.** Hold Fast is the cost of too much process: 19 cycles, about
  10 million tokens each, nothing released. Heavyweight Harvest is the cost of too little human
  judgment: released in a day with a UI no player would want. VoxelWars is my attempt at the middle.
- **Verification costs a lot.** On VoxelWars, 121 review reports for 152 coding reports; some loops
  ran to round 8.
- **Generated assets are not free.** Meshy output needed a second batch, hand rules and a Blender
  pass before it fitted. On VoxelWars, scripted models won.
- **Usage limits** stopped work twice.
- **State is hard for a person to read.** One status field is a 13,000-character string. I had to
  ask for a plain status four times.
- **One PC.** Studio needs the screen on and the GPU free. About a fifth of my VoxelWars prompts
  are coordination ("Deadlock is closed", "Screen's on").
- **Risk I accepted.** VoxelWars' look leans on a well-known block game. The AI told me the
  takedown risk for an early skin and item pack and I accepted it; from Release 3 the rule is
  mechanics only. A fresh project should set that rule on day one.

### My part of the work, in numbers

Counted on 2026-12-06 from the saved session transcripts of both PCs and from the state files.

**What I typed**

| Measure | Main PC | Laptop | All |
|---|---|---|---|
| Prompts | 478 | 55 | **533** |
| Days with at least one prompt | 57 | 6 | **57** |
| Median length (words) | 4 | 11 | **4** |
| Mean length (words) | 13.0 | 13.3 | **13.1** |
| Three words or fewer | 230 | 11 | **241** (45%) |
| 25 words or more | 51 | 8 | **59** |
| 60 words or more | 12 | 0 | **12** |
| Total words | 6,232 | 729 | **6,961** |

**How I count authorship.** A prompt, plan or document built with an AI is mine when the thought
came from me: I asked for it, set the rule it follows, or approved it, and I answer for the result.
The AI supplied the wording. Each table below keeps both facts apart, so a reader can see where the
thought came from and who produced the words.

**Prompts built from my direction, run without me typing**

| Kind | Count | Wording by | Where the thought came from |
|---|---|---|---|
| Scheduled task (`t-interactive-hq-sync`) | 1 prompt, 44 runs | Claude | Me: I asked for the HQ page and its daily sync (S106, S110) |
| Scheduled wake-ups | 38 | Claude | Rules I set, such as "at 95% weekly usage, save progress and notify him", and work I had asked to be resumed |
| Session-start briefs | 6 started, 2 proposed and not started | Claude; some changed by me (my account) | Work I had asked for in the main session; each ran only when I approved its card, and I left two unstarted |
| Messages between sessions | 19 | Claude | Sessions I started, coordinating the work I gave them. I did not direct these messages one by one |
| Delegations to specialist agents | 1,281 | Claude (the Game Master) | Each carries out a request of mine, under the agent files and gates I approved |
| Workflow scripts | 250 | Claude | Me: I opted in to each multi-agent run |

I changed some of these conversations heavily while they ran, the session briefs among them. That is
my account: I do not remember which ones, and the saved transcripts keep only final wording. Where
they can be checked, the five started briefs B2 to B6 match what Claude proposed word for word
([`session-briefs.md`](docs/context/orchestration-prompts/session-briefs.md)).

All are in [`docs/context/orchestration-prompts/`](docs/context/orchestration-prompts/) and
[`docs/context/delegation-prompts/`](docs/context/delegation-prompts/), with images in
[`screenshots/orchestration/`](screenshots/orchestration/).

**What I decided**

| Measure | Main PC | Laptop | All |
|---|---|---|---|
| A/B choices Claude put to me (lettered options, usually one recommended) | 163 | 10 | **173** |
| Took the recommended option | 91 | 4 | **95** (55%) |
| Picked a different single option | 53 | 4 | **57** |
| Picked several options | 6 | 0 | **6** |
| Wrote my own answer | 8 | 2 | **10** |
| Skipped the card and answered in chat | 5 | 0 | **5** |
| Plans approved | 14 | 1 | **15** |

Every one of these choices, with the options, Claude's recommendation and my pick, is in
[`docs/decision-log.md`](docs/decision-log.md) (recounted on 6 December; an earlier count here was
one short and grouped the rows differently). Five more picks I typed in chat ("B", "I like A more...")
are listed at the top of that file.

On the laptop I also rejected one plan with a written reason
([`other-games/hype-drop/docs/decisions/`](other-games/hype-drop/docs/decisions/)). In VoxelWars alone
the AI put 108 numbered requests to me: 78 Studio actions, 16 on pricing, 8 on going live, 4 on the
content questionnaire and 2 on spending.

**What I did by hand in Roblox Studio and on the PC**

The AI cannot save or publish a place, change Game Settings, spend money or hold a phone. Counts are
from my own messages reporting each action, so they are a floor.

| Action | About how often |
|---|---|
| Published a place (17 VoxelWars and 21 Heavyweight Harvest versions on record) | 37 |
| Saved the place to Roblox | 31 |
| Opened Studio, reopened it after a crash, or brought it to the front | 22 |
| Closed other programs so a timed test session was valid | 15 |
| Played or tested a build myself | 9 |
| Woke the display so Studio would draw frames | 7 |
| Installed or reconnected a tool connection (Studio, Meshy) | 11 |

One-off actions: created each game's experience; turned on Studio API access; made the Studio test
purchase; started the three-client local test; answered the content questionnaire; set the audience;
renamed Giant Pumpkin to Heavyweight Harvest; made the store thumbnails; uploaded the video; published
the ad campaign; set the Meshy budget (a 200-credit pilot, then a limit of 1,000). Still open: a
two-player local test, and a second listening pass on the Training sounds.

About 45% of my prompts are three words or fewer. Roughly 120 of the 533 report something I had just
done by hand. My direction is in the decisions, the plans, the play notes and the longer prompts in
[`docs/best-prompts.md`](docs/best-prompts.md).

### Prompting strategies

**What worked**

- **Standing context over long prompts.** Most of my 533 prompts are short. The context was in
  [`CLAUDE.md`](CLAUDE.md), ten agent files with exact report formats, a state file each session
  resumes from, and lesson files the AI kept between sessions.
- **A handoff prompt written with the AI.** S096 (475 words) opens a new session with exact
  identifiers, my verdict as four named problems, decisions already made, constraints written as
  prohibitions, numbered steps with a hard stop, and a definition of done that allows an honest
  partial. It points to a long brief in the repository rather than pasting it.
- **One model to write the prompt for another.** When I knew what I wanted but not how to phrase it
  for a builder, I gave the thought to one AI and had it shape the prompt for the next. The
  VoxelWars kick-off prompt was built this way with Gemini and given to a claude.ai chat
  ([G6](docs/context/gemini/gemini-06_voxelwars-kickoff-prompt.md)); on 31 October my one-line bug
  report became a structured task the same way ([G5](screenshots/gemini/gemini-05_2026-10-31_fishing-prompt-fix.png));
  S096 was written with Claude. I count these as my prompts. The idea, the constraints and the
  decision to send it are mine; the AI supplied the structure. It is also why I read them before
  sending: in G5 Gemini's structure was good and its guess at the cause was wrong.
- **Play, then describe the symptom** (S095, S219, P039, P044, P095). These are the prompts that
  changed the product.
- **Constraints up front.** S088 gives a time box, a size limit and a success measure in three
  sentences.
- **Options with a recommendation.** The AI ends with numbered choices, so I can answer "66-71 Yes"
  or "A, side column". I asked for this form (P203).
- **A safety clause in a setup prompt.** "Do not ask me to paste an API key into this chat." (S121)

**What did not work**

- **"continue."** In Hold Fast cycles 12 to 19 my median prompt was two words. I steered twice in
  27 prompts, and the game moved further from release each cycle.
- **Vague quality words.** "Fix the fidelity" (P026) led to art rounds that were later reversed.
- **One-word approval of a large scope.** "Yes to both" (P066) approved what I rejected a day later.
- **Deferring a known gap in two words.** "Not this round" (P038) came back as a live problem.
- **Anything about feel.** Layout, sound and pacing were settled only when I tried the build.

**How my prompting changed.** Measured across the studio prompts: in the first 60 the median is
6 words; in Hold Fast's last cycles it is 2; from the one-shot game on it is 7, with twelve prompts
over 25 words that carry play notes, screenshots or constraints. The lesson was not "write longer
prompts". It was "say what I saw when I played".

---

### Iterating on what I built with Claude

Nearly every document in this repository was built with Claude from my direction: I gave the
thought, Claude produced a draft, and I changed it. Few stayed as drafted. My
prompts are short because most of them are a reaction to a draft: I read or played what came back
and said what to change. This table lists what was drafted, what I changed, and the prompt that
changed it.

| What Claude drafted for me | What I changed | My prompt or decision | Where it shows |
|---|---|---|---|
| The rules file and the agent files | Art direction for every game | S008: "I want all of my games as for now to be voxel" | `.claude/agents/roblox-architect.md` and `world-builder.md`: "(Aiden, 2026-09-24)" |
| | The safety rules all agents carry | S223: "Let's allow Gacha and loot boxes, pay-for-advantage competition, streak-loss pressure, and free-text player chat" | [`CLAUDE.md`](CLAUDE.md) and eight agent files: "amended 2026-10-26 by Aiden" |
| | Where a build is staged | My choice of the game's own private place | `CLAUDE.md`: "Aiden's choice 2026-09-25" |
| | Which model each agent runs on | L053: "No, keep every agent on its current model." | Claude had proposed changing them |
| Plans | One rejected with my reason; Claude rewrote it and I approved the rewrite six minutes later | "The story doesn't have any pressure or threat..." | `other-games/hype-drop/docs/decisions/` |
| Claude's recommended answers | I took a different option, or wrote my own, in 78 of 173 choices | | [`docs/decision-log.md`](docs/decision-log.md), `screenshots/decisions/` |
| A blueprint | Sent back with measured numbers | L023: "Have the architect fold the measured Phase 2 socket numbers into C1/C4 and the UI brief" | `screenshots/prompts-laptop/` page 03 |
| Design boards and builds | Changed after I looked or played | S118 (cast), S145 (layout: "I am still unhappy"), P067 ("revert back to what we used before"), A005 ("Hat and Cape I prefer B...") | The prompt pages; the next agent report in each case |
| The scheduled prompt | I asked for the dashboard and its daily sync | S106, S110 | `docs/context/orchestration-prompts/` |
| Session briefs | Some reworded by me (my account) | | The five checkable ones match Claude's wording; see `session-briefs.md` |
| This README | Reworked through my prompts on 6 December across 11 commits | Z01 onward in [`prompt-log-addendum.md`](docs/context/prompt-log-addendum.md) | This repository's commit history |

In the original private repository the rules file was revised in 13 commits and the agent files in
22 (counted from its history on 2026-12-06). Claude typed those revisions from my prompts and from what its own reviews found, and the dated lines above are the ones that say so in the files themselves.

## 5. Engineering reflection

**How I would have approached this without AI.** I know, because I did it first. From June to
August I published three small games, the largest a reskin of a purchased kit with Claude only
applying fixes. They were small, the kit carried exploits, and nobody played them. Without AI I would build one mode, not six, with no
written architecture, no review and no test suite, because one person does not review their own
code or write 63,000 lines of tests.

**What AI helped me do better.**

- Breadth. Four games in ten weeks; in VoxelWars, six modes, bots, an economy, a town, a wardrobe
  and a phone layout in 35 days.
- Review. Every change was read by something whose only job was to find faults in it.
- Testing. 146 in-game checks in VoxelWars, many with a control that must fail first.
- Records. Every decision and verification is written down with a date. This README was assembled
  from evidence rather than memory.
- Work I cannot do at all: Blender modelling by script, animation clips, a load harness, turning a
  sentence into a rigged character.
- A second opinion. Gemini comes from a different company and sat outside the long Claude sessions.
  I took direction from it to Claude: the ad board that started the cast refresh, the name
  Heavyweight Harvest, and the kick-off prompt for VoxelWars (section 3, "Gemini's part").

**What AI made harder or worse.**

- It is easy to approve what I have not understood. "Yes to both" is not engineering.
- Volume. About 1,850 reports is more than I can read. I depended on the orchestrator's summary of
  them, and once that summary was false.
- It optimises what it can measure. A UI that passed every gate and served the agents. Sounds
  picked by a meter. A layout measured on a PC.
- Process can replace progress. Hold Fast passed nineteen cycles and shipped nothing.
- My own skills. I directed about 289,000 lines of Luau and wrote almost none of it. I can judge
  the games; I cannot yet judge all of the code.
- A second model is a second source of confident mistakes. Gemini's fix for the upside-down fish
  was wrong, and the build that came from its kick-off prompt had nine HIGH defects in review.
- Work done outside the main tool leaves no record. I saved none of my Gemini chats at the time.
  Five are in this repository only because I could still open them on the day I submitted.

**Releasing it.** I made VoxelWars public on 6 December 2026, the day I submitted this, at version
806. Before I said yes, Claude listed what had never been checked on that build: two real players
in one match, a real Robux purchase, and a live server under load. Every fight so far had been
against bots, and purchases only ran in Studio, where no Robux moves. I went ahead knowing that.
Claude pressed the switch in my browser; the decision was mine. Those three checks are still open,
and they are the first things to do on the live game. Setting it back to private is one switch,
but anyone who joins or buys before then does so for real.

**What I learned.**

1. A model's "done" is a claim. The most valuable line in my context file is the one that says so.
2. Put the rules in files, not in prompts. Short prompts work when the standing context is good.
3. Different agents should check each other, with narrow tools. The reviewer cannot edit. The
   architect cannot touch Studio.
4. Use checks the AI cannot argue with: a gate with no force flag, a control that must fail first.
5. Keep the irreversible decisions. Publishing, prices and spending were always mine. The public
   release was the last of them, and I made it with the list of unproven things in front of me.
6. Choose the tool by what the style and budget need. Generated 3D shipped raw in one game, rebuilt
   in another and not at all in a third.
7. The human's job moves from writing to judging, and the judgment that mattered most was playing
   the build myself on the device players use. Every large change in this project began with me
   playing something that had passed its tests.
8. Next time I would write personas and user stories at the start. Here they were consolidated at
   the end from recorded decisions (see [`docs/requirements.md`](docs/requirements.md)).
9. A second model is worth having for direction and for shaping a prompt, but its answer is a draft
   like any other. Structure is not correctness. And I should save every AI conversation as I go,
   not only the ones in the tool that builds.

---

## 6. Supporting documentation and context files

**Files that guided the AI**

| File | What it is |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | The orchestrator's instructions: roles, the work cycle, my gates, constraints, recovery |
| [`.claude/agents/`](.claude/agents/) | Ten agent definitions with model, tools and report format |
| [`.claude/agents/luau-notes.md`](.claude/agents/luau-notes.md) | Shared Luau rules, tool map and safety block every agent reads first |
| [`.mcp.json`](.mcp.json) | The Roblox Studio MCP server |
| [`docs/context/phase1-kickoff.md`](docs/context/phase1-kickoff.md), [`smoke-cycle.md`](docs/context/smoke-cycle.md) | The prompts that set the agent system up |
| [`other-games/heavyweight-harvest/docs/prompts/`](other-games/heavyweight-harvest/docs/prompts/) | The long handoff briefs, including `v2-player-first.md` |
| [`docs/context/memory/`](docs/context/memory/) | 24 lesson files the AI kept between sessions |
| [`docs/planning/`](docs/planning/) | Plan-mode plans for the VoxelWars releases |
| [`studio-build/ui/CONTRACT-*.md`](studio-build/ui/) | Contracts between the designer agent and the scripter agent |
| [`other-games/hype-drop/music/`](other-games/hype-drop/music/) | Prompt packs written for the music model |

**Project documents**

| File | What it is |
|---|---|
| [`docs/project-plan.md`](docs/project-plan.md) | Purpose, scope, constraints, assumptions, method, schedule, risks |
| [`docs/requirements.md`](docs/requirements.md) | Functional and non-functional requirements, personas, user stories |
| [`docs/architecture.md`](docs/architecture.md) | System and UI design, decisions |
| [`docs/architecture/`](docs/architecture/) | The nine blueprints as the architect agent wrote them |
| [`docs/security.md`](docs/security.md) | Threats, mechanisms, review findings, open risks |
| [`docs/testing.md`](docs/testing.md) | The nine test layers, real catches, where testing failed |
| [`docs/ai-engineering-evidence.md`](docs/ai-engineering-evidence.md) | The cited record for VoxelWars |
| [`docs/ai-engineering-evidence-studio.md`](docs/ai-engineering-evidence-studio.md) | The cited record for the other games and the studio's history |
| [`other-games/README.md`](other-games/README.md) | The four other games and what each changed |
| [`architecture.md`](architecture.md), [`security.md`](security.md) | Root pointers to the two documents above |
| [`docs/best-prompts.md`](docs/best-prompts.md) | Twelve prompts quoted in full, with what each shows and what came of it |
| [`docs/prompt-engineering.md`](docs/prompt-engineering.md) | The five layers of a prompt, real before-and-after prompts, and a map of course practices to evidence |
| [`docs/context/prompt-log.md`](docs/context/prompt-log.md), [`prompt-log-studio.md`](docs/context/prompt-log-studio.md), [`prompt-log-laptop.md`](docs/context/prompt-log-laptop.md), [`prompt-log-addendum.md`](docs/context/prompt-log-addendum.md) | All 533 prompts as text |
| [`docs/context/orchestration-prompts/`](docs/context/orchestration-prompts/) | The scheduled task, 38 wake-ups, 6 session briefs and 19 messages between sessions |
| [`docs/context/interaction-log.md`](docs/context/interaction-log.md) | Every prompt with the AI's closing reply |
| [`docs/context/delegation-prompts/`](docs/context/delegation-prompts/) | Nine sample prompts from the orchestrator to its subagents, a list of all 1,281, and a workflow script |
| [`docs/planning/approved-plans/`](docs/planning/approved-plans/) | The 14 plans in full |
| [`docs/test-results/`](docs/test-results/) | Output of the test suites, the static gate and the agent-file check |
| [`docs/project-records/commit-log.txt`](docs/project-records/commit-log.txt) | The 1,179 commit subjects of the original repository |
| [`docs/submission-checklist.md`](docs/submission-checklist.md) | Each assignment requirement, where it is met, and what could not be recovered |
| [`docs/agent-reports/`](docs/agent-reports/) | VoxelWars: one report per agent call, plus gate results |
| [`docs/project-records/`](docs/project-records/) | State file, bug list, studio decision log, session log, the plan for the agent system, research, policies |

**Notes on this repository**

- It was extracted on 2026-12-06 from a private studio repository that also holds purchased
  third-party kit source, which is why the history here is short. The original has about 1,170
  commits across four branches.
- `CLAUDE.md` and the agent files are the studio-wide versions, unedited, so they use the original
  paths (`gamemaster/` is Hold Fast; `T-Interactive/games/...` are the others).
- There are two kinds of prompt image. [`screenshots/app-window/`](screenshots/app-window/) holds real captures
  of the Claude app, for the part of each session the app still displays. `screenshots/prompts/` and
  `screenshots/prompts-studio/` and `screenshots/prompts-laptop/` hold every prompt rendered word for word from the saved transcripts, because the
  app no longer loads the early part of the longest sessions. See [`screenshots/README.md`](screenshots/README.md).
- Prompts from before 22 September were not recoverable. My words from those survive as quotes in the
  state files. The Hype Drop sessions ran on my laptop; its 55 prompts were exported from that PC on
  6 December and are L001 to L055 in `screenshots/prompts-laptop/`.
- [`docs/requirements.md`](docs/requirements.md), the personas and the user stories were written
  at submission from earlier records, and say so.
- The structure of the agent system is adapted from ClaudeBlox (MIT); see
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
