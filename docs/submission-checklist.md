# Submission checklist

Each line of the assignment, where it is met in this repository, and what is missing. Checked
2026-12-06. "Gap" rows are stated plainly so nothing has to be discovered by the grader.

## 1. Project requirements

| Requirement | Status | Where |
|---|---|---|
| A complete, functional application (web, mobile or desktop) | Met | VoxelWars, a Roblox game that runs on PC and phone. Live as version 806. `src/`, `screenshots/app/` |
| More than one AI model and tool | Met | Five Claude models in ten roles; Meshy; Nano Banana 2; Blender; a local music model; Gemini (direction, `screenshots/gemini/`); five tool bridges. README section 3 |
| Knowing which tool to use when, and coordinating them | Met | README section 3, "How they were coordinated" and "Why each tool where it is" |
| Prompt, context, spec and loop engineering; model selection | Met | `docs/prompt-engineering.md` section 3 |

## 2. The six SDLC areas

| Area | Item | Status | Where |
|---|---|---|---|
| Planning | Purpose and scope | Met | `docs/project-plan.md` sections 1, 2 |
| | Constraints and assumptions | Met | sections 3, 4 |
| | A full software plan | Met | `docs/project-plan.md`; 14 approved plans in `docs/planning/approved-plans/` |
| Requirements | Functional and non-functional | Met | `docs/requirements.md` sections 1, 2 |
| | User personas | Met, written at submission | section 3. See "Gaps" |
| | User stories | Met, written at submission | section 4 |
| Design | System design | Met | `docs/architecture.md`; nine blueprints in `docs/architecture/` |
| | UI and UX plan | Met | `docs/architecture.md` section 9; boards in `screenshots/planning/`; `studio-build/ui/CONTRACT-*.md` |
| | Design decisions explained | Met | `docs/architecture.md` sections 9, 10 |
| Implementation | AI used to generate, improve, refine | Met | `src/`; 1,281 delegations; `docs/agent-reports/` |
| | Evolution through iterations | Met | README section 2 (two tables); `docs/project-records/commit-log.txt`; `other-games/` |
| Testing | A testing strategy | Met | `docs/testing.md` (nine layers) |
| | Manual and automated tests | Met | 146 in-game checks in `src/ServerStorage/VoxelTest/`; `tools/pipeline/tests/`; play reports |
| | Verified behaviour | Met | `docs/test-results/` (967 checks pass); gate clean on 166 scripts; published-version proof |
| Documentation | Clear, organised documentation | Met | `README.md`, `docs/` |

## 3. Evidence of the AI workflow

| Requirement | Status | Where |
|---|---|---|
| Real screenshots of prompts and interactions | Met for what the app still displays | `screenshots/app-window/` (577 captures, 24 sessions) |
| Screenshots of all prompts | Met as renders | `screenshots/prompts/` (246), `screenshots/prompts-studio/` (232), `screenshots/prompts-laptop/` (55); prompts that ran without typing in `screenshots/orchestration/`. See "Gaps" |
| Screenshots of interactions | Met as renders | `screenshots/interactions/` (54), `screenshots/decisions/` (78 sets; text in `docs/decision-log.md`) |
| Screenshots for planning | Met | `screenshots/planning/` (14 plans, boards), `screenshots/decisions/` |
| Iterations: improving prompts | Met | `docs/prompt-engineering.md` section 2 |
| Clear, purposeful prompts | Met | `docs/best-prompts.md` (twelve in full) |
| Iterations: dealing with bugs, results | Met | `docs/testing.md` section 10; `docs/ai-engineering-evidence.md` sections 3 to 5 |
| AI produced useful results | Met | README section 4, "What the AI did well" |
| AI made mistakes, failed or misled | Met | README section 4 (16 cases); 37 in the two evidence records |
| I questioned, corrected or rejected AI output | Met | README section 4 (17 prompts); 43 in the two evidence records; `screenshots/decisions/` |

## 4. What must be submitted

