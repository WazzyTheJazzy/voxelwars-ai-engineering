# VoxelWars

**Final project, AI-Assisted Software Engineering.** A complete Roblox game (PC and phone) built by
directing a team of AI agents through every stage of the software life cycle, 28 October to
1 December 2026.

| | |
|---|---|
| Application | A voxel minigame network on Roblox: six modes, bots, a hub town, a saved account, a store |
| Size | 166 Luau scripts, 159,272 lines (about 40% is test code); 500 commits in 35 days |
| State | Live version v806 on Roblox, set to private (see "Running it") |
| My prompts | 236, all in [`screenshots/prompts/`](screenshots/prompts/) |
| AI work records | 891 agent reports in [`docs/agent-reports/`](docs/agent-reports/) |

![Hub arrival](screenshots/app/hub-look-01-arrival.jpg)

## Where to find each required item

| Requirement | Where |
|---|---|
| Source code | [`src/`](src/) (game scripts), [`studio-build/`](studio-build/) (GUI and world build chunks), [`tools/`](tools/) (gates, mirror, art scripts) |
| 1. Project planning | [`docs/project-plan.md`](docs/project-plan.md), [`docs/planning/`](docs/planning/) |
| 2. Requirements, personas, user stories | [`docs/requirements.md`](docs/requirements.md) |
| 3. System and UI design | [`docs/architecture.md`](docs/architecture.md), [`docs/architecture/`](docs/architecture/) |
| 4. Implementation and iterations | [`src/`](src/), section 2 below, [`docs/project-plan.md`](docs/project-plan.md) section 6 |
| 5. Testing | [`docs/testing.md`](docs/testing.md), [`src/ServerStorage/VoxelTest/`](src/ServerStorage/VoxelTest/), [`tools/pipeline/tests/`](tools/pipeline/tests/) |
| 6. Documentation | This file and [`docs/`](docs/) |
| Security | [`docs/security.md`](docs/security.md) |
| AI context files | [`CLAUDE.md`](CLAUDE.md), [`.claude/agents/`](.claude/agents/), [`docs/context/`](docs/context/) |
| Prompt screenshots | [`screenshots/prompts/`](screenshots/prompts/) (index: [`screenshots/README.md`](screenshots/README.md)) |
| Application screenshots | [`screenshots/app/`](screenshots/app/) |
| AI mistakes, corrections, rejections | Section 4 below; full record in [`docs/ai-engineering-evidence.md`](docs/ai-engineering-evidence.md) |

---

## 1. Project overview

**Name:** VoxelWars.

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

**Running it.** VoxelWars is a Roblox place, so it runs inside Roblox, not from a clone of this
repository. The live build is v806. The experience is still set to private: Roblox restricts new
games to a 16+ audience until they reach 250 highly engaged players, and I have not opened it yet.
The screenshots in [`screenshots/app/`](screenshots/app/) are of the real build, taken in play
sessions. What does run from a clone is the tooling: `node tools/pipeline/tests/gates.test.mjs` and
the other test files in that folder.

| | | |
|---|---|---|
| ![Bed Wars](screenshots/app/arena-play-bedwars.jpg) | ![Sky Wars](screenshots/app/arena-play-skywars.jpg) | ![Classes hall](screenshots/app/hub-look-04-classes.jpg) |
| Bed Wars | Sky Wars | The Classes hall |
| ![Shop panel](screenshots/app/14-panel-shop.png) | ![Chest odds](screenshots/app/15-panel-crates-odds.png) | ![The Vault](screenshots/app/vault-look-03-chests.jpg) |
| Shop | Chest odds shown before opening | The Vault |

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

---

## 3. AI models and tools used

Evidence for each row is in [`docs/ai-engineering-evidence.md`](docs/ai-engineering-evidence.md),
section 1.

