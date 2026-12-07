# The studio outside VoxelWars: evidence record

Compiled 2026-12-06 by a Claude research subagent reading the studio's records, then checked by the
orchestrating session. Nothing here is from memory: each claim names a file. "Not verified" marks
what could not be confirmed from a file. The matching record for VoxelWars is
[`ai-engineering-evidence.md`](ai-engineering-evidence.md).

How to read the citations (paths in this repository):

| In the text | Here |
|---|---|
| `S###` | A prompt in `docs/context/prompt-log-studio.md`, shown in `screenshots/prompts-studio/` |
| `gamemaster/...` (Hold Fast) | `other-games/hold-fast/`: `docs/` (architecture, state, bug list), `agent-reports/cycle-NNN/`, `src/` |
| `T-Interactive/games/giant-pumpkin/...` and `WT ...` (Heavyweight Harvest) | `other-games/heavyweight-harvest/`: `docs/`, `agent-reports/`, `src/`. `WT` was a git worktree branch holding Drops 4 to 5.2; its files are the ones copied here |
| `HD ...` (Hype Drop) | `other-games/hype-drop/`: `docs/`, `agent-reports/`, `src/`, `music/`. `HD` was the branch `hype-drop/build`, built on a second PC |
| `T-Interactive/docs/...` | `docs/project-records/` (decisions, session log, revamp plan, research, policies, history) |
| `MEM/x.md` | `docs/context/memory/x.md` |
| `CLAUDE.md`, `.claude/agents/` | Repository root |
| "transcript scan 2026-12-06" | Counts of tool calls taken from the saved Claude Code session transcripts on that date |

Two limits. The prompt log ends at S232 (2026-10-28). The Hype Drop build sessions ran on a second PC;
their 55 prompts were added later as L001 to L055 (`context/prompt-log-laptop.md`) and are not analysed in this record. Reports were sampled, not all read.

---

## 1. Studio history timeline

### Before the revamp (June to mid-September 2026)