| Requirement | Status | Where |
|---|---|---|
| Public GitHub repository | Met | https://github.com/WazzyTheJazzy/voxelwars-ai-engineering |
| All source code | Met | `src/`, `studio-build/`, `tools/`, `other-games/*/src/`; the public build as a place file in `build/` |
| All required assets | Partly. See "Gaps" | Scripts, build chunks and the place file of the public build are here; models, images and sounds are referenced by Roblox asset id, not stored |
| A `/screenshots` folder | Met | `screenshots/`, with an index in `screenshots/README.md` |
| Screenshots of the completed application | Met | `screenshots/app/` (103) |
| Intermediate development steps | Met | `screenshots/development/`, `screenshots/planning/` |
| Organised and named | Met | Numbered, dated, indexed |
| README: project overview | Met | Section 1 |
| README: architecture summary | Met | Section 2 |
| README: AI models and tools | Met | Section 3 |
| README: AI engineering analysis | Met | Section 4 |
| README: engineering reflection | Met | Section 5 |
| README: supporting documentation | Met | Section 6 |
| `architecture.md` | Met | `architecture.md` (pointer) and `docs/architecture.md` |
| `security.md` | Met | `security.md` (pointer) and `docs/security.md` |
| `CLAUDE.md` or equivalent | Met | `CLAUDE.md`, `.claude/agents/` |
| Other context files | Met | `docs/context/`, `docs/planning/`, `other-games/*/docs/prompts/` |

## 5. Gaps, stated plainly

| Gap | Why | What stands in for it |
|---|---|---|
| Real app captures do not reach the start of the longest sessions | The app itself says "Earlier messages aren't shown. This session is too large to load in full" | 577 real captures of everything the app still displays, plus every prompt rendered word for word and timestamped from the app's own saved transcripts |
| No prompts before 22 September 2026 | The app no longer keeps those transcripts | Five from the input history; the kickoff prompts in `docs/context/`; the decision and session logs in `docs/project-records/` |
| No real app captures of the Hype Drop sessions | They ran on my laptop | Its 55 prompts, exported from the laptop's transcripts, are rendered in `screenshots/prompts-laptop/`; my answers and the plan I rejected are in `other-games/hype-drop/docs/decisions/` |
| The claude.ai chat that made VoxelWars' first build is not captured | Its share link needs a sign-in | My paste of that chat's own summary is prompt P002a; its 27 scripts were reviewed in `docs/agent-reports/v1/luau-reviewer.md` |
| Gemini's part is recorded only for the chats I could still open | I used it outside these sessions and saved nothing at the time | Five chats published and captured on 2026-12-06 (`screenshots/gemini/`, `docs/context/gemini/`), each dated by Gemini. The kick-off prompt G6 has no chat; its Gemini origin is my account. Other overhauls I remember Gemini leading are my account |
| My changes to session briefs and conversations are not recorded | The transcripts keep only final wording; I do not remember which I changed | The comparison in `docs/context/orchestration-prompts/session-briefs.md`: the five started briefs that can be checked match Claude's proposals |
| Personas and user stories were not written during the build | The agent system did not ask for them | Written at submission from recorded decisions, and labelled so. Listed as a lesson in README section 5 |
| Requirements, plan, security and testing documents cover VoxelWars only | VoxelWars is the application submitted | Each other game has a README and its own blueprint, bug list and reports |
| The game can be played only with a Roblox account aged 16 or over | Roblox limits new games to 16+ until they pass its engaged-player review | VoxelWars is public since 6 December 2026: https://www.roblox.com/games/102398406188704/VoxelWars. Heavyweight Harvest: https://www.roblox.com/games/94361761899405/Heavyweight-Harvest. Screenshots of the real build for anyone without an account |
| Binary art (models, textures, sounds) is not in the repository | Size, and some sound and icon assets are Roblox library items that are not mine to redistribute | The scripts that generate the models; the asset id lists; renders in the screenshot folders |
| The build needs Roblox Studio, and its art loads from Roblox | The game is a Roblox place; models, images and sounds are stored by Roblox and referenced by id | `build/VoxelWars-v806.rbxl` is the public version and opens in Studio; I have not tested it under another account. `src/` holds every script and `studio-build/` the chunks that rebuild GUI and world |
| `src/` is newer than the public build | `src/` is my working copy of 1 December, which has the start of the next release, switched off | `build/README.md` lists the 20 of 166 files that differ; the other 146 are identical to the build |
| Three of five tool test files do not run from a clone | They expect the original repository's folder layout | Their output from the original repository is in `docs/test-results/` |
| Two real players have never fought each other; no live server has run 60 players | It needs people I did not have | Stated in `docs/testing.md` section 11 and `docs/security.md` section 5 |
| Git history is short | This is an extract; the original holds third-party kit source and must stay private | `docs/project-records/commit-log.txt`: 1,179 commit subjects with dates |
