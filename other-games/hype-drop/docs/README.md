# HYPE DROP

A rhythm clicker: tap on the beat to hype your crowd until the beat DROPS, and every upgrade is stage gear
that joins the show. Aiden picked the idea, the title and the Afterglow look on 2026-10-21; the build started
2026-10-22 on the second machine, in parallel with Giant Pumpkin. The idea is `concept.md`; the blueprint is
`architecture.md` (revision 2, filed verbatim from `reports/03-roblox-architect-rev2.md`); the look is
`experience-spec.md` and the board in `art/board/`; progress and Aiden's gates are `state.json`.

## Isolation (hard rules)

- Everything for HYPE DROP lives in `T-Interactive/games/drop/`. Never read, write or grep `gamemaster/`
  (Hold Fast). Never write `T-Interactive/games/giant-pumpkin/`; its `src-mirror/` is read-only reuse source
  for the ports the blueprint names (Kit Composition: RateLimiter, DayMath, PlayerData, MonetizationService,
  Analytics, ButtonFeel, Sfx).
- Two machines: this machine builds HYPE DROP only; the other machine owns Giant Pumpkin. Never open or edit
  the Giant Pumpkin or HOLD FAST Studio places from here.
- Every agent prompt opens with: "Every `gamemaster/` path in your agent file means
  `T-Interactive/games/drop/` for this run. Never read, write or grep `gamemaster/`."
- Every write chunk in Studio starts with `assert(game.GameId == <U> and game.PlaceId == <P>)` with
  `U = 10772403712`, `P = 106505494394351` (universe created 2026-10-22, `state.json` gate #3 and `place`). The
  Studio window title is "music game" (the place name), not HYPE DROP.
- Before every commit, `git status --porcelain -- gamemaster/ T-Interactive/games/giant-pumpkin/` must print
  nothing.
- Branch `hype-drop/build`. Commit messages start with `hype drop:`.
- The data store is `HypeDropPlayer_v1` (`Balance.Data.StoreName`). It never changes after launch.

## HQ (Aiden's page for every project)

Every session on this game follows `T-Interactive/docs/hq.md` with slug `drop`: at the start, apply Aiden's
answers to `state.json` `waiting_on_aiden` and pick up his requests; at the end, update the HYPE DROP card and
its asks. Never touch another project's card or asks from here.

## Commands (the tool defaults point at Hold Fast; always pass these arguments, from the repo root)

```
node T-Interactive/tools/mirror/write-mirror.mjs <manifest.json> <page-*.json> --out T-Interactive/games/drop/src-mirror --prune
node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/drop
node T-Interactive/pipeline/foreman.mjs schema-snapshot T-Interactive/games/drop --stage-version <n> --staged-commit <sha>
powershell -File T-Interactive/games/drop/tools/front.ps1 [-Title "<window title>"]
powershell -File T-Interactive/games/drop/tools/capture.ps1 -OutPath <file.png> [-Title "<window title>"]
```

`mirror-gate` reads `foreman.json`, `selene.toml` and `stylua.toml` in this folder and writes
`reports/last-gate.json`. It refuses until `write-mirror.mjs` has written the first mirror. Content-lint C3
checks every `rbxassetid` against `content/assets.json` `verified`; C1 flags the zero product ids in
`Products` (HIGH) until Aiden sends the real ones (`state.json` gate #5). `schema-snapshot` runs only after
the first STAGED. The two `.ps1` tools default `-Title` to `music game` (the Studio window title starts with
the place name); pass `-Title` if the place gets another name.

## Layout

| Path | What |
|---|---|
| `concept.md`, `experience-spec.md`, `art/board/` | the idea; the Afterglow look and the direction board |
| `architecture.md` | roblox-architect's blueprint, verbatim (revision 2) |
| `reports/06-roblox-architect-rev3-production-plan.md` | the current art and animation plan (Smooth Meshy, 2026-10-22): architecture.md rev 2 + reports/06 rev 3 delta |
| `state.json`, `buglist.md` | progress, Aiden's gates; bugs |
| `foreman.json`, `selene.toml`, `stylua.toml` | mirror-gate config |
| `content/assets.json` | asset ids proven usable in this game's place (C3), and the slots still waiting for one |
| `src-mirror/` | every Studio script, written by `write-mirror.mjs` only |
| `reports/` | one report per agent call, gate JSON |
| `releases/` | release checklist, description, questionnaire sheet, icon, thumbnails; Foreman's `.schema-snapshot.json` |
| `world/` | every world-builder chunk, so the world can be rebuilt |
| `ui/` | every UI build chunk |
| `tools/` | `front.ps1`, `capture.ps1` (UTF-8 with BOM) |