| Date | Event | Evidence |
|---|---|---|
| 2026-06-11 | Studio named T-Interactive; workspace created. | `T-Interactive/docs/decisions.md` line "2026-06-11" |
| 2026-06-13 | **Scrap Magnate** published (2 visits). Rojo repo with 39 uncommitted files. Aiden calls it "a failed but valuable lesson" and wants it left alone. | `T-Interactive/games/_archive/scrap-magnate/README.md` |
| 2026-06-13 to 15 | **Brush Your Pet!** (384 visits), probably built on a Taco Simulator template (unconfirmed). Dormant: its questionnaire declares Free-Form User Creation, which forces 16+. | `T-Interactive/games/_archive/brush-your-pet/README.md` |
| 2026-06-16 to 08-28 | **Beastlands** ("Hatch a Beast Army!"), a PetSimulator v1.3 kit reskin, live and monetized (10 passes, 21 products). v52 published 2026-08-28. Creator Hub numbers that day: 431 visits, 1 new player in 56 days, 43% approval, 0 of 250 highly engaged players. | `T-Interactive/games/_archive/beastlands/README.md`; `T-Interactive/docs/session-log.md` entry "2026-08-28 (pm)" |
| 2026-08-28 | Aiden sets the rule "Claude leads end to end; Aiden's gate is launch-eligibility review". Foreman (the studio's CI) is built. Gauntlet is chosen from a five-concept slate. | `decisions.md` lines 2026-08-28; `T-Interactive/docs/2026-08-28-concept-slate.md` |
| 2026-08-30 | The runtime playtest gate is added. Gauntlet v0.1.0 playable; the screenshot shows it shipped pitch black (2 AM clock). | `session-log.md` entries 2026-08-30 |
| 2026-09-04, 09-11 | Two unattended Friday runs ship Gauntlet v0.2.0 and v0.3.0 to the test experience (versions 12 and 13). | `session-log.md`; `T-Interactive/docs/history/STUDIO-2026-09-11.md` |

**Why the early games were set aside.** The concept slate states it directly: both shipped games were public and monetized and sat at 0 of 250 highly engaged players; "almost nobody clicked, and the few who did had no reason to come back inside the first two minutes" (`2026-08-28-concept-slate.md`, "The constraint that picks the winner"). Beastlands also carried kit exploits and a client-driven payment path (`T-Interactive/docs/policies/kit-hazards.md`). Gauntlet was never played by a human for fun and had no experience of its own (`STUDIO-2026-09-11.md`, "Still open"). Aiden cancelled it on 2026-09-21 (`decisions.md`).

### The revamp to an agent structure (2026-09-21)

- Aiden's goal: "name a base genre, and Claude builds the whole game", modelled on ClaudeBlox (`T-Interactive/docs/roadmap-genre-to-game.md`).
- **Adapted from ClaudeBlox** (MIT, read as reference, nothing cloned or run on the PC): the orchestrator-in-`CLAUDE.md` shape, one agent file per specialist, `gamemaster/state.json`, `architecture.md`, `buglist.md`, the eight-step work cycle and the TASK / RESULT / VERIFICATION / DECISION block (`THIRD_PARTY_NOTICES.md`; `T-Interactive/docs/revamp-plan.md`, "Target structure").
- **Deviations** (`revamp-plan.md`, table "What changes from upstream, and why"):
  - Built-in Roblox Studio MCP in place of upstream's standalone `run_code` server.
  - The computer-player drives the game through MCP input tools, not pyautogui on the real keyboard.
  - "One full cycle per run, then report" replaces upstream's "DON'T STOP — EVER"; Aiden's gates are written to `waiting_on_aiden`.
  - The publisher stages only to a Private place; live publish is Aiden's.
  - Hard gates added: a script mirror committed each cycle plus Foreman's static gates (exploit, remote, content, schema, Selene, StyLua).
  - An originality check and kid-safety rules in every agent.
- Phase 1 (same night): the Game Master `CLAUDE.md`, nine agent files written "by a 43-agent workflow with adversarial verification" (~59 min, ~4.8M subagent tokens), `check-agents.mjs` as a gate on the agent files, the mirror tools, the play-test helpers (`session-log.md` entry "2026-09-21 (night)").
- Of the 21 upstream agents plus 5 planned additions, only the nine core agents were ever built; `CLAUDE.md` ("Phase 2/3 agents ... do not exist yet") lists the rest. A tenth agent, `experience-designer`, was added on 2026-10-11 (commit `d614743e`).

### Smoke cycle (2026-09-22, cycle 1)

One button that counts clicks, on a throwaway place. Steps 1 to 7 in 69 minutes, ~1.53M tokens, ~280 MCP calls, 10 agent calls. Reviewer PASS, mirror-gate PASS (6 scripts), playtester 8/8, computer-player `Level completed: yes`. It found four real defects, including a Windows path bug that meant the mirror step "could never have run on this machine" (`session-log.md` entry 2026-09-22; `STUDIO.md` Open risk 0).

### Hold Fast, cycles 2 to 19 (2026-09-23 to 2026-10-10)

| Cycle | Date | What | Stage |
|---|---|---|---|
| 2 | 09-23 | Genre from Aiden (S004, S005); architect designs Hold Fast. Studio closed, nothing built. | none |
| 3 | 09-24 | Aiden makes every game voxel (S008). Voxel kit, design system, voxel re-spec in six architect rounds. | none |
| 4 | 09-25 | M1 "Sail" built; three motion bugs found by Game Master play sessions; 61-patch redesign. | publish went to the wrong route twice, then v28 |
| 5 | 09-25 | Tutorial guide arrows (Aiden's request, S018). | v38 |
| 6 | 09-26 | M1 polish; Foreman fingerprint probe and stage-diff. | not verified |
| 7 | 09-26 | Ground chevron trail (Aiden's reference image, S029). | v55 |
| 8 | 09-26 | Seven LOW items (S035). | v59 |
| 9 | 09-27 | M2 Fight (cannons, practice ship). | v82 |
| 10 | 09-27/28 | M3 Customize, first saved data. | v105 |
| 11 | 09-28 | M4 Treasure, schema v2, glyph rule. | v132 |
| 12 | 09-29 | Charts (daily treasure map). | v147 |
| 13 | 09-29 | Post-Charts LOW batch. | v158 |
| 14, 15 | 09-30 | M5a open-sea foundations and M5b friends routing, both "dark". | v185 (one publish, 10-06) |
| 16 | 10-06 | M5b2 party routing (dark). | v196 |
| 17 | 10-07 | M5c1 Steal (dark). | v210 |
| 18 | 10-08 | M5c2 Splash and chase (dark). | v235 |
| 19 | 10-09/10 | M5d1 Crew core (dark), tested with bot crewmates. | STAGE BLOCKED, waits on Aiden's Alt+P (#42) |

Sources: `session-log.md` entries 2026-09-23 to 2026-10-10; `decisions.md`; `gamemaster/state.json` `last_cycle`, `completed_features`; `STUDIO.md` "Games". Hold Fast never went public. It has been paused at cycle 19 since 2026-10-10.

### The one-shot experiment (2026-10-10/11)

Aiden, S088: "Let's try something new. We struggle to release a project... Let's think of a one shot roblox game. It must be completed within this session." The reason recorded in memory: "the full Game Master cycle cost about 10M tokens a cycle and kept the scope too big to release" (`MEM/oneshot-release-strategy.md`). Giant Pumpkin Weigh-Off was designed, built, reviewed, tested and made Public in one session: about 17 hours wall clock, 19 agent calls, ~10M tokens estimated; Public 2026-10-11 16:01 ET as v39, label Minimal (`T-Interactive/games/giant-pumpkin/state.json`, `measured`, `release`).

### v2 drops, rename, ads, backburner (2026-10-11 to 2026-10-26)

| Date | Release | Live version | Source |
|---|---|---|---|
| 10-11 | v1 one-shot | v39 (v40 re-publish) | master `state.json` `release` |
| 10-12 | Drop 1 "Feel, goals and life" | v99 | `decisions.md` "2026-10-11/12" |
| 10-13 | Drop 2 "The Weigh-Off" (schema v2) | v173 | `decisions.md` "2026-10-12/13" |
| 10-14 | Drop 3 "Room to breathe" | v258 | `decisions.md` "2026-10-13/14" |
| 10-16 | Drop 4 "Prize Pumpkin Season" | v361 | `WT:.../giant-pumpkin/state.json` `v2.drop4.live` |
| 10-17 | Drop 4.1 "The fair comes alive" (NPC life, loading screen) | v570 | `v2.drop4_1.status` |
| 10-18 | Drop 4.1.1 (phone top-bar fix) | v586 | `v2.drop4_1_1.status` |
| 10-21 | Drop 4.1.2 "The fair grounds" (new map layout) | v634 | `v2.drop4_1_2.status` |
| 10-21 | **Renamed Heavyweight Harvest** by Aiden in Creator Hub | | `MEM/heavyweight-harvest-rename.md`; S157 |
| 10-22 | Drop 4.1.3 "The fair's people" (Meshy-sourced cast) | v686 | `v2.drop4_1_3.status` |
| 10-22 | Drop 4.1.4 "Marmalade's rounds" (the cat) | v723 | `v2.drop4_1_4.status` |
| 10-23 | Drop 4.2 "the save update" (schema v4) | v751 | `v2.drop4_2.status` |
| 10-23 | Ad campaign published by Aiden; 60 s video uploaded | | `v2.ads.campaign`; `v2.video_2026_10_23_60s` |
| 10-24/25 | Weekly usage limit stops all work for about 38 hours | | `MEM/claude-weekly-usage-limit.md` |
| 10-26 | Drop 5 "The fair's games" | v796 | `v2.drop5.status` |
| 10-26 | Drop 5.1 (Tractor Pull, Kite Hill, Fair Card) | v867 | `v2.drop51.live_2026_10_26` |
| 10-26 | Drop 5.2 step one (lantern faces, the sit) | published; version number not read | `v2.drop52.ra_published_2026_10_26` |
| 10-26 | **Backburner** (S228): "so we can come up with solutions to improve retention" | | `MEM/heavyweight-harvest-backburner.md` |

The game had 0 visits and 0 daily active users on 2026-10-14 (`STUDIO.md` Open risk 11) and reaches ages 16+ only until 250 highly engaged players. The ad test bought 14 plays for about $33 before Roblox rejected it with no reason given (`WT ... v2.ads.campaign.rejected_2026_10_26`).

### Studio HQ (2026-10-15)

Aiden asked for "a single interface where I can interact with T-Interactives needs" (S107) and then "more modular than this" (S108). Built as a private claude.ai artifact with its own database, plus a daily scheduled sync (`decisions.md` "2026-10-15"; `T-Interactive/docs/hq.md`; `MEM/t-interactive-hq.md`).

### Hype Drop (2026-10-21 to 2026-10-28)

Idea 10-21 (S155 to S166): a rhythm clicker. Two earlier pitches were dropped because Aiden found them already on Roblox. Build started 10-22 on a second machine in parallel; Meshy pilot and phases 2 to 4 on 10-22/23; code cycle 1 on 10-23 to 26; Showtime (cycle 2), story mode (cycle 4) and rigged cast (cycle 5) on 10-26/27; music prompts and local YuE2 generation on 10-27/28 (`HD:.../drop/state.json` `steps_completed`; S229 to S232).

### Policy change (2026-10-26)

After the retention research (S222), Aiden, S223: "Since our games can't show until we have 250 ccr. Let's allow Gacha and loot boxes, pay-for-advantage competition, streak-loss pressure, and free-text player chat". Guardrails kept: odds shown, PolicyService fail-closed, ProcessReceipt-only grants, filtered text only, audience 16+, honest questionnaire (`decisions.md` "2026-10-26"; `CLAUDE.md` "Kid safety ... amended 2026-10-26"; `T-Interactive/docs/retention-research.md`).

### Then VoxelWars (from late October; out of scope here)

`decisions.md` entries from 2026-11-09 on.

### How the process itself changed between games

| Stage | Process | What drove the change | Evidence |
|---|---|---|---|
| Kit reskins (June to August) | Human-led reskin of a purchased kit; Claude applies fixes through the Studio command bar. | Kit exploits; no players. | `beastlands/README.md` |
| Foreman + weekly unattended run (August to September) | CI gates, Rojo build, Open Cloud publish, a scheduled Friday task. | "No Studio and no hands", but nobody played the game for fun. | `STUDIO-2026-09-11.md` |
| Game Master, one cycle per run (09-21) | Orchestrator plus nine specialists; every claim verified through MCP; mirror and gates twice per cycle. | Aiden wanted genre-to-game. | `CLAUDE.md` |
| Design workflows inside a cycle (cycle 3 on) | Architect rounds each checked by 2 to 5 adversarial verifiers before any code. | Long blueprints drifted; HIGH+MEDIUM findings went 19, 11, 8, 10, 6 over five rounds. | `session-log.md` 2026-09-24 |
| Game Master reproduces failures itself (cycle 4) | A play-test failure the player cannot explain is reproduced by the orchestrator before any fix is specified. | Bugs #9, #10, #14 were found this way. | `decisions.md` "2026-09-25 (cycle 4)" |
| Stage proof by fingerprint (cycles 5 to 7) | `probe --fingerprint --version` plus `stage-diff` = IDENTICAL. | A human "published" twice without the build reaching the stage. | `decisions.md` "2026-09-26 (cycle 6/7)" |
| "Dark" slices (cycle 14 on) | A milestone too big to prove in one cycle is split and shipped switched off. | Teleports and two-player features cannot run in Studio. | `decisions.md` "2026-09-30 (cycle 14)" |
| One-shot folder mode (10-10) | Own folder, own state and mirror; scope and design rounds cut, verification kept at full strength; release is Aiden's Alt+P. | 19 cycles and nothing public. | `MEM/oneshot-release-strategy.md` |
| Player-first gates (10-11) | A new experience-designer agent, a direction board Aiden picks from before anything visual is built, "fresh eyes" and "blind play" gates. | Aiden: the UI "feels like its meant to assist the ai developer" (S095). | `giant-pumpkin/prompts/v2-player-first.md` |
| Board first, clean-up last (10-12 on) | Build the review board before removing test helpers; never write "gates passed" before the clean-up; read published-versions at every release. | Aiden pressed Alt+P the moment a session looked ready, many times. | `MEM/aiden-publishes-on-gates-passed.md` |
| HQ page (10-15) | One page of asks and answers across projects, read at run start and written at run end. | Two, then three, parallel projects. | `docs/hq.md` |
| Usage budgeting (10-24 on) | Plan parallel waves against the weekly allowance; resume stopped agents with SendMessage. | The weekly limit stopped work for ~38 h. | `MEM/claude-weekly-usage-limit.md` |
| Retention first (10-26) | Research rules R1 to R8 pasted into architect prompts; monetization rules loosened. | 0 organic visits; rejected ads. | `retention-research.md` |

---

## 2. Per game

### 2a. Hold Fast

- **Hook:** "Your ship is your base and nobody can ever take it, but the treasure in your hold is fair game until you sail it home and bank it." (`gamemaster/state.json` `game.hook`). Aiden's brief was a Sea of Thieves-style game with the ship as base, solo learning first, then ship versus ship, with little stealable (S004, S005).
- **Status:** `game_status: "playable"`, cycle 19, paused. Private. Universe 10767863521 / place 111785691949117, which is both the Team Create build place and the stage. Last proven stage **v235** (cycle 18); cycle 19 ended `STAGE BLOCKED` waiting on Aiden's Alt+P (#42); the newest cloud save v248 already reads IDENTICAL to the build (`state.json` `last_action`). Never public.
- **Size (counted under `gamemaster/src-mirror`, 2026-12-06):** 50 scripts, 31,557 lines. `state.json` `stats`: 50 scripts, 306 BaseParts in Workspace, a 179-part Sloop cloned per player.
- **Blueprint:** `gamemaster/architecture.md`, 27,787 lines. Headings: Core Concept (line 192), Voxel re-spec (335), one section per cycle 4 to 19 (519 to 2248), Originality Check (2339), Content Label, Kit Composition, Retention Design, Core Loop, Service Architecture (2496), Data Flow (5179), Config (5480), Player Data (5952), Monetization (design only), World Layout (6165), UI Brief (7033), Script Modifications (7647 to 18047), Build Order (18082), Part Budget, PLAY-TEST WALKTHROUGH (23720), Risk Areas, Mobile Checklist, WAITING ON AIDEN (27510).
- **Architecture:**
  1. Server-authoritative. `ServerScriptService/Main.server.luau` boots 29 service modules under `Services/`.
  2. Ships are Dynamic and server-owned (`ShipController`, `HelmService`, `ShipRegistry`). Collision group `Characters` never collides with `Ships` on the server; each client keeps only its own character colliding (`decisions.md` "2026-09-25 (cycle 4)").
  3. Combat hits ships only, never avatars (`CannonService`, `ProjectileService`, `HullService`, `AiShipService`; Aiden S077).
  4. Cargo lives only in server memory with one holder per item; banking is the only persistence write (`CargoService`, `BankService`). This makes the purchased steal kits' duplication bug impossible by construction (`decisions.md` "2026-09-23 (cycle 2)").
  5. Saves: `PlayerData` + `PlayerSchema` v2 with an explicit migration, a session lock per load, store `HoldFastPlayer_v1`; Studio never writes the launch store.
  6. Server mode (Harbor or OpenSea) is fixed at boot by pure `MatchmakingRules.modeFor`; `Balance.Server.OpenSeaEnabled` is false in every build before M5g.
  7. Friends and party routing: `HarborRegistry` (MemoryStore `HoldFastHarbors_v1`), `FriendsPort`, `TeleportPort`, `MatchmakingService`; reserved-server codes never leave server memory.
  8. Steal and crews: `StealRules`/`StealService`, `CrewRules`/`CrewService`; a stolen chest has one owner of record, its first victim.
  9. Every remote goes through the shared `RateLimiter`; every tunable is in `ReplicatedStorage/Shared/Config/Balance.luau`.
  10. Client: `ShipHud` (HudController, GuideView, GuideTrail), `ShipwrightGui`, `CrewGui`, and four player scripts (DeckFollow, ShipVisuals, ChartController, StealView). The tutorial guide is client-only presentation with no remote.
  11. World: voxel models generated in code (`T-Interactive/shared-assets/voxel/`, 31 Hold Fast assets listed in `hold-fast-assets.md`), built as unions.
  12. Test hooks are Studio-only DevHooks; helpers are installed into `ServerStorage.AgentHelpers` and removed before staging.
- **Testing done:**
  - Mirror-gate each cycle; last run PASS, 50 scripts, 0 findings, schema v2 unchanged (`state.json` `stats.last_gate_run`).
  - Reviewer: 61 reviewer report files across cycles 1 to 19 (count of files named `*reviewer*` under `gamemaster/reports/cycle-*`); cycle 19 used four lenses (value, Harbor parity, exploits/privacy, client/kid/data).
  - Playtester: structural 8/8 each cycle.
  - Computer-player: 43 report files across the cycles; cycle 19 ran three calls (crew, harbor, treasure), each `Level completed: yes`.
  - Game Master drills: 9 data drills (cycle 10), 15 (11), 22 (12), 31 (15), 35 (16), 43 (17), 29 (19) (`session-log.md`).
  - Design verification before code: e.g. cycle 19 used three design rounds with 4 surveys and 10 verifier calls (`state.json` `last_cycle.agents_called`).
  - Cost of cycle 19: ~300 min, ~1,250 MCP calls, ~10.2M tokens, all estimates (`state.json` `last_cycle`).
  - Bugs: 51 fixed, 16 open, none CRITICAL or HIGH (`gamemaster/buglist.md`, counted by checkbox).
- **Published versions (Private stage):** v28, v38, v55, v59, v82, v105, v132, v147, v158, v185, v196, v210, v235 (table in section 1).

### 2b. Heavyweight Harvest (formerly Giant Pumpkin Weigh-Off)

- **Hook:** "Your pumpkin keeps growing while you're away." Each patch slot holds one giant that never stops growing; harvest any time and it sells by weight (`giant-pumpkin/design-brief.md`, "Hook and loop").
- **Status:** Public on Roblox since 2026-10-11 16:01 ET (universe 10770294697 / place 94361761899405), label Minimal, audience ages 16+. Latest verified live version **v867** (Drop 5.1); Drop 5.2 step one was published 2026-10-26 but its version number was never read. On the backburner since 2026-10-26 (`WT ... state.json` `status`).
- **Size:**
  - master `src-mirror` (the Drop 3 build, v258): 41 scripts, 21,180 lines.
  - `WT` `src-mirror` (the Drop 5.2a build): **71 scripts, 59,901 lines**.
  - The v1 one-shot was 14 scripts (`state.json` `rows_hash`).
- **Architecture:**
  1. Growth is a formula on elapsed time (W = K·√minutes), online and offline with an 8-hour cap (`decisions.md` "2026-10-10/11").
  2. The seed shop restocks every 5 minutes with the same stock on every server (deterministic; drill D6).
  3. Every crop is one data row in `Shared/Config/Content.luau`; every tunable is in `Balance.luau`.
  4. Saves: `PlayerData` + `PlayerSchema`, store `GiantPumpkinPlayer_v1`, schema v1 at launch, v2 in Drop 2 (contest fields), v4 by Drop 4.2, each additive through a migration and guarded by Foreman's schema snapshot.
  5. Money: one `ProcessReceipt` in `MonetizationService`; it waits up to 60 s for a profile that is still loading. 3 game passes and 4 developer products (`state.json` `products`).
  6. The Weigh-Off: `ContestService` runs a 10-minute round on the server clock; places and coins come only from the server and each round pays once.
  7. Season layer: `SeasonService`, `SeasonCalendar`, `StandingsService`.
  8. Fair games (Drop 5 and 5.1): `RegattaService`, `GuessService`, `DucklingService`, `TractorPullService`, `KiteService`, `FairCardService`, `FairRoundService`.
  9. Client: one `FairClient.client.luau` loading 37 modules under `Client/` (Hud, Satchel, WeighIn, GoalPicker, FairFolk, StallCat, Regatta and others); `ReplicatedFirst/LoadingScreen.client.luau`.
  10. World built by numbered, replayable chunks kept in `world/` and `ui/`; Drop 3's world was built beside the live one and switched by `world/d3-90` with a proven undo.
  11. Max Players 6; R15 only.
- **Testing done:**
  - v1: three review lenses with re-reviews (6 reviewer calls), mirror-gate 0 findings, playtester 8/8, six Studio drills D1 to D6, computer-player `Level completed: yes` in 12.5 minutes (`state.json` `verdicts`).
  - Drop 1: review PASS after 7 rounds, playtester 8/8 twice, drills 9/9, walkthrough yes twice, blind play PASS, fresh eyes PASS on run 3 after two real FAILs (`session-log.md` 2026-10-12).
  - Drop 2: 9 reviews, drills 11/11, fresh eyes PASS on run 3, preflight MATCH 40/40 (`WT ... v2.drop2.verdicts`).
  - Drop 3: fresh eyes run 2 still said FAIL and was "read as a pass for an environment drop"; the board showed the FAIL to Aiden (`decisions.md` "2026-10-13/14").
  - 2026-10-23: a three-client local multiplayer test started by Aiden, 10 of 10 PASS; not covered: a seventh player, real accounts (`WT ... v2.multiplayer_test_2026_10_23`).
  - Every release: a preflight comparing every Studio script to the mirror by bytes and hash, then a read-only check of Creator Hub's published-versions record and the place file's Source chunk sizes (`MEM/verify-published-roblox-version.md`).
  - Report volume: `WT ... reports/v2/` has 467 entries.
  - Bugs: `WT ... buglist.md` (134 lines).
- **Published versions:** v39, v40, v99, v173, v258, v294 (work in progress, published by Aiden mid-build), v361, v543, v565, v570, v578, v586, v634, v671, v686, v723, v751, v796, v855, v867, then Drop 5.2 step one (number unread). Sources: table in section 1 and `MEM/aiden-publishes-on-gates-passed.md`.

### 2c. Hype Drop

- **Hook:** "Tap on the beat to hype your crowd until the beat DROPS and the arena erupts; every upgrade is new stage gear that joins the show." (`HD ... state.json` `hook`).
- **Status:** master: `designed (revision 3)`. `HD`: **`playable`**, cycle 5 done 2026-10-27, Private, not staged, not public. Open gates include pricing (#5), the questionnaire (#6, #30), YuE2 commercial rights (#31) and the anthem lyrics (#35).
- **Size (on `HD`):** 36 scripts, 1,308,225 bytes per `state.json` `stats`; 38,771 lines by my count of the mirrored `.luau` files. Map 340 parts.
- **Architecture:**
  1. Server-validated taps with a per-second cap (`RhythmService`, `RateLimiter`); beat maths in shared `RhythmMath`.
  2. "The server is the crowd": everyone's on-beat taps feed one shared drop (`concept.md` pillar 5; `SetService`, `StageService`).
  3. Upgrades are stage gear, one config row plus an asset each (`ProgressionService`, `Config/Content.luau`, `Config/Assets.luau`).
  4. Two modes: a multiplayer arena and a solo Story mode on reserved servers (`ModeService`, `StoryService`); schema v2 with a migration; store `HypeDropPlayer_v1`.
  5. Client: `DropClient.client.luau` plus 17 modules (BeatInput, MusicSync, AnimSync, CameraRig, ShowFx, Showtime, StageFx, CrowdFx, StoryCast, StoryClient, HoloShop, Hud and others).
  6. Art is "Smooth Meshy everywhere": PBR meshes and rigged characters from Meshy, a Hype Drop-only exception to the voxel rule (Aiden, 2026-10-22, `state.json` `decisions`).
  7. Ports reused from Giant Pumpkin's mirror: RateLimiter, DayMath, PlayerData, MonetizationService, Analytics, ButtonFeel, Sfx (`HD ... README.md`).
  8. Content-lint C3 checks every asset id against `content/assets.json`.
- **Testing done (on `HD`):** cycle 1 review PASS in 3 rounds, mirror-gate 0 findings, playtester PASS on run 2, computer-player yes. Cycle 5: review 5a PASS, mirror-gate PASS (36 scripts), playtester run 4 PASS 8/8, computer-player run 4 `Level completed: yes` (StoryCleared 2). A measured play session at 844x390 in the pilot. Foreman self-tests gates 28/28, mirror 24/24 (`state.json` `steps_completed`, `stats`).
- **Published versions:** none public. One private "Publish to Roblox as a new experience" by Aiden on 2026-10-22; later Team Create saves only (`state.json` `place`).

---

## 3. AI models and tools used outside VoxelWars

| Tool or model | Role | Game | Evidence |
|---|---|---|---|
| **Claude Opus 5.5** (main thread) | Game Master orchestrator for almost everything. | all | Evidenced: 1,161 of 1,172 `Co-Authored-By` commit trailers across all branches name "Claude Opus 5.5"; also Opus 5 (1), Sonnet 5.5 (3), Fable 5.1 (5), Fable 5.2 (2) (`git log --all`). S031 names "opus 5.5". |
| **Claude subagents** | Agent files set the model by alias: opus for roblox-architect, luau-scripter, luau-reviewer, experience-designer; sonnet for world-builder, ui-designer, roblox-playtester, computer-player, roblox-publisher; haiku for luau-notes. | all | Evidenced in `.claude/agents/*.md` frontmatter `model:`. Launch counts: transcript scan 2026-12-06 (studio-wide, includes VoxelWars). |
| **Multi-agent workflows** | 43-agent workflow wrote the agent files; 6-agent stage checks; design rounds with adversarial verifiers. | Studio, Hold Fast | Evidenced in `session-log.md` 2026-09-21 (night), 2026-09-25 (eve). |
| **claude.ai chat** | Not evidenced. The "Hold Fast pitch" session (S053 to S059) may have been one; the prompt file does not say which client. | | not evidenced |
| **Claude Cowork scheduled task** | The old Friday 09:00 ET Gauntlet run; folder mount never approved, so runs fell back to Desktop Commander. | Gauntlet | Evidenced in `STUDIO.md` "Pipeline and tooling"; `revamp-plan.md` "Routines". |
| **Claude Design** | Aiden wanted it for 3D models (S004, S008) and a design system (S007). What the repo records is a claude.ai artifact design system "T-Interactive" with live 3D voxel cards, and voxel models generated in code. Whether the "Claude Design" product itself produced them is **not verified**. | Hold Fast | Prompt: S004, S007, S008, S032. Evidenced: `session-log.md` 2026-09-24, 2026-09-25 (design system versions 9, 10). |
| **Claude artifacts** | HQ dashboard with a database; a direction or review board per drop; Hype Drop boards. | Studio, Heavyweight Harvest, Hype Drop | Evidenced: HQ `https://claude.ai/artifact/J64JWkM6Pb5Bcom3yYVQCJ` (`docs/hq.md`); boards A8Kwmvb9..., CfqZ4Kxu..., NF7Njb3Z... (`session-log.md` 2026-10-12 to 14); Hype Drop MgUqyKzh..., UL1bh88C... (`HD ... state.json`). |
| **Pitch deck** | Aiden asked for investor pitch material as a slide deck (S056) and a download link (S059). | Hold Fast | **Prompt only.** No deck file or mention found in the repo. |
| **Scheduled tasks** | `t-interactive-hq-sync`, daily 07:30 local, read-only except the HQ database. | Studio | Evidenced in `decisions.md` "2026-10-15"; `MEM/t-interactive-hq.md`; S110. |
| **Roblox Studio MCP** | The main build and test channel: `execute_luau`, `multi_edit`, `script_read`, `start_stop_play`, input simulation, `screen_capture`, `upload_image` (18 portraits uploaded 2026-10-20). | all | Evidenced throughout `CLAUDE.md` "MCP REFERENCE", every agent report, `WT ... v2.drop5.portraits`. |
| **Roblox generative tools** (`generate_mesh`, `generate_material`, `generate_procedural_model`) | Allowed to world-builder by its agent file. **Not used** in the reports I checked: "Everything is voxel-built" (Hold Fast) and "no generate_mesh / generate_procedural_model / generate_material call" (Giant Pumpkin). | none found | `gamemaster/reports/cycle-004/world-builder.md` line 35; `giant-pumpkin/reports/v2/07-world-builder.md` line 41. "Uploaded by Roblox Assistant" assets: not evidenced outside VoxelWars. |
| **Roblox licensed audio** (Creator Store search) | Sounds chosen from the ProSoundEffects partner library by metadata search; "Nothing here was auditioned". 26 licensed sounds shipped in Drop 1. | Heavyweight Harvest | Evidenced in `giant-pumpkin/reports/v2/04-audio-candidates.md`; `session-log.md` 2026-10-12. Not generative AI. |
| **Claude in Chrome** | Creator Hub storefront, passes and products, settings, questionnaire entry (each with Aiden's yes), Version History and published-versions reads, analytics reads, filling in the Ads Manager campaign up to Publish, extending the CI key, driving the local YuE2 page. | Hold Fast, Heavyweight Harvest, Hype Drop | Evidenced in `decisions.md` "2026-10-10/11"; `MEM/creator-hub-background-tab.md`; `WT ... v2.ads.campaign.filled_by`. Prompts S021, S023, S093, S181, S187, S229. |
| **Computer use** | One click to wake Studio's renderer; the Team Create Reconnect dialog; 3D imports and animation publishing for Hype Drop. Aiden declined it twice for Studio. | Hold Fast, Hype Drop | Evidenced in `STUDIO.md` Open risk 6; `decisions.md` "2026-09-27 (cycle 9)"; `HD ... state.json` steps "pilot P7 ... Claude via computer use"; `MEM/aiden-declines-studio-computer-use.md`. Prompt S044. |
| **Meshy (text_to_3d, meshy-t2.5)** | 7 props: Duckling, MotherDuck, PumpkinBoat, PedalTractor, then v2 retries of three. 35 credits. Each was voxelized before use; picks were v2 for three and v1 for the mother duck, "cleaned by rule". | Heavyweight Harvest (Drop 5) | Evidenced in `WT ... v2.drop5.meshy`; `WT ... reports/v2/189-converter-meshy-v2.md`. Counts match transcript scan 2026-12-06. |
| **Meshy (text_to_image nano-banana-2, then image_to_3d meshy-t2.5)** | 11 concept pictures, 10 textured character models and an untextured cat: 221 credits, balance 1,418 to 1,197. Each person was "rebuilt as a voxel R15 rig"; hand-held props and the 8x8 faces were hand rules because "Meshy's 3D step drops hand-held props". Shipped as the ten voxel rigs and Marmalade in Drop 4.1.3 (v686). | Heavyweight Harvest | Evidenced in `WT ... v2.drop4_1_3.meshy`, `.done_in_studio`; `WT:T-Interactive/shared-assets/voxel/src/giant-pumpkin/meshy-folk/README.md`; `WT ... reports/v2/198-...characters-board.md` item #5. |
| **Meshy (Hype Drop)** | Style sheets, speaker and gear meshes (14), a rigged crowd fan with clips, DJ VOLT, 5 venues and arena props (12 meshes), rigged HOOPLA and KNOX with 3 clips each. Ledger 976 of Aiden's 1,000-credit cap. These shipped into the Private build as smooth PBR meshes. | Hype Drop | Evidenced in `HD ... state.json` `steps_completed`, `decisions`; `HD ... reports/07, 08, 10, 11`. |
| **Gemini** | Aiden used it himself for ad ideas; its characters "look much better than ours" and started the cast refresh. No Gemini output is in the repo. Added 2026-12-06: five Gemini chats are now captured in `screenshots/gemini/` (ad board, rename, incubator concepts, market data, fishing prompt); see `context/gemini/README.md`. | Heavyweight Harvest | **Prompt only** (S118; quoted in `WT ... v2.ads.request`). |
| **Blender** | Headless Blender bakes each Meshy GLB to a voxel grid (`bake_character.py`). The Blender MCP "is still not connected". Aiden asked whether Blender would beat Claude Design (S032); Blender imports for Hold Fast stayed an open gate (#10). | Heavyweight Harvest; Hold Fast (question only) | Evidenced in `WT ... meshy-folk/README.md` "Rebuild"; `reports/v2/189`; `gamemaster/state.json` waiting #10. |
| **YuE2 / GROOVE through Pinokio** (local open music model) | Claude wrote prompt packs (style tags and section-tagged lyrics) with a checker; lyrics were reviewed by luau-reviewer. Aiden asked Claude to drive the local generator in Chrome (S229) and run 4 to 6 takes per track overnight (S230). The pasted batch log shows 40 takes: 30 complete, 10 failed with `CUDA out of memory` on a 16 GB GPU (all four `garage_firstdrop` takes failed). | Hype Drop | Prompt packs evidenced in `HD ... drop/music/README.md`, `music/prompts/*.json`. The generation run and its failures are **prompt only** (S229 to S232). **What shipped: nothing verified**; the branch ends 2026-10-27 and has no `intake/` batch. Rights check is an open gate (#31). |
| **AI video** | No generative video model was used. The 1:41 flythrough and its 60 s cut were made by Claude's own pipeline: a frame-stepped camera director in Studio play sessions, ffmpeg capture, titles, and "an original 120 BPM soundtrack synthesized in code by a subagent". Roblox rejected the 60 s cut as not real gameplay. | Heavyweight Harvest | Evidenced in `WT ... v2.video_2026_10_23.how`, `v2.video_2026_10_23_60s`; `MEM/roblox-video-slot-gameplay-only.md`. |
| **Web research** | Five papers Aiden named plus two outside sources became rules R1 to R8; a market snapshot; a retention-and-ads report; the architect's originality checks; Roblox's omni-search API for originality. | Studio, all games | Evidenced in `docs/retention-research.md` (Sources table); `docs/research/market-2026-09.md`; `WT ... reports/v2/100-research-retention-and-ads.md`; `MEM/roblox-originality-search.md`. |
| **Foreman** (studio CI, written by Claude) | Static gates R1-R3, E1-E5, C1-C3, S0-S3; `mirror-gate`; `probe`, `stage-diff`, `schema-snapshot`; the CI-key stage guard. 972 lines in `foreman.mjs`. | all | Evidenced in `T-Interactive/pipeline/` (`lib/`, `tests/`). Not an AI model. |
| **Selene, StyLua, Rojo** | Vendored lint, format and build tools (`pipeline/vendor/*.exe`). Rojo builds were used for Gauntlet; the later games are Studio-first. | all | Evidenced. Not AI. |
| **Open Cloud** | Luau execution probe of a staged place with the scoped CI key; never pointed at a public universe. | Hold Fast, Gauntlet | Evidenced in `CLAUDE.md` "Secrets", "Open Cloud facts". |

---

## 4. Cases where AI made mistakes, failed or misled

| # | What went wrong | How it was caught | Fix | Citation |
|---|---|---|---|---|
| 1 | **Publish sent down a route that could not work.** The publisher agent twice told Aiden "open the test place, press Publish", which cannot move a build living in another place. The stage stayed at version 13 after two "published" messages. | A 6-agent stage check with an Open Cloud fingerprint; Aiden: "it published to the HOLD FAST place, not the test one" (S019). | Publisher file rewritten; decision B (stage per game); stage counted only with a probe plus Version History. | `session-log.md` 2026-09-25 (eve), (late); `decisions.md` "cycle 4/5" |
| 2 | **v1 UI built for the agents, not the player.** The architecture specified the UI "as a wiring list: element names, Scale coordinates and literal label strings"; the ui-designer could only restyle; "Nobody owned the player's experience." Every gate had passed. | Aiden played it (S095). | New experience-designer agent, direction boards, fresh-eyes and blind-play gates, rule "Test hooks never shape the UI". | `giant-pumpkin/prompts/v2-player-first.md` "What went wrong in v1" |
| 3 | **A black build shipped.** Gauntlet v0.1.0 "shipped at 2 AM, pitch black"; no assert caught it. | A screenshot. | Visual review each cycle. | `session-log.md` 2026-08-30 (later) |
| 4 | **A recorded lesson that was never enforced.** Two memory files said the playtest "asserts daytime". It did not: "the daylight assertion ... did not exist". | The 2026-09-11 run read the test file. | Real lighting assertions; the rule "a lesson recorded in memory is not a lesson enforced in code". | `STUDIO-2026-09-11.md` "The second unattended run" |
| 5 | **`.ps1` encoding bug.** Two launcher scripts were UTF-8 without a BOM and held em-dashes; PowerShell 5.1 read one byte as a string delimiter, so Studio "could never be opened". Broken from 2026-08-30 to 2026-09-04. | The first unattended weekly run. | Every `.ps1` saved with a BOM; rule in `CLAUDE.md`. | `STUDIO-2026-09-11.md` "The weekly cycle ran itself"; `decisions.md` 2026-09-04 |
| 6 | **Two Beastlands fixes would have broken live purchases.** Claude wrote server gates for remotes whose paid flows grant from the client after `PromptPurchaseFinished`. | Claude found it "mid-flight" before publishing. | Both fixes cut; rule "grep the client for who fires it" and Foreman's R2 remedy. | `session-log.md` 2026-08-28 (late); `CLAUDE.md` Constraints |
| 7 | **A green test suite on a dead server.** Headless verify passed 6/6 on a build whose server never started (`GetDataStore` at module scope). | The new runtime playtest gate. | Lazy persistence; `ship` needs a runtime record keyed on the build hash. | `STUDIO-2026-09-11.md` "The runtime gate closes that hole" |
| 8 | **The mirror tool could never have run on Windows.** `write-mirror.mjs` built `C:\C:\Users\...`. Also the architect's blueprint had the spawn facing the wrong way. | The smoke cycle. | `fileURLToPath`; architecture corrected. | `session-log.md` 2026-09-22 |
| 9 | **A false HIGH bug, then a wrong dismissal.** The computer-player blamed a self-incrementing counter on a DataStore the place did not have. On its second issue, "the Game Master's first dismissal of it was *also* wrong". | A controlled 20-second observation; `mouse.Target` as ground truth. | Tooling notes in `luau-notes.md`. | `session-log.md` 2026-09-22 |
| 10 | **Long outputs silently truncated.** A ~200 KB architecture overran one message and "rounds 1, 4 and 5 were verified from a tail". In cycle 2 a re-emitted copy "drifted in wording". | The Game Master compared against subagent transcripts. | Revisions come back as find/replace patch lists; overrun output is rebuilt from the transcript before verification. | `session-log.md` 2026-09-23, 2026-09-24; `decisions.md` "cycle 3" |
| 11 | **Practice ship AI that could not fight.** It turned as slowly as the player: 25 to 47% of approaches circled until respawn, and only 31 to 41% anchored where it could shoot. | Review round 2, proved by a simulation. | Turn rate x3, far-side rounding, settle parallel. | `decisions.md` "2026-09-27 (cycle 9)" |
| 12 | **Originality claimed from web search.** Claude pitched Meteor Smash, then a hydraulic-press clicker, as open niches; both existed. | Aiden (S159, S160, with the Roblox link). | Use Roblox's own search API and cite the hits. | `MEM/roblox-originality-search.md`; `decisions.md` "2026-10-21" |
| 13 | **Exaggerated video rejected by Roblox.** The 60 s "Marmalade's big day" cut used a posed stunt-double cat and added effects. Honest detail: the session told Aiden the slot takes authentic gameplay and recorded the risk; Aiden chose to keep the style (S195). The refusal still used one of three monthly uploads. | Roblox moderation; Aiden reported it (S218). | A real-gameplay cut on 2026-10-26; memory rule. | `WT ... v2.video_2026_10_23_60s.review_risks`; `MEM/roblox-video-slot-gameplay-only.md` |
| 14 | **Usage-limit stop.** "three parallel subagents used about 1.5 M tokens in about 2 hours"; the weekly limit stopped every agent for about 38 hours during Drop 5. | The API error. | Budget parallel waves; resume agents with SendMessage. | `MEM/claude-weekly-usage-limit.md`; S211 "Try again" |
| 15 | **Meshy results rejected or reworked.** First batch: "a thin adult duck; the opening cut into the front; a pedal car". Second batch still left the boat without a seat. Character models lost their hand-held props. | Voxelized renders compared against the concepts. | Sharper prompts (15 more credits), then hand rules for the seat, props and faces. | `WT ... v2.drop5.meshy.batches`; `reports/v2/189`; `reports/v2/198` item #5 |
| 16 | **Ad campaign not watched.** The plan said the Game Master reads the numbers daily. It did not, and did not add ads 9 and 10; "the rejection was caught by Aiden". About $33 for 14 plays. | Aiden's screenshot (S226, S227). | No new ad set until Aiden asks. | `WT ... v2.ads.campaign.rejected_2026_10_26.not_done` |
| 17 | **Shipped defects the agents' tests passed.** The satchel flickered (S104); the loading screen "lasted less than a second and assets were still loading" (S119); the seed cart drove backwards live in v173; three glyphs drew as empty boxes, one "live since M1". | Aiden's play and video; UI captures. | Fix rounds; a glyph rule; a 6-second loading floor (S120). | `decisions.md` "cycle 11 ... Every glyph must render"; `session-log.md` 2026-10-14 |
| 18 | **"Gates passed" announced before the clean-up.** Drop 1's announcement came five seconds after test helpers were removed; v565 went out holding "a stale test lock"; v855 went out with helpers inside (inert). | Reading published-versions afterward. | Board first, clean-up and preflight last, never write "gates passed" early. | `MEM/aiden-publishes-on-gates-passed.md`; `WT ... v2.drop51.live_2026_10_26.earlier_publish` |
| 19 | **Captures of the wrong window.** Cycle 8's first screenshots "turned out to be pictures of the Claude app covering Studio". | Looking at them. | Capture tool reads Studio's own window (PrintWindow). | `session-log.md` 2026-09-26 (evening) |
| 20 | **Hype Drop:** Meshy animation clips came out mirrored; the Meshy key returned 401; the display-hold script "was refused this cycle by Claude Code's auto-mode safety check". | Limb-side play checks; the key check; the refusal. | `<Name>_Fixed` clips republished; a key script; gate #22 raised to Aiden. | `HD ... state.json` steps "Phase 3", waiting #22; `HD` commit log 2026-10-22 |

---

## 5. Cases where Aiden questioned, corrected, redirected or rejected AI output

| # | S-number | Quote | What changed |
|---|---|---|---|
| 1 | S005 | "I don't want too much to be stealable otherwise players will leave in rage" | The steal layer became a rule: only unbanked voyage cargo is stealable (`decisions.md` cycle 2). |
| 2 | S008 | "I want all of my games as for now to be voxel." | Voxel kit, design system update and a full re-spec before M1 (`decisions.md` 2026-09-24). |
| 3 | S019, S020 | "it published to the HOLD FAST place, not the test one" then "B" | Decision B: stage per game; Foreman stage guard. |
| 4 | S021 | "you have access to claude in chrome" | Version History is read in Chrome from then on instead of asking Aiden. |
| 5 | S029 | "Arrows are a good start ... However, It doesn't look very visible. Take a look at the first image sent." | Cycle 7's ground chevron trail; Aiden then limited the camera tilt to spawn and boarding. |
| 6 | S049 | "Explain the gameplay system before we keep going further" | A content-expansion brief and a fixed milestone order (`decisions.md` "Content expansion order"). |
| 7 | S077 | "cannons only damage ships" | Questionnaire question #7 settled; no avatar combat. |
| 8 | S084, S085 | "Can we not use bots to test it?" then "Continue with option 1" | Crew gate carried by Studio bot crewmates; real two-player proof deferred to M5g. |
| 9 | S088 | "We struggle to release a project. I want to switch it up." | The one-shot mode. |
| 10 | S095 | "the ui feels like its meant to assist the ai developer while building the game rather than for the user playing it" | The v2 prompt, the experience-designer agent, the player gates. |
| 11 | S100 | "Everything is in too close of proximity. Space it out." | Drop 3 "Room to breathe". |
| 12 | S108 | "It needs to be more modular than this." | HQ rebuilt around project rows Aiden can add and group. |
| 13 | S136 | "Let's pushback ads. I want to continue through content updates." | Ad wave moved; content drops first. |
| 14 | S145 | "I am still unhappy with the layout of the environment ... The player can leave the boundries." | A layout audit, plan and board before more content; Drop 4.1.2. |
| 15 | S159, S160 | "meteor smash has already been made" / "I like the idea. However, it has already been made." | Both pitches dropped; originality checked with Roblox's search API. |
| 16 | S166 | "HYPE DROP, Afterglow look, keep the gear" | Overruled the blueprint's prestige reset; the architect revised it. |
| 17 | S164 | "no I will make the thumbnails" | Claude stops offering to make or upload them. |
| 18 | S183 | "It's been 5 minutes I haven't seen anything new yet" | Clarified; Aiden then saw the cat moving (S184). Later rule: say on screen when the next chance comes. |
| 19 | S197 | "The cart randomly does a cut spin when the cat jumps off" | The video cut was fixed before upload. |
| 20 | S208, S209 | "why are we waiting until the 5th? I want drop 5 in asap" | Schedule compressed; scope cut to "Core games first" (`WT ... v2.drop5.timeline_fast`). |
| 21 | S219 | "I click the paddle button and it feels like I only move an inch ... Let's make the game better for the players." | Became Drop 5.2 "the player's feel" (`MEM/aiden-wants-game-feel.md`). |
| 22 | S228 | "Let's put Heavyweight Harvest on the backburner for now so we can come up with solutions to improve retention." | Work parked; retention research and the policy change follow. |

Also worth one line each: S129 "output isn't an option" (Claude's instruction named a Studio menu item Aiden did not have); S138 "don't forget you have access to meshy api" (a reminder to use an available tool); S032 "would allowing claude to use blender be better then the claude designs 3d component feature?" (questioning the tool choice).

---

## 6. Cases where AI did well

1. **The smoke cycle found four real defects** "none of them in the happy path anyone would have tested by hand", including a reviewer-found memory leak (`session-log.md` 2026-09-22).
2. **The reviewer caught a real money bug before release:** a receipt re-sent at join was refused while the profile loaded (`decisions.md` "Receipts wait for a loading profile"; `giant-pumpkin/reports/05-luau-reviewer-server-security.md`).
3. **A laundering exploit closed on paper:** a review found two accounts could launder a stolen chest back to full value; the redesign made the first victim the only owner of record (`decisions.md` "2026-10-07 — Cycle 17").
4. **Refusing to fake a test.** When Studio could not render, "The Game Master does not work around a declined grant with synthetic input" and the cycle stopped at step 5 (`decisions.md` "2026-09-27 (cycle 9) — No play-test without rendering").
5. **Catching a publish that never happened.** On 2026-10-06 Version History showed "the publish Aiden remembered had not happened" (`session-log.md` 2026-10-06).
6. **Proving a Roblox-side change instead of waving it through.** Re-probing the immutable v105 showed Roblox's servers had updated three player scripts (`decisions.md` "A Roblox engine update ... is recorded").
7. **Recovering a dropped Team Create session** and proving the place "byte for byte against the last mirror (36/36 scripts, parts and tags)" before any agent wrote again (`decisions.md` cycle 11).
8. **Finding a duplication bug in two purchased kits** by reading their `.rbxl` files, then designing so the bug cannot exist (`session-log.md` 2026-09-23).
9. **A game public in one session** with every gate at full strength: about 17 hours, 19 agent calls (`giant-pumpkin/state.json` `measured`).
10. **The fresh-eyes gate worked as designed:** it "failed twice and drove the goal-chip design; both failures were real" (`decisions.md` "2026-10-11/12").
11. **A 258,048-case comparison** by a reviewer proved only the intended guide cases changed (`session-log.md` 2026-09-29 afternoon).
12. **A three-client multiplayer test** answered Aiden's question the same day, 10 of 10, with what it did not cover stated (`WT ... v2.multiplayer_test_2026_10_23`).

---

## 7. Prompting strategy across the studio's life

### Measured from the prompt file (232 prompts, 23 sessions; pasted blocks excluded from word counts)

| Period | Prompts | Mean words | Median | 3 words or fewer | 25 words or more |
|---|---|---|---|---|---|
| S001 to S060 (setup, Hold Fast start, pitch) | 60 | 12.0 | 6 | 19 | 8 |
| S061 to S087 (Hold Fast cycles 12 to 19) | 27 | 2.7 | 2 | 19 | 0 |
| S088 to S153 (one-shot, Drops 1 to 4.1.2) | 65 | 20.8 | 7 | 11 | 12 |
| S154 to S232 (Hype Drop, Drops 4.1.3 to 5.2, research, music) | 78 | 12.2 | 7 | 23 | 8 |

By tag: Heavyweight Harvest 119, Hold Fast 79, Hype Drop 9 (+4 music), Studio HQ 6, Hold Fast pitch 5, Studio research 4, setup 3, tools 2, other 1.

### Early prompts (S001 to S060)

- A few long vision prompts set direction (S004, 120 words; S005; S029 with a reference image), then long runs of status tokens: "go", "continue", "published", "done", "?".
- The structure lived in `CLAUDE.md` and the agent files, not in the prompt. "run the smoke cycle" (S002) and "build M1" (S015) work because the repo defines them.
- Aiden's role was mostly physical gates: saving, publishing, opening Studio, waking the screen (S024, S034, S062).
- By S061 to S087 every prompt is two words on average. Aiden steered only twice in that stretch (S077, S084), and the game moved further from release each cycle.

### Later prompts (S088 on)

- Prompts turn into **player feedback in his own words**, often with screenshots or a video (S095, S100, S104, S115, S145, S153, S219). These are the prompts that changed the product.
- **Constraints up front:** S088 gives a time box, a size limit and a success measure in three sentences.
- **Choice shorthand:** answers such as "1 b / 2 keep them for patches / 3 The pumpkin Regatta / 4 Personal bests" (S113), "A, tag, alive, bun, keep all" (S167), "A, A, A, A, A, OK" (S176). Claude had started ending turns with numbered options and boards, so a decision costs Aiden one line.
- **Standing permissions stated once:** "You have access to my full credits" (S142), "published, ok to check Chrome" (S126).
- **Tool setup with a safety clause:** "Do not ask me to paste an API key into this chat." (S121).

### What S096 shows about handoff between sessions

S096 (475 words) is the opening message of a new session and was drafted with Claude at the end of the previous one, after S095's "Let's prompt engineer a new prompt". It contains:
- **Background** with exact identifiers (universe, place, v39, frozen commit `db7a338`, schema hash), so the new session does not have to rediscover state.
- **The human's verdict** as four named problems, with the diagnosed cause.
- **Decisions already made** (two drops, a mockup board first, a new session).
- **Constraints** written as prohibitions (never publish work in progress; never touch `gamemaster/`; never request computer use for Studio).
- **A pointer to a brief in the repo** (`prompts/v2-player-first.md`, 16 KB) rather than pasting it, plus an explicit override: "For this run it replaces CLAUDE.md's one-cycle stop".
- **Numbered steps with a hard stop**: "STOP and ask Aiden to pick before anything visual is built."
- **A definition of done** that allows an honest partial: "or an honest PARTIAL report names the exact step reached".
- **A shared notes folder** for sibling sessions.

The pattern (short chat prompt + long versioned brief file + state files + memory) replaced relying on one long conversation. The same shape appears in `prompts/drop3-environment.md` and in `docs/prompts/phase1-kickoff.md` and `smoke-cycle.md` from September.

### What worked and what did not

- **Worked:** keeping durable instructions in files; verification written into the orchestrator; boards with two real options; Aiden's play notes as the scope of a drop; quoting his exact words into state files so later sessions inherit them.
- **Did not work:** "continue" for weeks on Hold Fast produced 19 correct cycles and no release; passing gates did not mean the game felt good (S095, S219); an AI-drafted plan nobody enforced (the daily ad read); permission-shaped prompts read too loosely by agents (the publish route, the release announcements).

### The 20 most substantive prompts

| S | Date | One line |
|---|---|---|
| S004 | 09-23 | The Hold Fast vision: Sea of Thieves clone, ship as base, solo then PvP, Claude Design for 3D models. |
| S005 | 09-23 | Add a steal layer from Roblox's template, but limit what is stealable. |
| S008 | 09-24 | All games voxel; start making 3D assets in Claude Design. |
| S018 | 09-25 | After testing the tutorial: add arrows pointing where to go. |
| S029 | 09-26 | Arrows not visible enough; reference image; feedback on rudder and animations. |
| S031 | 09-26 | Plan an asset library the model can pull from so content is not lost. |
| S033 | 09-26 | Pirate voxel reference pack: what can we design from it, where does it go? |
| S051 | 09-28 | Asks Claude, as author of the documents, what content to add. |
| S056 | 09-28 | Investor pitch as a slide deck with named sections and the logo. |
| S084 | 10-09 | Can bots test crews instead of real players? |
| S088 | 10-11 | The one-shot brief: one session, small, solid concept, high retention. |
| S095 | 10-11 | The UI feels made for the AI developer; write a new prompt. |
| S096 | 10-11 | The handoff prompt for v2 (background, constraints, steps, definition of done). |
| S100 | 10-13 | Environment too cramped and empty outside; plan for future updates; use a worktree. |
| S101 | 10-15 | Content is the weakest link; months of engagement; a fall drop with ads. |
| S107, S108 | 10-15 | One interface for all projects, then "more modular". |
| S115 | 10-16 | NPC liveliness and a loading screen showing each ride. |
| S145 | 10-20 | Layout still wrong; plan the space before adding content. |
| S153 | 10-21 | Custom NPCs through Meshy; the hello popup hides the wave. |
| S173 | 10-22 | Players wait instead of act; think of ideas to make pumpkins engaging. |
| S219 | 10-26 | Detailed play notes on feel: regatta, hay bale, interaction animations. |
| S222, S223 | 10-26 | Read five retention papers and apply them; then lift the monetization and chat limits. |

(22 rows; two pairs share a line.)

---

## 8. Personas, user stories and requirements documents

**None of these games has a personas document, a user-story list or a formal requirements specification.** A search for "persona" and "user stor" outside VoxelWars and the `submission/` folder found only unrelated uses of the word "personal" in Hold Fast's architecture.

The closest things that exist:
- **A one-paragraph target player** in `T-Interactive/games/giant-pumpkin/prompts/v2-player-first.md`, "Who we're designing for": 16+ at launch, a fan of cosy sims, usually on a phone in landscape, with a first-session test (10 seconds, 60 seconds, 5 minutes) and nine player-experience principles ("The bar").
- **Fixed design input:** `giant-pumpkin/design-brief.md` (Aiden's decisions, 2026-10-10) and `games/drop/concept.md`.
- **Architecture documents as the requirements:** `gamemaster/architecture.md`, `giant-pumpkin/architecture*.md`, `games/drop/architecture.md`. Each carries a hook, an originality check, a content-label plan, a retention design, remotes with validation, a build order and a PLAY-TEST WALKTHROUGH with the attribute that proves the goal (required by `CLAUDE.md`, "roblox-architect ... Verify").
- **Acceptance evidence in place of user stories:** the first-session diary (`giant-pumpkin/reports/v2/00-first-session-diary.md`), the fresh-eyes and blind-play reports, and Aiden's play notes (`WT ... reports/v2/aiden-play-notes-2026-10-26/`).
- **Audience and platform rules:** `T-Interactive/docs/policies/audience-gate.md`, `docs/research/market-2026-09.md`.
- **Hold Fast's M5g live test script** in `gamemaster/architecture.md` (PLAY-TEST WALKTHROUGH, steps L0 to L13) is a written acceptance test for Aiden to run.
- Gauntlet's concept slate lists an audience line per concept ("9–15, the core Roblox obby ... audience"), which is the nearest thing to a persona from the earlier period (`docs/2026-08-28-concept-slate.md`).

---

## Not verified (collected)

- Which client the "Hold Fast pitch" session ran in, and whether a deck file was produced.
- Whether the "Claude Design" product (as opposed to a claude.ai artifact plus code generators) produced any Hold Fast asset.
- The stage version for Hold Fast cycle 6.
- The version number of Heavyweight Harvest's Drop 5.2 step one.
- The outcome of the YuE2 music run after S232, and whether any generated track reached the game.
- Total Meshy spend across the account (the repo gives per-batch figures and two balances; Hype Drop's ledger reads 976 of a 1,000 cap).
- Prompts from the Hype Drop build sessions on the second machine (absent from the prompt file).
