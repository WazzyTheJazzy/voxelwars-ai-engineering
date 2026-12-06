# T-Interactive: Studio Baseline

Baseline set 2026-09-21. Read this first in every session; it is the hot cache and
points to everything else. After meaningful work, update **Now** and append one entry
to `docs/session-log.md`. The Game Master (orchestrator, work cycle, code conventions,
MCP reference) is `../CLAUDE.md`; the team is `../.claude/agents/`.
The previous long-form version of this file is `docs/history/STUDIO-2026-09-11.md`.

## Operating mode

- Claude leads end to end: plan, build, test, stage. Aiden's gate: he reviews finished
  work for launch eligibility. Every change says what changed, why, how to roll back.
- **Stop for Aiden:** maturity questionnaire answers, live monetization or player data
  on a live game, spending Robux or money, irreversible actions that are unclear.
- **Never:** print or commit secrets, point the CI key at a live game, delete files
  (move to `_archive/<date>/` with a manifest), `--force` past a gate, or publish live
  without a fresh runtime playtest record.

## Games

**Active game: Hold Fast** (naval, ship as your base; run by the Game Master in
../gamemaster/). It stages to its own private place (universe 10767863521 / place
111785691949117): cycle 7 is STAGED as v55 (fingerprint-verified, 2026-09-26). That place is
also the Team Create place the team builds in. Aiden cancelled Gauntlet and set every earlier game aside on 2026-09-21, when
the studio was rebuilt on the ClaudeBlox structure (docs/revamp-plan.md).

**Live one-shot: Giant Pumpkin Weigh-Off** (games/giant-pumpkin/, universe 10770294697 / place 94361761899405),
Public since 2026-10-11 (v39, label Minimal); v2 Drop 3 "Room to breathe" live as v258 since 2026-10-14. It runs from its own folder with its own state, mirror and
foreman.json, never through ../gamemaster/; it publishes by Aiden's Alt+P from its Studio session.

Archived in games/_archive/ (ignore unless Aiden reopens one): gauntlet (v0.3.0,
never live), beastlands (still public on Roblox: universe 10339875630), brush-your-pet
(universe 10322757599), scrap-magnate (universe 10308841759), _audit-petsim (kit audit
target). Staging: a game's own Private place when Aiden names one (`gamemaster/state.json`
`game.stage`; Hold Fast: universe 10767863521 / place 111785691949117, 2026-09-25), else the
test experience, universe 94771938 / place 210134422. Going public is Aiden's `live_publish`.

## Where things live

Project (git root `LifeIsRoblox/`, backed up to the private GitHub repo
`WazzyTheJazzy/t-interactive`; keep it private, it contains purchased kit source):

```
T-Interactive/
  STUDIO.md                 this file
  games/_archive/           read-only: gauntlet/ (Rojo tree, tests, playtest suite),
                            beastlands/ (notes, v52 release, 6/16 place snapshot),
                            brush-your-pet/, _audit-petsim/, scrap-magnate/ (own git)
  kits/petsim/              pristine/, working/, security-hardened/, patches/, archives/
  pipeline/                 Foreman (node foreman.mjs <cmd> <game>)
  tools/                    check-agents.mjs (gate on ../.claude/agents), mirror/ (script mirror:
                            dump-scripts.luau + write-mirror.mjs), inventory.ps1, reorg-2026-09-21.ps1,
                            hq/ (source of Aiden's HQ page)
  docs/hq.md                HQ, Aiden's one page for every project: https://claude.ai/artifact/J64JWkM6Pb5Bcom3yYVQCJ
  docs/research/            dated market and platform snapshots
  docs/policies/            kit-hazards.md, audience-gate.md
  docs/reference/           June research: brainrot GDDs, template teardown, asset sourcing
  docs/decisions.md         append-only decision log
  docs/session-log.md       session history
  shared-assets/            brand/ (logos), modules/engine-upgrades/ (trade, rebirth, codes)
  .secrets/openapi-key      the only copy of the CI key (git-ignored)
  inventory/, _archive/     git-ignored: scan output; superseded material + move manifest
```

