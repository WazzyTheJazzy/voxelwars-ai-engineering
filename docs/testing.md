# VoxelWars: testing strategy and results

A Roblox game cannot be unit-tested outside the engine in any useful way: the rules depend on
physics, replication and services that exist only in a running place. So the strategy is layers,
from cheap static checks on the source to a human with a phone. Each layer catches what the one
before cannot. Examples of real catches are in section 10.

| # | Layer | Run by | Catches |
|---|---|---|---|
| 1 | Static gates on the mirrored source | Tool | Exploit patterns, schema changes, lint, format |
| 2 | Code review | Reviewer agent | Logic, security, data loss, dead paths |
| 3 | In-Studio check suite | Harness modules, called by an agent | Game rules, through the real services |
| 4 | Structural test | Playtester agent | Missing scripts, broken wiring, budgets, a server that does not boot clean |
| 5 | Play session | Computer-player agent | The goal cannot be reached by actually playing |
| 6 | Look review | Experience-designer agent | Screens that do not match the approved board |
| 7 | Preflight | Orchestrator | Test hooks, wrong switch values, an unreviewed script |
| 8 | Published-version proof | Orchestrator | The live version is not the build that was tested |
| 9 | Human play | Aiden | Feel, sound, a real phone |

## 1. Static gates

`node tools/pipeline/foreman.mjs mirror-gate` runs over the mirrored scripts on every round. It
blocks on CRITICAL and HIGH and has no force flag. The gate ids are listed in `security.md`
section 3. Config: `project-records/foreman.json`, `selene.toml`, `stylua.toml`.

- First run, 2026-10-28: FAIL.
- Latest run, 2026-12-01: 166 scripts, 0 findings, schema v4.
- 17 saved gate reports are in `agent-reports/v1/gate-*.json`.

The gates are tested themselves, in `tools/pipeline/tests/`:

| File | Checks passed | Proves |
|---|---|---|
| `gates.test.mjs` | 54 of 54 | Each gate fires on a bad fixture and is quiet on a good one |
| `mirror.test.mjs` | 24 of 24 | The mirror writer refuses a truncated or altered page |
| `schema-snapshot.test.mjs` | 158 of 158 | The save-format baseline |
| `stage-diff.test.mjs` | 312 of 312 | The comparison of a staged version with the mirror |
| `stage-guard.test.mjs` | 419 of 419 | The API key guard refuses every target not allowed |

**Run on 2026-12-06: 967 checks, 0 failures.** The full output of each run is in
[`test-results/`](test-results/), with the VoxelWars static gate (`mirror-gate-voxelwars.txt`:
166 scripts, 0 findings) and the agent-file check (10 of 10 pass).

These runs were made in the studio repository, because three of the five files expect its folder
layout. From a clone of this repository, `gates.test.mjs` and `stage-guard.test.mjs` run as they
are (`node tools/pipeline/tests/gates.test.mjs`) and both pass; the other three stop on a missing
path, not on a failed check.

## 2. Code review

The `luau-reviewer` agent is read-only. It must give exact replacement code for each issue, judge
every gate finding as FIX or FALSE POSITIVE with a reason, and end with `VERDICT: PASS` or
`VERDICT: NEEDS FIXES`. The scripter fixes; the reviewer reads again; the loop ends at PASS.

- 121 reviewer reports. Some loops ran to round 8.
- From Release 3, three reviewers read each change through different lenses: correctness,
  security, publish safety.
- In the multi-agent workflows, each finding of MEDIUM or above is given to two or three "skeptic"
  agents whose job is to refute it. A finding refuted by all of them is dropped.

## 3. In-Studio check suite

**Where.** `src/ServerStorage/VoxelTest/` (21 harness modules, 44,694 lines) and eight client
probes in `src/StarterPlayer/StarterPlayerScripts/Controllers/*Probe.luau` (18,998 lines).

**How it runs.** The server loads the harnesses only in Studio. An agent starts a play session and
calls a check through a BindableFunction. Results are written as attributes (`ChecksPassed`,
`ChecksFailed`) that the orchestrator reads back itself.

**How many.** 146 check ids: C01 to C130, C133 to C135, C150 to C154, C170 to C177.

| Harness | Checks | Area |
|---|---|---|
| BotHarness | C01 to C19, C126 to C129 | Matches, bots, queue fill |
| MetaHarness | C20 onward | Hub, economy, receipts, policy |
| TrainingHarness | C63 to C103 | Controls, bow, blocks |
| AudioHarness | C104 to C113 | Sound rows |
| WorldHarness | C114 to C123 | Hub dress, town, vault; boot with switches off |
| ArenaHarness, GearHarness | C124, C125 | Decor, class gear |
| Kit, Wardrobe, Fx, Loot, Wear, Feel | C130 to C153 | Release 2 |
| Gameplay, Loop | C170, C171 | Release 3 |
| LoadHarness, MapHarness | C172 to C177 | Release 4 |

**Kinds of check.**

