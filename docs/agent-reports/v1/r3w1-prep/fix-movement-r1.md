=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), fix round 1, Movement owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704), read only. No Studio call was made this round.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\fix-movement-r1.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall", and r3w1\contract.md (2.1, 2.11), plus review-correctness-r0.md #1
Mode: B targeted fixes
Task: Fix review issue 1 [MEDIUM]: FallService's single centre ray misses the floor under a body standing on a block's edge.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1. Only ROOT\new\ServerScriptService\Server\Services\FallService.luau and this report were written. Studio, the repo, the mirror and Config.luau were not touched.

SCRIPTS CREATED:
- None this round. FallService is still the one new ModuleScript of my set (created in the build step).

SCRIPTS MODIFIED:
- ServerScriptService.Server.Services.FallService (ModuleScript, NEW file; draft 309 -> 327 lines, 10,863 -> 11,652 bytes, sha1 f918219fcc5c -> 86ea4155b461). The floor is now the highest top under a five-point footprint, so a body on a block's edge still reads as standing. [surgical: 3 hunks, exactly the reviewer's text]
- ServerScriptService.Server.Main (Script): unchanged this round (263 lines, sha1 5f60d70bf729)
- StarterPlayer.StarterPlayerScripts.Controllers.Stance (ModuleScript): unchanged this round (646 lines, sha1 602535c85276)
- ServerScriptService.Server.Services.ArenaDecor: no file. C124 needs world data, not code (build-movement.md #1).

REMOTES:
- None. This fix touches no remote and no remote argument.

INTERFACE CONTRACT:
- N/A (mode B). One new Config read, which needs the contract owner's row (see configRequests and ISSUES #1):
  - Config keys: `Config.Gameplay.Fall.FootprintStuds = 0.8`, and `FootprintStuds: number` in `export type FallRows`.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes)

