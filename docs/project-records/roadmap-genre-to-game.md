# Roadmap: genre-to-game build system

**Goal (Aiden, 2026-09-21):** name a base genre, and Claude builds the whole game.
Model: ClaudeBlox's multi-agent structure, rebuilt on Foreman's gates and our kits.

**Design rule:** Roblox now ranks on 28-day retention and deprioritizes near-duplicate
games, so the system automates *quality*, not volume. The architect must propose a
distinct hook for every game, and every fix lands in a kit so all later games inherit it.

## Pipeline

| # | Stage | Runs where | Gate |
|---|---|---|---|
| 1 | Scout: charts, breakouts, our analytics, ranked brief | Cloud routine, daily | none |
| 2 | Spec: loop, hook, originality check, Minimal plan, monetization ladder, kill thresholds | Local | Aiden picks |
| 3 | Build: kit-first composition, milestone by milestone | Local, Studio MCP | automatic |
| 4 | Verify: Foreman gates, in-engine tests, runtime playtest, first-60s probe | Local | automatic |
| 5 | Ship to 16+ via Open Cloud | Local | Aiden reviews, answers questionnaire |
| 6 | Measure: PTR, bounce, D1, session, HEP progress, for 14 days | Cloud routine | Aiden: kill/iterate/scale |
| 7 | Live ops: weekly drop on a branch, same verify gate | Local, weekly | Aiden approves publish |

## Agent roster (draft, pet-sim first)

- **Planning:** game-architect (blueprint + hook + originality check against the top
  similar games), economy-designer (currency curves, gamepass ladder), liveops-designer
  (weekly calendar, admin events).
- **Build:** luau-scripter (composes from `kits/` before writing new code),
  zone-builder (progression layout), asset-artist (Blender MCP or Studio mesh
  generation; pets need real models), ui-designer.
- **Read-only review:** luau-reviewer (Foreman gate findings, exploits, receipts),
  monetization-reviewer (kid safety, PolicyService, receipt idempotency), art-director
  (screenshots vs palette; asserts lighting numerically).
- **Test:** playtester (runtime gate, time-to-first-reward under 60s).
- **Ops:** analyst (player analytics digest), pipeline-doctor (reads agent reports,
  diagnoses prompt vs context vs architecture, proposes prompt changes as PRs).
- **Publisher:** stages only. Live publish stays Aiden's gate.

## Build order

1. Baseline and cleanup. **Done 2026-09-21** (see `docs/session-log.md`).
2. `kits/petsim/hardened` = pristine + security + payment hardening. Both patches apply
   cleanly to pristine alone but conflict with each other in `Eggs.module.lua` and
   `SpinsManager.module.lua`; merge by hand, then compile-check (install `luau-compile`
   or luau-lsp first; neither is on this machine yet).
3. `kits/liveops` extracted from Gauntlet's data-module shape: ordered `Rotation`,
   `forX(n)`/`current(t)`, guard rails in `Balance`, headless determinism tests, kill
   switch with a default row, server applies and mirrors to attributes.
4. Add luau-lsp strict as a Foreman gate.
5. Architect + scripter + reviewer loop on one small game; then zone-builder and
   asset-artist.
6. Scout and measure routines; analytics MCP with a read-only key.

## Known automation boundaries

- Open Cloud cannot create a universe, download a place, or set icons, thumbnails,
  names, or descriptions.
- Luau execution sessions do not run Scripts; runtime behavior needs a Studio playtest.
- Visual layout and "fun" still need human eyes; use reference images and Blender
  blockouts, never "place it nicely".
