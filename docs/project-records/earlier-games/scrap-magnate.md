# Scrap Magnate (archived)

Universe 10308841759, place 137245728811545. Published 2026-06-13, 2 visits. Aiden calls
it "a failed but valuable lesson" and wants it left alone.

- `repo/` is its own git repo (Rojo). **39 uncommitted files** (Contracts, Events,
  Haulers, Wrecks, Leaderboard, Analytics, Collection UI) were built after the last
  commit on 2026-06-11. Left uncommitted on purpose; review before any change. The studio
  repo ignores this folder.
- `docs/`: economy xlsx, launch campaign plan, MVP backlog, strategy, week-1 zip.
- `marketing/`: 512 icon and two 1920x1080 thumbnails.

Hazards before touching: `tools/gen_config.py` overwrites hand-written
`EconomyConfig` code if run as documented (generate to a temp file and diff instead), and
receipt idempotency can double-grant past 100 lifetime purchases. Details in
`repo/CLAUDE.md`.

Moved here from `C:\Users\aiden\Roblox-Game-files` on 2026-09-21 (manifest in
`T-Interactive/_archive/2026-09-21/`).