FIXES APPLIED:
- #1 [MEDIUM] ServerScriptService.Server.Services.FallService — three hunks, each the reviewer's replacement text unchanged:
  1. Header lines 10-12 now describe five rays, at the root's middle and Fall.FootprintStuds out along X and Z, with the highest top counting.
  2. New block inserted directly above `-- One participant's sample. ...`: `FOOTPRINT` (the centre, plus X, -X, Z and -Z) and `floorUnder(position, feet, rows, params): number?`. Each ray starts at `feet + RayUpStuds`, offset by `offset * rows.FootprintStuds`, and runs `RayUpStuds + RayDownStuds` down with the same Exclude/RespectCanCollide params. It returns the highest hit Y, or nil.
  3. In sample(), the lines from `local result = workspace:Raycast(` through `local floorY = if result then result.Position.Y else nil` became `local floorY = floorUnder(position, feet, rows, params)`. The next line, `local grounded = floorY ~= nil and feet - floorY <= rows.GroundStuds`, and everything after it are unchanged. The landing still passes `floorY :: number`.
  — VERIFIED:
  - I rebuilt the round-0 text from ROOT\diffs\W03-FallService.diff; it matches the build report's sha1 f918219fcc5c. `diff` against the new file shows only these three hunks (10,12c10,12; 118a119,141; 135,140c158).
  - The new text defines `local function floorUnder(` at line 123, and its only call is at line 158. `workspace:Raycast` now appears once, inside floorUnder (line 134). The old `local result = workspace:Raycast(` block is gone.
  - The tail (last 10 lines) ends `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / blank / `return FallService`.
  - Why I agree: the crouch edge guard in Stance (hasFloor: the same five-point cross, EdgeProbeRadius 0.4) keeps some point of a 0.4 cross over a block. Blocks are 3 studs along each axis. A block cannot fit strictly between the middle and the 0.8 point on the same axis, so whenever a 0.4 point is over a block, the middle or the 0.8 point is over it too. Every stand the crouch guard allows, the core bridging move, therefore reads as grounded. The 0.8 offset stays inside the Hitbox's 0.9 half width in every facing, because a square of half width 0.9 turned about Y reaches at least 0.9 along any axis. The rays exclude every character. Cost: five rays per participant per sample, about 27 per frame for a 16-body match.
  - The switch rule holds: FallService is required only by Main, under `Config.Gameplay.Enabled and (Fall.Enabled or Crit.Enabled)`, so with the switch off this code is never loaded. Its module scope gains one constant table and one local function, and creates and connects nothing.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. FallService: 327 lines, 11,652 characters, LF only, no BOM, one final LF, line 1 `--!strict`, last line `return FallService`. Main and Stance are byte-identical to round 0. The origs of Main and Stance still equal the mirror (sha1 966c58d97482 and 1996807a845c). FallService is new, so it has no orig.
- [x] Remote cross-reference: no remote or argument changed (R1)
- [x] Purchase-finished handlers: none touched (R2). ProcessReceipt assignments in place: 0 added
- [x] Every handler: FallService has no remote handler. Move_Stance is unchanged (E5, R3)
- [x] DataStore: none touched (E4). SCHEMA_VERSION = N/A
- [x] No magic numbers outside Config: the footprint distance is the `Fall.FootprintStuds` row, and the offsets are unit axes. No loadstring (E3), no permission flag (E2)
- [x] StyLua 2.5.2 (T-Interactive\pipeline\vendor\stylua.exe, the binary Foreman's lib/lint.mjs resolves, with games/voxelwars/stylua.toml): `--check` exits 0 on FallService, Main and Stance. A live control (`local  spaced = 1`) was reported.
- [x] Selene 0.29.0 (pipeline\vendor\selene.exe, games/voxelwars/selene.toml, std roblox), run on copies in scratchpad\fixmove-lint: 0 errors, 0 warnings, 0 parse errors on the three files. A live control reported 1 error and 1 warning.
- [ ] Instances proved with search_game_tree / inspect_instance
      Not applicable: offline prep, nothing written to Studio.
- [ ] get_console_output clean
      Not run: no Studio write and no play session, by the task's rules.
- [ ] Luau strict type check
      There is no luau-analyze in the toolchain. `rows.FootprintStuds` on `Config.FallRows` type-checks only once the contract owner's field lands (ISSUES #1).

ISSUES:
#1 [MEDIUM]: Config has no Fall.FootprintStuds yet, and FallService now reads it
Location: ReplicatedStorage.Shared.Config (ROOT\new\ReplicatedStorage\Shared\Config.luau: `export type FallRows` about line 71-82, `Gameplay.Fall` about line 744-755). Contract owner's file. It was modified at 13:34 and still has no FootprintStuds at 13:35.
Expected: `FootprintStuds: number,` after `GroundStuds: number,` in FallRows, and `FootprintStuds = 0.8, -- the floor rays also start this far out along X and Z (inside the hitbox's 0.9)` after the GroundStuds row in Gameplay.Fall.   Actual: neither exists.
Impact: none at steps 1-12, because with the switch off FallService is never required. If step 13 (`Gameplay.Enabled = true`) ran without the row, every sample would throw on `offset * nil`. The pcall would warn once, and there would be no crits and no fall damage. Studio's strict analysis would also flag the missing key.
Fix: luau-scripter (Contract owner) — add both lines as written (requested under configRequests). The same Config write (step 1) carries it, so the write order is unchanged. Then integrate reruns StyLua, Selene and mirror-gate on every prefix.

#2 [LOW]: The contract text is behind the fix
Location: r3w1\contract.md 2.1 (FallRows type and the Fall row) and 2.11 "Floor" ("One downward workspace:Raycast ...")
Expected: the contract fixes every cross-file name.   Actual: it names one ray and no FootprintStuds.
Impact: none at run time. A later fixer who "restores" the single ray would bring the edge bug back.
Fix: luau-scripter (Contract owner) — add `FootprintStuds: number` and `FootprintStuds = 0.8` to 2.1. Change 2.11's first Floor bullet to: "Five downward workspace:Raycast calls from feet + RayUpStuds over RayUpStuds + RayDownStuds: at the root's middle and FootprintStuds out along X and Z. The highest hit Y is the floor top." Change its last bullet to: "Grounded when a ray hits and feet - floorTopY <= GroundStuds."

#3 [LOW]: An uncrouched body at an outside corner, or more than 0.8 studs past an edge, may still read airborne
Location: ServerScriptService.Server.Services.FallService, FOOTPRINT / floorUnder
Expected: grounded wherever the engine stands the body.   Actual: the cross misses a block when the middle is past both edges of an outside corner. For example, at (0.3, 0.3) past the corner, every one of the five points is past one edge. It also misses a middle more than FootprintStuds past a straight edge. Crouched stands are fully covered (see FIXES #1). Whether the R6 Humanoid stands an uncrouched body there has not been measured.
Impact: if the engine does stand it there, the reviewer's (a) to (c) can still happen in that narrower band: damage delayed or summed after an uncrouched corner stand, or a rare false crit.
Fix: Game Master in the Studio stage (Server chunk, switch on): stand an idle bot with its root 0.3 studs past both edges of an outside corner, and another 0.85 studs past a straight edge. Read `Humanoid.FloorMaterial` and `FallService.Debug(bot).airborne`. If FloorMaterial is not Air while airborne is true, the Movement owner adds four diagonals to FOOTPRINT, `Vector3.new(1, 0, 1).Unit`, `Vector3.new(1, 0, -1).Unit`, `Vector3.new(-1, 0, 1).Unit` and `Vector3.new(-1, 0, -1).Unit`. They sit at the same radius, so they are still inside the hitbox in any facing, and the total is nine rays. The contract owner then words the row comment as "along X, Z and the diagonals". The straight-edge case is data: FootprintStuds up to 0.85 stays inside the hitbox. I did not add the diagonals now, because the reviewed text and the contract owner's row comment both say "along X and Z".

WAITING ON AIDEN:
- None

TOTAL: 3 scripts in my set (1 modified this round, 2 unchanged; ArenaDecor not changed), 1,236 lines (327 + 263 + 646)
READY FOR REVIEW
