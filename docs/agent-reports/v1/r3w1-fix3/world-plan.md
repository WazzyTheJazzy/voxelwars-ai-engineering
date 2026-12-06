# F1 plan: C124 isle moves (fix round 3, offline)

Made offline. Nothing here has touched Studio. Every call is one `execute_luau` (Edit) chunk, ASCII, LF, `--!strict` on line 1, StyLua clean and Selene clean (0 warnings), each under 23,000 bytes.

## What it does

- The 7 isle moves (and every row seated on them) from build-movement.md "C124 at gravity 115" are applied to `art/world/arena-{bedwars,skywars,training}-placement.json`; `arena-isle-shapes.json` `reach.gravity` is 115.
- The unchanged generator (`python -I tools/world/make_town_art.py --arenas`) accepted the layout in the scratch copy (`FIX\gamecopy`) and refused nothing. Counts are unchanged: BedWars 156 parts / 24056 tris, SkyWars 116 / 17728, Training 59 / 7332, and the isles per set (8, 16, 7). Duels, TNT Run, Spleef and Murder Mystery are byte-identical except their `version` string (the hash covers the shapes file); nothing pins DecorVersion, and no call rebuilds them.
- Three sets are rebuilt: `ServerStorage.ArenaDecor.Training`, `.SkyWars`, `.BedWars`. 19 Backdrop isles move; 40 / 84 / 84 parts change position (isle parts plus the parts of the pieces seated on them). No script is touched.
- Offline reach table: `FIX\reports\reach-table.md` (after) and `reach-table-before.md`. After the moves, the tightest margin is +1.66 studs at g 115 (Training Side) and +9.00 at g 196.2. Before, it was -6.10 at 115 and +0.96 at 196.2.
- ArenaHarness reads `workspace.Gravity` (ArenaHarness.luau:530, `reachOf`), not a constant. So C124 Sets at 115 needs a play session where Main has set `workspace.Gravity = 115` (the 13a preview window); in Edit it still reads 196.2 and passes either way.

## Order (between X1 and K18)

Run after `X1-release` (state S18) and before `K18-claim-s18`. The place must not be in a play session, and `ReplicatedStorage.GameplayPreview` must be nil.

| # | Call | What |
|---|---|---|
| 0 | `world/90_arena_art_lib.luau` (the repo file, as is, 34,130 bytes) | loads `_G.VW_ARENA` (R.build, R.verify, R.blockIsle). It writes nothing to the place. Reload even if a session already loaded it. |
| 1 | `A0-claim.luau` | refuses if ANY DevPlayLock is present (VoxelTest attr, ServerStorage attr or child, Workspace, ReplicatedStorage) or GameplayPreview is set; sets `ServerStorage.VoxelTest.DevPlayLock = "r3w1-isles <os.time>"` |
| 2 | `I1-training.luau` | rebuild ArenaDecor.Training |
| 3 | `I2-skywars.luau` | rebuild ArenaDecor.SkyWars |
| 4 | `I3-bedwars.luau` | rebuild ArenaDecor.BedWars |
| 5 | `R0-release.luau` | clears the lock; refuses unless it reads `r3w1-isles <digits>` |

Each `I` call returns `OK ...` or `STOPPED ...`. Any STOPPED ends the run: read it, do not continue past it.

## What each I call checks

Before the write (read only; a refusal says "nothing written"):
1. `_G.VW_ARENA` has build, verify and blockIsle; game 10773531246 / place 102398406188704; Edit, not running.
2. `VoxelTest.DevPlayLock` matches `^r3w1%-isles %d+$`; no other lock spot; `GameplayPreview` nil.
3. `ReplicatedStorage.Shared.Config` loads and has `Stance.MaxSpeed` and `Character.JumpHeight` (the reach inputs; gravity comes from `Config.Gameplay.Gravity.Value`, 115 if absent).
4. Exactly one `ServerStorage.ArenaDecor.<Mode>`, and it reads exactly FROM (below): DecorVersion, isle count, BaseParts, seated pieces, row count and a djb2 over the sorted rows.
5. Then it records the script digest (count and djb2 over `path|class|bytes|djb2`, as the apply lib counts it), a part-by-part snapshot, the other sets' versions and a clone of the old set.

