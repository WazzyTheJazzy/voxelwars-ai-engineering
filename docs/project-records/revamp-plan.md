# Revamp plan: T-Interactive on the ClaudeBlox structure

Decided 2026-09-21 by Aiden: Gauntlet is cancelled, the old games are archived and
ignored, and the whole development system is rebuilt to follow ClaudeBlox
(github.com/Claudeblox/claudeblox, MIT, last upstream commit 2026-02-25). Upstream was
cloned into Claude's sandbox for study and reviewed: no exfiltration or hidden network
calls; its publisher calls only `apis.roblox.com` with an Open Cloud key; its Python
scripts drive the real keyboard with pyautogui and auto-install packages. Nothing from
upstream has been downloaded to this PC; agents are rewritten here.

## Target structure (repo root = `LifeIsRoblox/`, same shape as upstream)

```
CLAUDE.md                 Game Master: the orchestrator (replaces today's studio rules)
.claude/agents/*.md       the specialist team, one file per agent (frontmatter: name,
                          description, model, optional tools)
gamemaster/state.json     memory between cycles (upstream format + game identity + gates)
gamemaster/architecture.md  the blueprint every agent executes
gamemaster/buglist.md     HIGH / MEDIUM / LOW / FIXED
gamemaster/reports/       per-cycle agent reports; analytics summary
scripts/                  Lua helpers dropped into the game (state bridge, agent control)
T-Interactive/            studio support: kits/, docs/, pipeline/ (Foreman gates),
                          tools/, games/_archive/ (all previous games)
```

One active game at a time, as upstream. When a game is killed or finished, its
`gamemaster/` folder and a script mirror move to `T-Interactive/games/_archive/<slug>/`.

## What changes from upstream, and why

| Upstream | Ours | Why |
|---|---|---|
| Standalone MCP server, `run_code` only | Built-in Studio MCP: `execute_luau` (+`studio_id`, `datamodel_type`), `multi_edit`, `script_read/grep`, `search_game_tree`, `inspect_instance`, `start_stop_play`, `get_console_output`, `screen_capture`, input simulation, mesh/material generation, asset search/insert | Roblox stopped investing in the standalone server; the built-in one is on this PC and can play and see the game |
| computer-player drives the real keyboard (pyautogui, localhost:8585 bridge) | Same agent, transport = MCP `character_navigation`, `user_keyboard_input`, `user_mouse_input`; state read through `execute_luau` | No desktop takeover, no Riot Vanguard conflict, no package auto-installs |
| "DON'T STOP — EVER", never ask, never conclude | One full cycle per run, then report. Never ask *what to build*; always stop at Aiden's gates | Routines cost money per run, and live publishing, the questionnaire, pricing and spending are Aiden's calls |
| Publisher uploads to the live game | Publisher stages only, to the test experience (94771938 / 210134422) with the scoped key (*Superseded 2026-09-25 by decision B (docs/decisions.md): stage target per game.*); live publish only after Aiden approves; a new game's universe is created once in Studio. **Phase 1 finding:** the MCP cannot save or publish a place and Open Cloud cannot download one, so a Studio-first place reaches Open Cloud either through a Rojo rebuild (mirror + a world export, Phase 2) or a human pressing Publish in Studio (gate `studio_ui`) | The CI key must never touch a live game; Open Cloud cannot create universes |
| Quality gate = reviewer + playtester opinions | Add hard gates: each cycle mirrors every Studio script to `gamemaster/src-mirror/`, commits it, and runs Foreman's static gates (exploit, remote, content, Selene/StyLua); luau-lsp strict later | Git history of code, and checks that catch what LLM review misses |
| Genre-agnostic but tuned for horror; primitives only | Add genre-fit agents and 3D assets (below); architect must propose a distinct hook and pass an originality check | Roblox now ranks on 28-day retention and demotes near-duplicate games; pet and sim games need real models |
| No economy or live ops | Add economy-designer, liveops-designer, monetization-reviewer | Retention and revenue are the ranking signals now |

Kid-safety rules baked into every agent: Minimal content target, no free-form text or
drawing between players, no media feeds with viewing rewards, paid grants only in
`ProcessReceipt`, PolicyService for paid random items and trading.

## Agent roster

Kept from upstream (rewritten for the built-in MCP and our rules): roblox-architect,
luau-scripter, luau-reviewer, world-builder, interior-designer, detail-architect,
set-dresser, lighting-director, art-director, ui-designer, vfx-designer, sound-designer,
enemy-designer, story-teller, roblox-playtester, computer-player, showcase-photographer,
analytics, roblox-publisher, ai-developer, plus the shared `luau-notes` reference.

Added: economy-designer, liveops-designer, monetization-reviewer, asset-artist (Blender
MCP or Studio `generate_mesh`), zone-designer (sim and tycoon layouts; interior-designer
stays for horror and indoor games).

