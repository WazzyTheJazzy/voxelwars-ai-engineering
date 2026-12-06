# Hooked After Dark

"+1 CAST POWER: Hooked After Dark" v5.3, an already-built Roblox game imported into the studio on 2026-11-02.
Cast Power rises by 1 every second; longer casts reach farther zones of the lake and rarer fish. `README.md` is
the game's own document and came with the import, so this file carries the studio's rules for it. Progress and
Aiden's gates are `state.json`; bugs are `buglist.md`.

Slug `hooked-after-dark`. Never published: no Roblox universe or place yet, so no ids exist. Rojo-first: the
place holds only scripts (`default.project.json` maps `src/`) and builds its whole world at runtime through
`WorldBuilder`.

## Isolation (hard rules)

- Everything for this game lives in `T-Interactive/games/hooked-after-dark/`. Never read, write or grep
  `gamemaster/` (Hold Fast). Never write `T-Interactive/games/giant-pumpkin/` or `T-Interactive/games/drop/`.
- Every agent prompt opens with: "Every `gamemaster/` path in your agent file means
  `T-Interactive/games/hooked-after-dark/` for this run. Never read, write or grep `gamemaster/`."
- Once a universe and place exist, every write chunk in Studio starts with
  `assert(game.GameId == <U> and game.PlaceId == <P>)`, with the ids from `state.json` `place`.
- Before every commit, this must print nothing:
  `git status --porcelain -- gamemaster/ T-Interactive/games/giant-pumpkin/ T-Interactive/games/drop/`
- Branch `hooked-after-dark/build`. Commit messages start with `hooked after dark:`.
- The data store is `HAD_PlayerData_v4` (`Config.DATASTORE_NAME` in `src/shared/Config.luau`). It never changes
  after launch.

## HQ (Aiden's page for every project)

Every session on this game follows `T-Interactive/docs/hq.md` with slug `hooked-after-dark`: at the start, apply
Aiden's answers to `state.json` `waiting_on_aiden` and pick up his requests; at the end, update this game's card
and its asks (ids `had-<id>`). Never touch another project's card or asks from here.

## Commands (the tool defaults point at Hold Fast; always pass these arguments, from the repo root)

```
node T-Interactive/tools/mirror/write-mirror.mjs <manifest.json> <page-*.json> --out T-Interactive/games/hooked-after-dark/src-mirror --prune
node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/hooked-after-dark
LUAU=<path to luau> T-Interactive/games/hooked-after-dark/test/run.sh [name-filter]
```

`mirror-gate` reads `foreman.json`, `selene.toml` and `stylua.toml` in this folder and writes
`reports/last-gate.json`. It refuses until `write-mirror.mjs` has written the first mirror, which needs the
scripts in an open Studio place; `src/` alone does not satisfy it. `dataSchemaFile` assumes the Rojo mapping
above. `DataService` has no `SCHEMA_VERSION`, so schema-guard's S1 (high, blocking) is expected on the first run.

`test/run.sh` needs `python3` and the `luau` CLI. It is a headless mock of the engine, not Studio.

## Layout

| Path | What |
|---|---|
| `README.md`, `design/` | the game's own document and asset specs, as imported |
| `architecture.md` | roblox-architect's content plan, verbatim (same text as `reports/content-plan.md`) |
| `docs/test-plan.md` | the test plan, layers 0-5 |
| `default.project.json`, `src/` | the Rojo project and every script |
| `HookedAfterDark.rbxlx` | the imported place file; ignored by the repo's `*.rbxlx` rule, so on disk only and not in git |
| `test/` | the headless test rig and its zip-time report |
| `art/`, `assets/` | store art and renders; asset packs and pipeline scripts |
| `state.json`, `buglist.md` | progress, Aiden's gates; bugs |
| `foreman.json`, `selene.toml`, `stylua.toml` | mirror-gate config |
| `reports/` | baselines, then one report per agent call and gate JSON |
| `src-mirror/` | does not exist yet; written by `write-mirror.mjs` only |