Kit vault (heavy binaries, kept outside the project so Cowork and the weekly VM stay
light): `C:\Users\aiden\roblox-games\`, its own private repo
`WazzyTheJazzy/t-interactive-kits` (Git LFS, ~1.2 GB of a 10 GiB free quota; never make it
public; clone only where a kit is needed). Add kits per its README.

```
vendor/Roblox Templates.zip        560 MB original purchase
vendor/kit-archives/               the 14 kit archives (.rar/.zip)
vendor/MeshyRobloxBridge-v0.1.0.zip, vendor/assets/robloxCoin-Gem.zip
extracted/<Kit>/                   all 14 kits unpacked, plus MeshyRobloxBridge, TacoSimulator
tools/rbxl-audit.py                binary .rbxl string/chunk auditor
_archive/2026-09-21/               duplicates found during cleanup
```

## Kits

- Kits are binary `.rbxl` only (no Rojo, no git). Code search: Studio `script_grep` or
  an `rbxm-parser` extract.
- PetSim v1.3 lineage (verified 2026-09-21): `pristine` = `petsim-src.tar.gz`;
  `working` = pristine + `kit-payment-hardening.patch` (receipt-driven grants);
  `security-hardened` = pristine + `petsim-security.patch` + new `PolicyGate.module.lua`.
  The two patches conflict in `Eggs.module.lua` and `SpinsManager.module.lua`; a merged
  `hardened` tree is the next kit task. **Harden every reskin before anything else.**
- Hazards and unfixed kit exploits: `docs/policies/kit-hazards.md`.

## Pipeline and tooling

- Foreman: `gate`, `build`, `stage`, `verify`, `ship`, `playtest-record`, `fmt`, plus
  `mirror-gate [dir]` (static gates on `../gamemaster/src-mirror`) and
  `probe --universe U --place P [--fingerprint F --version N]` and `stage-diff` (the stage proof). Gates:
  remote-audit, exploit-lint, content-lint, schema-guard, Selene, StyLua. Self-tests:
  `node pipeline/tests/gates.test.mjs`, `node pipeline/tests/mirror.test.mjs`,
  `node pipeline/tests/stage-guard.test.mjs` and `node pipeline/tests/stage-diff.test.mjs`.
- Studio MCP for Claude Code: `../.mcp.json` (server `Roblox_Studio`, Roblox's own
  `%LOCALAPPDATA%\Roblox\mcp.bat`). Loaded at session start; approve it once. Studio must
  have "Enable Studio as MCP server" on. Agent files are also loaded at session start.
- Selene reads `selene.toml` from the working directory and parses `.lua` as plain Lua:
  write `.luau`, and run it from the folder that holds the config.
- `ship` needs a runtime playtest record matching the build sha256, under 90 minutes
  old. Open staging with `pipeline/open-staging.ps1` (by path). Studio's MCP attaches
  only when "MCP server" is on in Assistant settings.
- Weekly task fires Fridays 09:00 ET (prompt `pipeline/WEEKLY-RUN.md`). Its folder mount
  has never been approved, so runs fall back to Desktop Commander.
- Open Cloud limits: Luau sessions load but do not run Scripts; 2 concurrent executions
  per universe; no universe creation; no place download; no icons, thumbnails, names.
- Every `.ps1` must be UTF-8 **with BOM** (PowerShell 5.1 misreads em-dashes otherwise).
- Toolchain on this PC: git, node 22, vendored rojo/selene/stylua, tar. Missing:
  `luau-compile`, luau-lsp.
- CI key `t-interactive-ci`: stage targets only (test experience; Hold Fast's 10767863521
  while Private), never a public experience. Aiden extended it to 10767863521 on 2026-09-26 (v38 and
  v43 probes succeeded). Expiry unverified (notes say both "none" and 2026-11-26).
- Lesson rule: when a release teaches something, land an assert, not just a note.

## Platform rules that shape decisions (Sept 2026)

- Recommended For You ranks on per-user signals from organic Home traffic: play-through,
  first-play bounce (<60s, 61-180s), play days and playtime across D1, D2-7, D8-28.
  Near-duplicate metadata or place files are deprioritized.
- New games start 16+. All ages needs ID verification, 2FA, Plus or a 1,000 R$ fee,
  the questionnaire, and 250 highly engaged players in 60 days (maintain 25).
  Minimal/Mild reach Kids and Select; Moderate reaches Select and 16+.
  Free-Form User Creation forces 16+.
- U.S. 18+ DevEx rate $0.0054/R$ on qualifying spend in R15-only games.
- Benchmarks for proven games: D1 10.3%, D7 1.6%, D30 0.5%, 9.8 min sessions.
- Full snapshot: `docs/research/market-2026-09.md`.

## Open risks (ranked)

0. RESOLVED 2026-09-22 — the smoke cycle ran end to end (69 min, ~1.53M tokens, ~280 MCP
   calls; see gamemaster/state.json.last_cycle). Residual: the mirror step moves every script
   source through the Game Master's context twice per round, which was the single largest cost
   of the cycle. Fetching only changed scripts and patching the page works (hash-checked) and
   should become the default; a Phase 2 improvement would let write-mirror take an incremental
   page without marking the mirror incomplete.
1. The old Friday scheduled task still exists in Cowork. Its prompt file is now a
   do-nothing backstop, but the task itself should be paused or replaced (Aiden).
2. Beastlands is archived but still public on Roblox, with known kit exploits and a
   questionnaire that omits paid random items and trading. Ignored by Aiden's decision;
   setting it private in Creator Hub is his call.
3. CI key expiry unverified (notes say both "none" and 2026-11-26).
4. Scheduled-task folder consent was never approved on the PC, so local routines fall
   back to Desktop Commander.
5. RESOLVED 2026-09-25 (cycle 5): the white `screen_capture` and a frozen play client (RenderStepped 0)
   came from Studio sitting behind other windows on the unattended PC; bringing it to the front fixed
   both. Play-tests now check RenderStepped > 0 first (luau-notes).
6. Rendering depends on one computer-use click on Studio's window, and a Studio auto-update voids the
   grant for it (cycle 9: Studio moved to version-6b0e880..., the re-request was declined, and the play
   step stopped). Until Aiden re-approves it or clicks the window himself, unattended play-tests cannot run.
   The display also turns off after 15 min idle (AC plan), which stops rendering mid-run. A per-process display
   hold (SetThreadExecutionState) keeps it on, but it cannot revive a renderer that has already slept.
   A monitor switched off stops rendering too; switching it back on revives it with no restart (cycle 12, #28).
   A display that slept on its idle timeout wakes on a computer-use mouse move over Studio (cycle 13); start the hold
   before 15 min of idle, and read RenderStepped > 0 before any prompt-driven step (no frames, no prompts).
7. Team Test on HOLD FAST is a live server (IsStudio is false on its server) and writes the launch store
   HoldFastPlayer_v1. M3 tests use local Play only, and execute_luau makes no DataStore call except the
   read-only probe on HoldFastPlayer_v1_Studio_probe (cycle 10).
8. HOLD FAST's Team Create session can drop mid-cycle (cycle 11, RCC-288 "Unable to Connect to Server"; the MCP then
   reports "Place is not open"). The Game Master presses the dialog's Reconnect and proves every script hash against
   the last mirror before any agent writes again; the reconnect can rename the session DataModel ("Place3"), which the
   Game Master sets back. If the dialog does not reconnect, it is Aiden's studio_ui step. Roblox maintenance can
   also shut the Team Create server (cycle 18, 275 then 279). Team Create autosaves about every 4 min, so probe the
   newest saved version (`foreman.mjs probe --version <n>`) to prove the work survived before anyone reopens.
9. Glyphs: Emoji 13.0 and later render as an empty box in the Roblox font (cycle 11: the coin, the ladder, and U+2715
   in GothamBold). The UI Brief's glyph rule and the playtester's Test 5 scan guard it; a new glyph is captured first.
10. Giant Pumpkin is live with real purchases and the live store GiantPumpkinPlayer_v1. Changes go through its
   folder's gates (review, mirror-gate, drills on a `_Studio_<tag>` store, play-test) before an Alt+P; the CI key
   must never be scoped to 10770294697. Rollback is the Audience switch to Private.
11. Giant Pumpkin has had no outside players since it went Public (2026-10-11): 0 visits and 0 daily active users on
   2026-10-14. Creator Hub's Manage audience keeps it to ages 16+ until it reaches 250 highly engaged players, and
   a refundable fee can speed up the review (Aiden's spending call). The game's natural audience is mostly under 16,
   so every drop's value depends on getting through that gate.

## Now

- **Giant Pumpkin Weigh-Off v2 Drop 3 "Room to breathe" is live** (v258, 2026-10-14 16:06 ET; mirror bd7514e; schema v2
  unchanged). Next: Drop 4, the Harvest Season, with a costed ad plan and the under-16 audience gate first (`games/giant-pumpkin/state.json`).
- **Hold Fast** is paused: cycle 19 passed its gate; staging waits on Aiden's Alt+P (#42). Next there: M5d2.
- Studio renders only after a real click, and stops when the display sleeps (15 min, AC) or the monitor is off. The GM holds the display on during play-tests. Aiden: pause the Friday task.
