# Kickoff prompt for Claude Code

Paste the block below into Claude Code, launched from
`C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox`
(so it picks up `CLAUDE.md` automatically).

---

Read `CLAUDE.md`, then `T-Interactive/STUDIO.md` and
`T-Interactive/games/gauntlet/design/` (gdd, architecture, roadmap). That is the
whole context — the pipeline is built and proven, the game is a skeleton.

**Your job this session: make Gauntlet actually playable.** Right now it is a
tower with a goal and no way to reach it and no way to build. The three "Now"
items on the roadmap are what stand between the skeleton and a real loop:

1. **Spawn and base floor** — a race needs a start, not just a finish.
2. **Obstacle behaviours** — Spinner, Piston, Conveyor and Vanisher currently
   build as static parts carrying a `Behaviour` attribute. Drive all of them from
   ONE tagged server-side loop over a CollectionService tag. Never one script per
   part; that is the one place this design gets expensive.
3. **Build-phase UI** — the slot grid players click to place an obstacle. The
   server contract already exists and is already validated
   (`Placement_Request` → `PlacementService.request`), so this is client work:
   show the free slots for the current floor during the Build phase, show what
   the player can afford, send the index, show the rejection reason.

Work in that order — each one is testable before the next.

Rules that matter here:

- The client picks a slot **index**, never a position. Do not add a remote that
  accepts a CFrame.
- Every new tunable goes in `Balance.luau`, not inline.
- Add or extend an in-engine test in `games/gauntlet/tests/` for each piece —
  but remember these run in a session that loads the place without running its
  Scripts, so test module contracts (does `TowerService` tag what it builds? does
  the slot enumeration match `LANES_PER_FLOOR`?), not runtime behaviour.
- Run `node pipeline/foreman.mjs gate gauntlet` as you go, and
  `node pipeline/foreman.mjs ship gauntlet` when you are done. It will stop after
  `verify` because Gauntlet has no live experience yet — that is expected.

When finished: update `STUDIO.md` ("Now" and "Open risks"), append to
`docs/session-log.md`, commit, move what you shipped to the Shipped section
of `roadmap.md`, and tell me what is now playable, what you deliberately left
out, and whether anything needs a Studio playtest before it can be trusted.
