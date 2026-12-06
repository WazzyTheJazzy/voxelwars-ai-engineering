=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), fix round 2, Movement owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), read only. I made no Studio call this round.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\fix-movement-r2.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall" (published-i-am-testing-rippling-moon.md), r3w1\contract.md (2.1 and 2.11 as amended at 14:59), and review-correctness-r1.md #1 and #2
Mode: B targeted fixes
Task: Fix review issue 2 [MEDIUM]: FallService's side floor rays can start inside a wall block, so a body falling against a wall reads grounded on about half its samples.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1.
- Written: only ROOT\new\ServerScriptService\Server\Services\FallService.luau and this report.
- Not touched: Studio, the repo, the mirror, Config.luau and contract.md.
- Lint copies and the geometry model are in scratchpad\mv-r2-lint, outside ROOT.

SCRIPTS CREATED:
- None this round. FallService is still the one new ModuleScript in my set; it was created in the build step.

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.FallService (ModuleScript, NEW file): 327 -> 332 lines, 11,652 -> 12,086 bytes, sha1 86ea4155b461 -> 98ea18bf415e. A side floor ray now runs only when a level ray from the middle reaches its start, so it never starts inside a wall. [surgical: 2 hunks, the reviewer's replacement text verbatim]
- ServerScriptService.Server.Main (Script): unchanged this round (263 lines, sha1 5f60d70bf729).
- StarterPlayer.StarterPlayerScripts.Controllers.Stance (ModuleScript): unchanged this round (646 lines, sha1 602535c85276).
- ServerScriptService.Server.Services.ArenaDecor: no file. C124 needs world data, not code (build-movement.md #1).

REMOTES:
- None. This fix touches no remote and no remote argument.

INTERFACE CONTRACT:
- N/A (mode B). No new cross-file name. The only Config row the fix reads is `Config.Gameplay.Fall.FootprintStuds`, which was already read in round 1. It now exists:
  - `ROOT\new\ReplicatedStorage\Shared\Config.luau:82` has `FootprintStuds: number,` in `export type FallRows`.
  - Line 756 has `FootprintStuds = 0.8, -- the side floor rays start this far out along X and Z (FallService)`.
  - The contract owner wrote both at 14:58 (review #1).

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes)

FIXES APPLIED:
- #2 [MEDIUM] ServerScriptService.Server.Services.FallService: two hunks, each the reviewer's replacement text unchanged.
  1. Header (lines 10-13, one line longer): the Floor entry now says a side point is used "only where a level ray from the middle reaches it, never inside a wall".
  2. floorUnder (lines 122-146):
     - Two comment lines say why: only the torso collides, so a wall can stand nearer the middle than FootprintStuds.
     - `centre = Vector3.new(position.X, feet + rows.RayUpStuds, position.Z)` is computed once.
     - For each FOOTPRINT offset, `side = offset * rows.FootprintStuds`. The downward ray from `centre + side` runs only when `offset == Vector3.zero or workspace:Raycast(centre, side, params) == nil`.
     - The highest hit is kept, as before.
     - The level ray uses the same RaycastParams: characters excluded, RespectCanCollide true.
  — VERIFIED:
  - Read-back:
    - `local origin =` and the line `+ offset * rows.FootprintStuds` are gone.
    - The new text is present: `local side = offset * rows.FootprintStuds` at line 136, `if offset == Vector3.zero or workspace:Raycast(centre, side, params) == nil then` at line 137, `workspace:Raycast(centre + side, down, params)` at line 138, and the header's "never inside a wall" at line 12.
    - sample() still calls `floorUnder(position, feet, rows, params)`, and its grounded test (`feet - floorY <= rows.GroundStuds`) is unchanged.
    - The file still ends `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / blank / `return FallService`.
  - The reviewer's evidence checks out in the mirror:
    - CharacterRig.newPart sets `CanCollide = false` on every part, and Build sets only `parts.Torso.CanCollide = true`. The Head takes `RIG.HeadCanCollide`, which is false.
    - The Hitbox is newPart'd and never set back to colliding.
    - The Torso is 8 x 12 x 4 px at PxStuds 0.1875, which is 1.5 x 2.25 x 0.75 studs (Config.luau Character.Rig).
    - So a wall face can sit 0.375 studs from the middle, inside the 0.8 footprint. Round 1's "inside the hitbox's 0.9" reason was wrong: the Hitbox does not collide.
  - Matches the amended contract 2.11:
    - The middle ray always runs.
    - A side ray runs only when a level ray from the middle ray's start out to the side ray's start meets nothing.
    - Both kinds of ray share one RaycastParams.
    - The highest hit Y is floorTopY.
    - At most 9 rays per participant per sample (5 down, 4 level).
  - Offline geometry model (scratchpad\mv-r2-lint\floor_model.py, run with `python -I`):
    - It uses 3-stud blocks, and a ray that starts inside a block ignores that block, as in Roblox.
    - Samples run at 20 Hz with gravity 115, the Fall rows, and 10 sample phases per case.
    - Results:
      | Case | Expected | Old (r1) | New (r2) |
      |---|---|---|---|
      | 7-block fall with the torso 0.45 off a 10-block pillar face (the reviewer's Studio check) | 20 | 0 or 5, over 2-4 landings | 20, one landing, every phase |
      | 10-block slide down a 12-block pillar face | 35 | 0-15, over 3-4 landings | 35, one landing |
      | 7-block drop in the open | 20 | 20 | 20 |
      | Floor top standing 0.45 off the pillar face | 0 | 0 | 0 |
      | Floor top on a ledge with the middle 0.3 past its edge (the edge stand round 1 added) | 0 | 0 | 0 |
    - This is a model, not Studio. The Studio check stays as the reviewer wrote it: pin an idle bot with its middle 0.45 studs off a pillar face and its feet 7 blocks up, release it, and expect one "fall" hit of 20.
  - Switch rule:
    - FallService is required only by Main, under `Config.Gameplay.Enabled and (Fall.Enabled or Crit.Enabled)`, so with the switch off this code never loads.
    - The change is inside floorUnder and runs only from the sampler.
    - Module scope still creates and connects nothing.
  - If round 1's optional diagonals (fix-movement-r1 #3) are ever added to FOOTPRINT, they get the level-ray guard automatically: every non-zero offset gets its own level ray.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - FallService: 332 lines and 12,086 characters (under 200,000).
  - LF only (0 CR), no BOM, one final LF and no trailing blank line.
  - Line 1 is `--!strict`; the last line is `return FallService`.
  - Main and Stance are byte-identical to round 1.
  - The origs of Main and Stance still equal the mirror (sha1 966c58d97482 and 1996807a845c). FallService is new, so it has no orig.
- [x] Remote cross-reference: no remote or argument changed (R1)
- [x] Purchase-finished handlers: none touched (R2). ProcessReceipt assignments in place: 0 added
- [x] Every handler: FallService has no remote handler. Move_Stance is unchanged (E5, R3)
- [x] DataStore: none touched (E4). SCHEMA_VERSION = N/A
- [x] No magic numbers outside Config: the footprint distance is `Fall.FootprintStuds` and the offsets are unit axes. No loadstring (E3), no permission flag (E2)
- [x] StyLua 2.5.2 (T-Interactive\pipeline\vendor\stylua.exe, the binary Foreman's lib/lint.mjs resolveBin finds; neither STYLUA_BIN nor ~/.local/bin has one), with games/voxelwars/stylua.toml: `--check` exits 0 on the new FallService. A live control in the same run failed (exit 1).
- [x] Selene 0.29.0 (pipeline\vendor\selene.exe, games/voxelwars/selene.toml, std roblox, cached at AppData\Local\selene\roblox.yml), on a copy in scratchpad\mv-r2-lint\src: 0 errors, 0 warnings, 0 parse errors. A live control reported 1 error and 1 warning.
- [ ] Instances proved with search_game_tree / inspect_instance
      Not applicable: offline prep, nothing written to Studio.
- [ ] get_console_output clean
      Not run: no Studio write and no play session, by the task's rules.
- [ ] Luau strict type check
      The toolchain has no luau-analyze or luau-lsp. `rows.FootprintStuds` on `Config.FallRows` now has its type field (Config.luau:82), so the strict check should pass, but nothing ran it.

ISSUES:
#1 [LOW]: A straight drop that starts within FootprintStuds past a ledge's edge reads grounded for its first stud (existed before this round; not changed)
Location: ServerScriptService.Server.Services.FallService, floorUnder lines 132-146 (ROOT\new\ServerScriptService\Server\Services\FallService.luau:137)
Expected: a body whose feet are below a ledge's top is not standing on that ledge.
Actual:
  - The cause:
    - The middle is past the edge, and the side point toward the ledge is still over it.
    - While the feet are within RayUpStuds (1) under the ledge's top, the level ray at feet + 1 passes over the top, so the side ray runs.
    - The side ray hits the top, and `feet - top` is negative, so it passes `<= GroundStuds`.
    - PeakY therefore starts up to 1 stud low.
  - In the model, a 7-block drop straight down with the middle 0.4 or 0.6 past a tower's edge deals 15 instead of 20. Round 1's code read it the same way, plus #2's wall error (0 or 5).
  - Once the drop passes 1 stud, the level ray meets the ledge face and #2's fix takes over.
Impact:
  - Only when a body leaves an edge with almost no sideways speed. Walking off at 16 studs/s moves the middle 0.8 past the edge in 0.05 s, about one sample and a 0.14-stud drop. A knockback throw is faster still.
  - When it happens: under-count only, at most one PerBlock step (5), and a jump crit becomes possible about 0.13 s later.
  - The C170 Fall mark is not affected: dropFrom drops in the spawn's open column and checks that the column is clear.
Fix: reviewer to judge; no change made, because it is outside #2's text.
  - Option: in floorUnder, keep a side hit only when `result.Position.Y <= feet + <tolerance>`. Nothing stands on a top above its feet.
  - The tolerance would be a new Fall row (contract owner), sized from a Studio read of how far a standing bot's FeetY sits under its floor top.
  - Studio check (Server chunk, preview on): pin an idle bot with its middle 0.4 studs past a 7-block tower's edge and its feet level with the top, then release it at rest. Expect 20; today's code reads 15.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts in my set (1 modified this round, 2 unchanged; ArenaDecor not changed), 1,241 lines (332 + 263 + 646)
READY FOR REVIEW