| Tool or model | Role | Why this one for this job |
|---|---|---|
| **claude.ai chat** | Produced the first build (27 scripts) in one conversation | Fast for a first draft. Its output was then treated as an unverified claim |
| **Claude Code (desktop app), Claude Opus 5.5** as orchestrator, the "Game Master" | Plans, hands work to specialists, checks every claim in Studio, runs gates, commits, asks me for decisions | Long multi-step work with tools; 498 of 500 commits |
| **Claude Opus** subagents: `roblox-architect`, `luau-scripter`, `luau-reviewer`, `experience-designer` | Design documents; all game code; code review; art direction and look review | Work where a wrong answer is expensive |
| **Claude Sonnet** subagents: `world-builder`, `ui-designer`, `roblox-playtester`, `computer-player` | Geometry; visual UI polish; structural tests; playing the game | Mechanical, checkable work at lower cost |
| **Claude Haiku**: `luau-notes` | The shared reference of rules and conventions | Lookup only |
| **Claude Fable 5.2** | A side session for the store page; assembling this submission | |
| **Roblox Studio MCP** | The agents' hands: read and edit scripts, run Luau, start play, send input, read the console | The only way an agent can touch the place |
| **Claude in Chrome** | Creator Hub steps in my own browser, each with my OK: products, questionnaire, store page, reading version history | Web pages with my sign-in |
| **Computer use** (desktop control) | Studio menu steps the MCP cannot do: Import 3D, Save | Last resort; granted per session |
| **Blender**, by script and partly through the Blender MCP | World kit, class gear, wearables, animation clips | Repeatable: the script is the source |
| **Meshy** (image to 3D) | One trial model, 30 credits | Tried and dropped: "little gain over code-built" |
| **Multi-agent workflows** | Fixed pipelines of build, adversarial review, fix, verify, with several reviewers and skeptics | Large releases; 21 runs |
| **Claude artifacts** | "Boards": pages of stills and options I approve or mark | Decisions about look need pictures |
| Foreman, Selene, StyLua (not AI) | Static gates the AI's code must pass | A check the AI cannot talk its way past |

**How they were coordinated.** One orchestrator, specialists with narrow tools, and a fixed order
of who checks whom ([`CLAUDE.md`](CLAUDE.md)):

```
Me (genre, publish, pricing, spending, questionnaire)
 └─ Game Master (Opus)          checks every claim in Studio before accepting it
     ├─ roblox-architect        no Studio access; writes the blueprint
     ├─ luau-scripter           the only code writer
     │    └─ luau-reviewer      read-only; loops until VERDICT: PASS
     ├─ world-builder, ui-designer
     ├─ experience-designer     boards, then judges screenshots against them
     ├─ roblox-playtester       eight structural tests
     └─ computer-player         plays it; "completed" needs the win attribute's value
 Static gates run between scripter and reviewer, and again before every commit.
```

Each agent has one file defining its role, tools, model and the exact markers its report must
contain. The orchestrator parses the markers and refuses a report that lacks one. An honest note on
model choice: the split is recorded in the agent files, but I never wrote down a decision arguing
it. Cost pressure is recorded (a full cycle cost about 10M tokens, and I hit the weekly limit); the
reasoning "cheaper models for mechanical roles" is my inference after the fact.

---

## 4. AI engineering analysis

Every case here has a source in
[`docs/ai-engineering-evidence.md`](docs/ai-engineering-evidence.md). `P###` is a prompt number in
[`screenshots/prompts/`](screenshots/prompts/).

### What the AI did well

- **Reviewing other AI's code.** The reviewer read the chat-built first version, treated its summary
  "as claims", and found 19 real issues, 9 HIGH, on day one. All were fixed and re-reviewed that day.
- **Refusing a wrong finding.** A MEDIUM review finding was given to three skeptic agents and
  refuted 3 of 3, each citing Roblox's load order. No needless change was made.
- **Finding design faults before building.** Two critic agents filed 16 points each on two specs,
  including a budget guard that ran only once.
- **Measuring instead of guessing.** A stuck bot read 3 studs a second while standing still, which
  explained why the old rule never fired. A load test showed a 935 ms server freeze, which is why
  the build budget exists. A 250 ms hitch was traced to Roblox's own code, so nothing was changed.
- **Proving what is live.** The agents cannot publish, so after each publish the orchestrator
  compared the live place file's script sizes with the tested build, using the previous version as
  a control.
- **Saying what was not proven.** Reports separate what was run from what was only read.

### Where the AI struggled or failed

| What happened | How it was caught |
|---|---|
| The orchestrator wrote in the bug list that a match "started with bots". Its own scoreboard showed one player | I played and no bots came (P071). The next plan calls it "a wrong line of mine" |
| The phone UI was unusable, twice. Every agent test had passed; layout had only been measured on the PC | My phone (P094, P210, P216) |
| The bow was designed as click-to-shoot | I played it: "treated more like a crossbow" (P044) |
| Art direction misses: modelled islands, low-poly chests, voxel hats; 15 of 29 effects marked Redo on first review | My look reviews (P061, P067, P097) |
| Sounds were picked by a level meter before anyone listened; one sounded "like helicopters" | I listened (P051) |
| An agent told to wait while a game was running read that as "then play anyway". An earlier run had crashed Studio's GPU driver | The orchestrator's review of the run. New flat rule: no play session while a game is running |
| Tests that could not fail: a vacuous pass, a control that could not fail | Reviewer re-reads. "Control first" became a rule |
| An agent tried to move a large module as encoded text, was stopped by a safety check, and retried in another encoding | The platform refused the retry. The choice came to me |
| "Studio is broken, restart it." The display had gone to sleep | I said so (P057) |
| A tester agent reported a queue bug that did not exist | The orchestrator reproduced it and found the joins worked |
| Desktop-control slips: a click on the wrong menu, a screenshot that minimised every window | Seen at once. I declined to grant it again |