## Work cycle (upstream steps, our gates)

1. Load state (`state.json`, `buglist.md`, last reports, `list_roblox_studios`).
2. Architecture: new game or next feature (architect; economy and liveops for new games).
3. Creation: scripts, world, dressing, audio, VFX, lighting, art review, enemies, story,
   assets; parallel per room or zone.
4. Code review, then UI polish.
5. Structural test (playtester) plus **script mirror + Foreman gates**.
6. Play-test (computer-player through MCP input).
7. Record progress (state, bugs, reports), commit and push; analytics pass.
8. Stage to the test experience. Stop and report. Live publish, questionnaire, pricing
   and any spending wait in `state.json` under `waiting_on_aiden`.
   *Superseded 2026-09-25 by decision B (docs/decisions.md): stage target per game.*

## Routines

| Routine | Where | When | Status |
|---|---|---|---|
| Old Friday Gauntlet run | Cowork scheduled task | Fri 09:00 ET | **Pause it in Cowork.** Its prompt file now says "do nothing, report" as a backstop |
| Game Master cycle | This PC (needs Studio open with the game's place and "MCP server" on) | Proposed: nightly on weekdays | Switch on after Phase 3 |
| Scout: market brief | Cloud routine (studio repo only, no kits, no Studio) | Weekly | Phase 3 |
| Measure: player analytics | Cloud routine with a read-only analytics key | Daily once a game is live | Phase 4 |

## Phases

- **Phase 0 (done 2026-09-21):** old games archived, Friday prompt paused, root scaffold
  (`gamemaster/`, `.claude/agents/`, `scripts/`), this plan.
- **Phase 1 (built 2026-09-21, smoke cycle pending):** Game Master `CLAUDE.md`; core
  agents: roblox-architect, luau-scripter, world-builder, luau-reviewer, roblox-playtester,
  computer-player, ui-designer, roblox-publisher, plus the shared `luau-notes`; script-mirror
  step (`T-Interactive/tools/mirror/`, `foreman mirror-gate`); Lua bridge helpers in
  `scripts/`; `.mcp.json`; `tools/check-agents.mjs`. Status below.
- **Phase 2:** the rest of the upstream roster.
- **Phase 3:** our added agents; Game Master and scout routines switched on.
- **Phase 4:** first genre, cycle 1 on a fresh Studio place (universe created once in
  Studio), then routine-driven cycles.

## Aiden's gates (unchanged)

Genre choice; live publish; maturity questionnaire; pricing and monetization; any
spending (ads, expedite, kits); creating each game's universe in Studio (or letting Claude
drive Studio while he is at the PC).

## Phase 1 status (2026-09-21)

Built and committed: the Game Master, nine agent files (checked by
`node T-Interactive/tools/check-agents.mjs`), the script mirror and `mirror-gate`
(`node T-Interactive/pipeline/tests/mirror.test.mjs` 24/24, gate self-tests 10/10), the
play-test helpers in `scripts/`, `.mcp.json`, `THIRD_PARTY_NOTICES.md`.

What the plan got wrong or left open, fixed here:

- **The MCP was not attached to the Phase 1 session.** Claude Code loads MCP servers and
  agent files at session start; `.mcp.json` now registers Studio's built-in server
  (`Roblox_Studio`), and the next session must approve it once. Studio was also closed. So
  the smoke cycle did not run and the cycle cost is **not measured**; `state.json`
  carries the ask under `waiting_on_aiden` (`studio_ui`).
- **Mirror + gates run twice per cycle**, not once: before code review (so the reviewer
  judges every Foreman finding) and again in step 5 (the tree that gets committed).
- **Publishing a Studio-first place is not automatable yet** (table above). Phase 2 adds
  a world exporter (Workspace → `.rbxmx`) so the Rojo path covers geometry as well as
  scripts; until then the publisher ends at `STAGE BLOCKED` with the exact Studio steps.
- **`luau-notes` is a real agent** (haiku, callable to answer a convention question), not
  a loose file, so Claude Code loads nine files cleanly.
- **Helpers are `.luau`**: the vendored Selene parses `.lua` as plain Lua 5.1 and rejects
  type annotations. Selene also reads `selene.toml` from the working directory, which is
  why `mirror-gate` runs with `gamemaster/` as cwd.
- **Report severities are CRITICAL / HIGH / MEDIUM / LOW** everywhere (upstream mixed
  SERIOUS/MODERATE); the buglist and `pending_fixes` use the same words.

Left for Phase 2: the smoke cycle and its measurement (first thing, once Studio and the
MCP are reachable); the remaining upstream roster; the world exporter and a Rojo project
under `gamemaster/`; luau-lsp strict as a gate; `foreman.json.dataSchemaFile` once the
active game has a data module.

