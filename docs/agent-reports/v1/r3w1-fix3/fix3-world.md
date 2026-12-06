=== WORLD BUILT (OFFLINE PREP) ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (F1)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe, NOT USED (no reads, no writes)
Report path: scratchpad\r3w1\fix3\reports\fix3-world.md
Task: prepare the C124 isle moves so the arena decor is out of jump reach at gravity 115

BUILD TYPE: detail (offline; Studio rebuild calls staged, not run)
LIGHTING: skipped (not this task)

## Answer to step 1
- ArenaHarness reads `workspace.Gravity` (ArenaHarness.luau:530, in `reachOf`), not a constant. MaxSpeed (Config.Stance.MaxSpeed) and JumpHeight (Config.Character.JumpHeight) are read from Config. Nothing to raise for the tests owner. C124 Sets at 115 needs a play session where Main set the gravity; in Edit it reads 196.2.

## Done
- The 7 isle moves and every seated row moved by the same vector: BedWars Home z-9 (7 team rows), Diag (+6,+6) (1 row); SkyWars Ruin x+3 (6 rows), Pillars (+6,+6) (2 rows); Training Yard z-9 (18 rows), SideE x+6, SideW x-6 (1 row each). Row counts were asserted by the script.
- `arena-isle-shapes.json` reach.gravity is 115.
- Generator run in `FIX\gamecopy` (python -I, unchanged generator): accepted the layout, refused nothing. Part and triangle totals unchanged: BedWars 156 / 24056, SkyWars 116 / 17728, Training 59 / 7332 (Duels 70, TNT Run 94, Spleef 86, Murder Mystery 90 also unchanged). Isles per set unchanged (8, 16, 7). Before moving anything, the generator reproduced the repo's world/91..97 byte for byte.
- Reach table (ArenaHarness formula against the generated sets, every Backdrop isle, every reach mode): `FIX\reports\reach-table.md`. Tightest margin after: +1.66 studs at g 115 (Training SideE/SideW), +9.00 at g 196.2. Before: -6.10 at 115 (Training Yard) and +0.96 at 196.2. 19 isles failed at 115 before; none after. Summary of the moved isles:

| Isle | Gap before | Gap after | Margin at 115 | Margin at 196.2 |
|---|---|---|---|---|
| BW Home (x4) | 30.00 | 39.00 | +3.72 | +11.99 |
| BW Diag (x4) | 33.94 | 42.43 | +5.13 | +13.87 |
| SW Ruin (x4) | 39.00 | 42.00 | +2.80 | +11.99 |
| SW Pillars (x4) | 29.70 | 38.18 | +3.44 | +11.58 |
| Training Yard | 24.00 | 33.00 | +2.90 | +9.96 |
| Training SideE, SideW | 27.00 | 33.00 | +1.66 | +9.00 |
| TNT Quarry (x4), Spleef Peak (x4), all Far isles | unchanged | unchanged | +11.72 / +9.53 / above +120 | all positive |

## Studio calls (FIX\world, not run)
A0-claim, I1-training, I2-skywars, I3-bedwars, R0-release, U1-training, U2-skywars, U3-bedwars, plan.md, fingerprints.json. Each call: ASCII, LF, `--!strict` line 1, StyLua --check clean, Selene 0 errors / 0 warnings, 1.4 KB to 22.8 KB. They need the repo's unchanged `world/90_arena_art_lib.luau` loaded first (plan step 0). Each I and U call refuses unless `VoxelTest.DevPlayLock` reads `r3w1-isles <digits>`, checks the exact FROM fingerprint (version, isles, BaseParts, seated pieces, rows, djb2 over `path|position|size`), rebuilds one set with R.build, checks TO, R.verify, a part-by-part before/after comparison, the reach margins (1.5 at 115, above 0 at 196.2), the other sets, and the script digest (must not move), and restores the old set from a clone on any failure. The A0 claim refuses if any DevPlayLock exists.

## Staged repo files (FIX\repo\T-Interactive\games\voxelwars\)
- art\world\arena-bedwars-placement.json
- art\world\arena-skywars-placement.json
- art\world\arena-training-placement.json
- art\world\arena-isle-shapes.json (gravity 115; the repo file was CRLF with no final newline, so the staged copy is LF with a final LF by the hard rule, and git will show every line changed; the DecorVersion hash is over the parsed JSON and does not move)
- architecture-arenas.md (section 1a Reach table only, plus one paragraph under it)
After copying them, `python -I tools/world/make_town_art.py --arenas` in the repo rewrites world/91..97 to match `FIX\gamecopy\world\`: 91, 92 and 97 change; 93..96 change only their version string.

## ISSUES
#1 [MEDIUM]: whole-set djb2 cannot be computed offline
Location: FIX\world\I*.luau, U*.luau
Expected: the strict fingerprint over every row of the set.   Actual: the kit pieces' part positions live in ServerStorage.WorldKit, so offline the fingerprint is exact for the isles and seated pieces (the content that moves), the BaseParts total and the version, and the rest is proved unchanged by the in-call part-by-part comparison.
Impact: if the live set was not built from the repo's current chunk, the pre-check refuses and prints what it measured (nothing written).
Fix: world-builder (Game Master) - run the calls; on a refusal send the printed values back.
#2 [LOW]: the calls were not executed
Location: FIX\world
Expected: runtime proof.   Actual: no Luau runtime offline; the Python port of the fingerprint and the generator output are verified, the Luau is checked by StyLua and Selene only.
Impact: a logic slip would show as a STOPPED line, before any write or with a rollback.
Fix: Game Master - run in the order of plan.md; read each result line.

WAITING ON AIDEN:
- None

READY FOR REVIEW