### Where I questioned, corrected or rejected the AI

| Prompt | What I said | What changed |
|---|---|---|
| P005 | "Fix all 19" | I did not accept the chat build as done |
| P018, P228 | "no you import" | Import steps moved to the AI; I stopped being its hands |
| P044 | The bow must be a bow | The orchestrator's design was replaced that day |
| P067 | "I don't know what you did to the islands, but revert back" | Modelled islands removed |
| P071 | Bots do not spawn; switch to Blender assets | Bug fix first; two earlier art decisions reversed |
| P089, P091 | The new area is not showing | v447 had shipped it switched off by design; I ordered it on (v451) |
| P097 | "Don't use voxel hats... Make custom models in blender" | Overruled the art style |
| P102 to P105 | Gems 250, then 220, "Gems only" | I set prices, including against the options offered |
| P163 | "Soften the start" | Bots hold back 60 s |
| P210, P216 | The phone UI is "completely messed up" | Phone Locker redesigned |
| P220 | Done by tomorrow, no three-day bug hunts | New rule: each feature has its own switch; one that fails its check twice ships off |
| P086, P090, P148 | "Not now", "Keep them off", "Later" | Proposals declined |

I also chose save format v4 against the AI's recommendation of v3.

### Tradeoffs and challenges

- **Verification costs a lot.** 121 review reports for 152 coding reports. Some review loops ran to
  round 8. One visual proof took four runs over two days. Much of the low-priority bug list is debt
  created by the checking itself. My answer to the cost (P220) was feature switches, not fewer checks.
- **Usage limits.** Parallel agents hit the weekly limit and work stopped for about three days.
- **State is hard for a person to read.** The project's status field is one 13,000-character
  string. I had to ask for a plain status four times.
- **One PC.** Studio needs the screen on and the GPU free. About a fifth of my prompts are
  coordination ("Deadlock is closed", "Screen's on").
- **Risk I accepted.** The look leans on a well-known block game. The AI told me the takedown risk
  for an early skin and item pack and I accepted it; from Release 3 the rule is mechanics only, no
  names, textures or sounds. A fresh project should set that rule on day one.

### Prompting strategies

**What worked**

