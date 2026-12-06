# Giant Pumpkin (one-shot game)

The studio's first one-shot game: designed, built, reviewed, tested and made Public in one session
(started 2026-10-10). The plan is `C:/Users/aiden/.claude/plans/let-s-try-something-new-replicated-stroustrup.md`;
the fixed design is `design-brief.md`; the blueprint is `architecture.md`; progress is `state.json`.

## Isolation from Hold Fast (hard rules)

- Hold Fast lives in `gamemaster/` and in the HOLD FAST Studio place (universe 10767863521, place
  111785691949117). This game never reads, writes or greps `gamemaster/` except the read-only reuse
  sources named in `design-brief.md`. It never opens or edits the HOLD FAST place.
- Every agent prompt opens with: "Every `gamemaster/` path in your agent file means
  `T-Interactive/games/giant-pumpkin/` for this run. Never read, write or grep `gamemaster/`."
- Every write chunk in Studio starts with `assert(game.GameId == <U> and game.PlaceId == <P>)`.
- Before every commit, `git status --porcelain -- gamemaster/` must print nothing.

## Commands (the tool defaults point at Hold Fast; always pass these arguments)

```
node T-Interactive/tools/mirror/write-mirror.mjs <manifest.json> <page-*.json> --out T-Interactive/games/giant-pumpkin/src-mirror --prune
node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/giant-pumpkin
powershell -File T-Interactive/games/giant-pumpkin/tools/front.ps1 -Title "<window title>"
powershell -File T-Interactive/games/giant-pumpkin/tools/capture.ps1 -Title "<window title>" -OutPath <file.png>
```

`mirror-gate` reads `foreman.json`, `selene.toml` and `stylua.toml` in this folder and writes
`reports/last-gate.json`.

## Layout

| Path | What |
|---|---|
| `design-brief.md` | fixed design decisions (Aiden, 2026-10-10) |
| `architecture.md` | roblox-architect's blueprint, verbatim |
| `state.json`, `buglist.md` | progress, verdicts, Aiden's gates; bugs |
| `src-mirror/` | every Studio script, written by `write-mirror.mjs` only |
| `reports/` | one report per agent call, gate JSON, `drills.md` |
| `releases/` | release checklist, description, questionnaire sheet, icon, thumbnails; Foreman's `.schema-snapshot.json` |
| `world/` | every world-builder chunk, so the world can be rebuilt |
| `drills/` | Studio drill chunks D1-D6 |
| `tools/` | `front.ps1`, `capture.ps1` (UTF-8 with BOM) |