After the write (any failure destroys the new set, puts the clone back, resets `R.specs`, and reports whether the set reads FROM again):
1. One set named `<Mode>`; its fingerprint reads exactly TO (below); `DecorTargetParts` is TO.parts and `DecorMissing` equals the old set's.
2. `R.verify(<Mode>)` returns no issue.
3. Before/after comparison over every part: the same `path|size` list; each part sits where it did, or moved by one of the allowed vectors; the count of parts moved equals the expected count.
4. Reach, the ArenaHarness formula on the new set: margin above 0 at g 196.2, and at least 1.5 at g 115 (apply only).
5. Every other ArenaDecor set keeps its version; the script digest (count and djb2) has not moved. Only then the clone is destroyed.

## Fingerprints

The set's fingerprint is `version | isles | BaseParts | seated pieces | rows | djb2`. The djb2 covers the rows `path|x,y,z|sx,sy,sz` of every isle part and `path|pivot|on=<isle id>` of every seated piece, sorted, joined with LF, numbers as `%.3f`. It was computed offline from the generator's output (`FIX\fp.py`, `FIX\world\fingerprints.json`). The version string is the unchanged repo chunk's, so FROM is the set the repo's world/9x chunk builds.

| Set | FROM (current) | TO (after the moves) | Parts moved |
|---|---|---|---|
| BedWars | 2-854f24bc, 8 isles, 156 parts, 32 seats, 68 rows, djb2 738522220 | 2-61688dec, 8, 156, 32, 68, djb2 2091142664 | 84 |
| SkyWars | 2-90e04135, 16 isles, 116 parts, 40 seats, 108 rows, djb2 1554018761 | 2-febb78ad, 16, 116, 40, 108, djb2 1783922317 | 84 |
| Training | 2-ad891336, 7 isles, 59 parts, 24 seats, 52 rows, djb2 2583621017 | 2-6ef9e4b8, 7, 59, 24, 52, djb2 3735750175 | 40 |

Expected allowed vectors (x, z): Training (0,-9), (+6,0), (-6,0); SkyWars (+3,0) and its quarter turns, (+6,+6) and its turns; BedWars (0,-9) and its team turns, (+6,+6) and its turns.

Limit, said plainly: a djb2 over the WHOLE set (every kit mesh part) cannot be made offline, because the kit pieces' part positions live in `ServerStorage.WorldKit`. The call therefore fingerprints exactly what moves (the isles and the seated pieces), pins the whole set's size (BaseParts equals the generator's target) and its version, and proves the rest unchanged with the part-by-part comparison. If the live set was built from a different chunk, the pre-check refuses and prints what it measured.

## Undo

`A0-claim`, then `U3-bedwars`, `U2-skywars`, `U1-training` (any order, only the sets that were rebuilt), then `R0-release`. Each U call has FROM and TO swapped and the original spec from the unchanged JSON, the same pre-checks and post-checks, with the allowed vectors negated and a reach margin of only above 0 at 196.2 (the original layout is inside the 115 reach by design). After an undo the repo's JSONs must be restored too (git).

## Rollback inside a call

A failed call restores the old set from a clone and returns `STOPPED ... | rolled back, the set reads FROM again`. If it reads `NOT FROM: ...` stop and run the matching U call or report it.

## After the calls

- The scripts are unchanged: each call's final line says `scripts <n> / <digest> unchanged`. At S18 expect 159 / 1506002480.
- Copy `FIX\repo\...` into the repo (4 JSONs, architecture-arenas.md), then run `python -I tools/world/make_town_art.py --arenas` in the repo: it rewrites world/91..97. Compare with `FIX\gamecopy\world\9*.luau`; they are identical. Commit them with the JSONs (93..96 change only their version string).
- C124 (Sets) reruns: Edit/Server at 196.2 (gaps only grew), and in the 13a play window with the preview on (g 115). Note C124 belongs to the play session; run it after K18 and P1.