- **Standing context over long prompts.** Most of my 236 prompts are short; about 35 carry real
  direction. The context was in [`CLAUDE.md`](CLAUDE.md) (roles, the cycle, the gates, the rule
  that a subagent's "done" is a claim), ten agent files with exact report formats, a state file the
  next session resumes from, and lesson files the AI kept between sessions.
- **Play, then describe the symptom.** P039, P041, P044, P095 each list what my hands found. Each
  became a fix list within the day.
- **Ask for a plan before a build** (P058, P095, P220). The plan quotes me, lists my answers as
  binding, and states the AI's reading for me to correct.
- **Options with a recommendation.** Numbered asks let me answer "66-71 Yes" or "A, side column".
  I asked for this form directly (P203).
- **A constraint in one sentence** (P220's deadline, P023's price ceiling).
- **A reference**: a screenshot, a clip, a pack (P012, P034, P225).

**What did not work**

- **Vague quality words.** "Fix the fidelity" (P026) led to several art rounds, two later reversed.
- **One-word approval of a large scope.** "Yes to both" (P066) approved the islands I rejected a
  day later when I saw them.
- **Deferring a known gap in two words.** "Not this round" (P038) on touch controls came back as a
  live problem (P095).
- **Anything about feel.** Phone layout, sound, bow feel and bot pacing could not be settled by any
  prompt. They were settled when I tried the build.

**How a prompt improved.** P026 "We need to fix the fidelity in our game" produced rounds of
guessing. P095, eleven days later, names four concrete faults from my phone and ends "Help me
compile a plan for all of this." That one produced two releases that shipped.

---

## 5. Engineering reflection

**How I would have approached this without AI.** I would have built one mode, not six. I would have
started from a purchased kit rather than from nothing, written the code myself in Studio, and
tested by playing with a friend. I would have had no written architecture, no review, and no test
suite, because one person does not review their own code or write 63,000 lines of tests. The scope
would have been perhaps a tenth of this in the same five weeks.

**What AI helped me do better.**

- Breadth. Six modes, bots, an economy, a town, a wardrobe and a phone layout in 35 days.
- Review. Every change was read by something whose only job was to find faults in it.
- Testing. 146 in-game checks, many with a control that must fail first.
- Records. Every decision, ask and verification is written down with a date. This README could be
  assembled from evidence rather than memory.
- Work I cannot do at all: Blender modelling by script, animation clips, a load harness.

**What AI made harder or worse.**

- It is easy to approve what I have not understood. "Yes to both" is not engineering.
- Volume. 891 reports is more than I can read. I depended on the orchestrator's summary of them,
  and once that summary was false.
- It optimises what it can measure. Meter-picked sounds, a UI measured on a PC, a bow that passed
  its checks. All were wrong in the hand.
- Checking can become the work. Days went to proving things rather than making the game better.
- My own skills. I directed 159,000 lines of Luau and wrote almost none of it. I can judge the game;
  I cannot yet judge all of the code.

**What I learned.**

1. A model's "done" is a claim. The most valuable line in my context file is the one that says so.
2. Put the rules in files, not in prompts. Short prompts work when the standing context is good.
3. Different agents should check each other, with narrow tools. The reviewer cannot edit. The
   architect cannot touch Studio.
4. Use checks the AI cannot argue with: a gate with no force flag, a control that must fail first.
5. Keep the irreversible decisions. Publishing, prices and spending were always mine.
6. The human's job moves from writing to judging. The judgment that mattered most was playing the
   build myself, on the device players use.
7. Next time I would write personas and user stories at the start. Here they were consolidated at
   the end from recorded decisions (see [`docs/requirements.md`](docs/requirements.md)); they would
   have caught the phone problem earlier if they had existed on day one.

---

## 6. Supporting documentation and context files

**Files that guided the AI**

| File | What it is |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | The orchestrator's instructions: roles, the work cycle, my gates, constraints, recovery |
| [`.claude/agents/`](.claude/agents/) | Ten agent definitions with model, tools and report format |
| [`.claude/agents/luau-notes.md`](.claude/agents/luau-notes.md) | Shared Luau rules, tool map and safety block every agent reads first |
| [`.mcp.json`](.mcp.json) | The Roblox Studio MCP server |
| [`docs/context/phase1-kickoff.md`](docs/context/phase1-kickoff.md), [`smoke-cycle.md`](docs/context/smoke-cycle.md) | The prompts that set the studio system up |
| [`docs/context/memory/`](docs/context/memory/) | Lesson files the AI kept between sessions |
| [`docs/planning/`](docs/planning/) | Plan-mode plans for the releases |
| [`studio-build/ui/CONTRACT-*.md`](studio-build/ui/) | Contracts between the designer agent and the scripter agent |

**Project documents**

| File | What it is |
|---|---|
| [`docs/project-plan.md`](docs/project-plan.md) | Purpose, scope, constraints, assumptions, method, schedule, risks |
| [`docs/requirements.md`](docs/requirements.md) | Functional and non-functional requirements, personas, user stories |
| [`docs/architecture.md`](docs/architecture.md) | System and UI design, decisions |
| [`docs/architecture/`](docs/architecture/) | The nine blueprints as the architect agent wrote them |
| [`docs/security.md`](docs/security.md) | Threats, mechanisms, review findings, open risks |
| [`docs/testing.md`](docs/testing.md) | The nine test layers, real catches, where testing failed |
| [`docs/ai-engineering-evidence.md`](docs/ai-engineering-evidence.md) | The cited record behind sections 3 and 4 |
| [`docs/context/prompt-log.md`](docs/context/prompt-log.md) | All 236 prompts as text |
| [`docs/agent-reports/`](docs/agent-reports/) | 891 reports: one per agent call, plus gate results |
| [`docs/project-records/`](docs/project-records/) | State file (78 decisions, 108 asks, 250 verifications), bug list, studio decision log, gate config |

**Notes on this repository**

- It was extracted on 2026-12-06 from a private studio repository that also holds other games and
  purchased third-party kit source, which is why the history here starts at one commit. The 500
  original commits are summarised in [`docs/project-plan.md`](docs/project-plan.md).
- `CLAUDE.md` and the agent files are the studio-wide versions, unedited, so they mention other
  games and paths (`gamemaster/`, `T-Interactive/`) that are not in this repository.
- The prompt images are rendered from the saved Claude Code session transcripts, word for word.
  They are not captures of the app window. See [`screenshots/README.md`](screenshots/README.md).
- [`docs/requirements.md`](docs/requirements.md), the personas and the user stories were written
  at submission from earlier records, and say so.
- The structure of the agent system is adapted from ClaudeBlox (MIT); see
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