- *Rule checks*: a real match with bots, then assert the outcome.
- *Case tables*: pure functions against a table of inputs and expected outputs (queue fill, launch).
- *Control first*: the check is first run against a deliberately broken copy and must fail, then
  against the real code and must pass. This exists because early checks were found that could not
  fail (section 11).
- *Measured checks*: frame-time bands under load (C174), real audio levels (C153), frame light
  readings (C133).
- *Switch-off boot*: C114 boots the game with every new switch off, to prove that what a publish
  would ship today still works.

## 4. Structural test

The `roblox-playtester` agent derives a manifest from the architecture document and checks the
place against it. Eight tests, each PASS or FAIL: Game Structure, Scripts Substance, RemoteEvents,
World/Spatial/Path, UI Structure, Tags/Config Wiring, Performance/Content, Server Boots Clean.
31 reports.

## 5. Play sessions

The `computer-player` agent plays through the MCP with real keyboard and mouse input, following the
architecture's walkthrough, in a bounded number of rounds. "Level completed: yes" is accepted only
with the value of the attribute that proves the goal. 29 reports; across them "yes" 33 times and
"no" 6 times. Every session must end `PLAY SESSION STOPPED: yes`.

## 6. Look review

The `experience-designer` agent in `look` mode judges ordered screenshots against the approved
board and returns a numbered punch list. The first look pass returned 18 items from 22 screenshots.

## 7. Preflight

Before the release board says "ready", a read-only table of expected and actual values must match
on every row: prices, each switch line, the schema version, the migration body, the gate report,
and that every script in Studio equals the committed mirror byte for byte. Release 4 Wave A:
22 of 22 rows. A clean-up chunk first removes anything that must not ship.

Before the first large publish a full audit listed what it would carry: 65 scripts added,
47 modified, a save-format change never migrated live (`agent-reports/v1/publish-audit-v53.md`).

## 8. Proof of the published version

The agents cannot publish, and a Team Create save also makes a version number, so "published" needs
proof. After Aiden publishes, the orchestrator reads Roblox's published-versions list in his
browser, downloads that version's place file, and compares the sizes of the script Source chunks
with the sizes predicted from Studio and the mirror. The previous version is the control: it must
not match. Then the save-format baseline is recorded for the schema gate.

## 9. Human tests

Aiden played each build and tested live versions on his phone (v451, v488, v746, v752, v757). His
notes are prompts P039, P041, P044, P051, P094, P095, P210, P216 and others. Section 11 shows why
this layer could not be replaced.

## 10. Real catches

| # | Layer | What it caught | Evidence |
|---|---|---|---|
| 1 | Static gate | Two identical if-branches in `ArenaDecor.pickVictim`; the build was blocked | `agent-reports/v1/luau-reviewer-arenas.md` |
| 2 | Review | Murder Mystery named the murderer: the Kills counter rose live at each kill | same file; now pinned by C126 |
| 3 | Check suite | C150: eight kit titles showed with no lock | `luau-scripter-k3a-play.md`; fixed, 8 of 8 |
| 4 | Check suite | C153 failed on five sound rows by real audio measurement | `roblox-playtester-feel-f1.md` |
| 5 | Structural test | Dressing-room memory peak 160.29 MB against a 150 MB cap | `roblox-playtester-s10-e1.md`; led to flat cards |
| 6 | Load test | Nine arenas starting together froze the server 935 ms | `r4-wave-a/`; led to the build budget |
| 7 | Three-lens review | A config row the code read did not exist | `r3w1-prep/review-correctness-r1.md` |
| 8 | Check suite | C170 first run: 4 of 8. After two fix rounds: 9 of 9 | `r3w1-fix4/` |
| 9 | Seeded check | A bot pressed on its bed read 3 studs a second while standing still, so the stuck rule never fired | `project-records/decisions.md` 2026-11-10 |
| 10 | Orchestrator re-check | The player agent reported "E at a statue sends no queue request". Reproducing it with a server listener showed the joins worked. A false alarm, caught by not trusting the tester either | `game-master-q1-statues.md` |

## 11. Where testing failed

- **Tests that could not fail.** A vacuous pass on C23; a control that could not fail; a parity
  check that may have compared nothing with nothing; checks that failed falsely at 15 frames a
  second. Found by re-reading, fixed or logged. This is why "control first" became a rule.
- **A false line in the bug list.** The orchestrator recorded that a statue match "started with
  bots". Its own scoreboard showed one player. Aiden found it by playing (P071).
- **The phone.** Every agent test passed and the phone UI was unusable, twice. Layout had only
  ever been measured on the PC.
- **Feel and sound.** The bow passed its checks and was wrong. Sounds were picked by a level meter
  and one sounded "like helicopters".
- **Not run.** Two real players; a real pass purchase on live; a live 60-player server. These
  were still not run when the game went public on 6 December 2026.

The lesson drawn in the README: AI testing was strong on anything that could be stated as an
assertion and weak on anything a person has to feel.
