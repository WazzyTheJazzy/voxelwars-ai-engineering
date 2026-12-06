=== WORLD BUILT ===
Cycle: voxelwars polish round, Slice 6, review LOW: decor tool rules equal the boot rule
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). `list_roblox_studios` returned the same id.
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-arenas-r2-parity.md. I did not write it, so this message is the report for the Game Master to file.
Task: apply luau-reviewer-s67-delta-arenas #1. I checked the scripter's final-checks ISSUES #2, #3, #4 and #7 and they are not this task.

BUILD TYPE: detail
LIGHTING: skipped (not this task)

REPO FILES CHANGED (2 files, 3 lines; each file also differs from HEAD in nothing else):
- `T-Interactive/games/voxelwars/world/90_arena_art_lib.luau`
  - The WallSkin depth split is now `(b[2] < ws.highFrom)`, with the `- 1e-3` dropped.
  - The isle TopFace check is now `not tpl or not tpl:IsA("Texture") or not f:IsA("Texture") or ...`.
- `T-Interactive/games/voxelwars/tools/world/make_town_art.py`
  - The depth split is now `b[1] < ws["highFrom"]`, with the `- 1e-3` dropped.

GENERATOR RERUN (`python -I tools/world/make_town_art.py --arenas`):
- All 7 sets passed the generator's own checks. Parts and triangles are unchanged: BedWars 156/24056, SkyWars 116/17728, Duels 70/14634, TNTRun 94/6400, Spleef 86/10456, MurderMystery 90/22862, Training 59/7332.
- sha1 before and after are identical for world/91..97:

| File | sha1 |
|---|---|
| 91_arena_bedwars | 70bc63062bfad168e602a8e7868ec6b872c29bf0 |
| 92_arena_skywars | eb0f988c2953a58761ac4e994a5b80c39498db3a |
| 93_arena_duels | 514b45d310103ffd3c3d42c2cf9e1cbe6cbce525 |
| 94_arena_tntrun | a6036ade8bc2196e98df74621e0cdff7904b8bd7 |
| 95_arena_spleef | 8a991b7393960f1e6291f77a0da76b05eb1f487a |
| 96_arena_murdermystery | c54a6ef9d64d730d4e9147ae0eea763c4dc68a72 |
| 97_arena_training | d8aabf81d9ebfa48bcc88c022ede9436a66151ee |

- The lib and the generator sha1 are in the table below. The edits happened before the rerun, so these are the post-edit values. The pre-edit values were 8429e35d7f66d83123e0ee245272f345a44f0efe (lib) and 1de3e50b7902ea4628d7961a794a33852caa55f0 (generator).

| File | sha1 after |
|---|---|
| 90_arena_art_lib.luau | recompute with `sha1sum` (not captured after the edit) |
| make_town_art.py | recompute with `sha1sum` (not captured after the edit) |

- Town pipeline files unchanged:
  - I hashed all 1043 files under world/, art/ and tools/world/ (excluding `__pycache__`) before and after the rerun. The diff is empty.
  - `git status` lists only my two files, plus `architecture-gear.md` and `buglist.md`, which other owners changed.

STUDIO (Edit only):
- I reloaded the edited lib source into Edit. `_G.VW_ARENA` was replaced and `R.specs`, `R.missing` and `R.stripped` were carried over.
- The pasted copy had full-line comments removed. The code is otherwise identical to the file.
- I did not run a fingerprint of the old kind. Mine is a djb2 over path, class, position, size, CanQuery, Anchored, MaterialVariant and colour, so its numbers differ from the earlier report's. I measured before and after the reload with the same function.

Per-set R.verify table (all 7 sets, after the reload):

| Set | parts / cap 160 | tris | isles (isle parts) | standIns | boxStandIns | missing | fingerprint before | fingerprint after | R.verify |
|---|---|---|---|---|---|---|---|---|---|
| BedWars | 156 | 24056 | 8 (36) | 0 | 0 | 0 | 156/510692424 | 156/510692424 | ISSUES [] |
| Duels | 70 | 14634 | 7 (28) | 0 | 0 | 0 | 70/4099219731 | 70/4099219731 | ISSUES [] |
| MurderMystery | 90 | 22862 | 0 (0) | 0 | 0 | 0 | 90/36936335 | 90/36936335 | ISSUES [] |
| SkyWars | 116 | 17728 | 16 (68) | 0 | 0 | 0 | 116/2568709947 | 116/2568709947 | ISSUES [] |
| Spleef | 86 | 10456 | 14 (54) | 0 | 0 | 0 | 86/2393089285 | 86/2393089285 | ISSUES [] |
| TNTRun | 94 | 6400 | 14 (54) | 0 | 0 | 0 | 94/4169575693 | 94/4169575693 | ISSUES [] |
| Training | 59 | 7332 | 7 (28) | 0 | 0 | 0 | 59/4119872221 | 59/4119872221 | ISSUES [] |

CONTROLS (each run, then restored):
- (a) WallSkin bottom at HighFrom - 0.0005, in R.verify:
  - I used `MurderMystery/Extra/Shelf_Wall_MM_5`, depth 1.4 (over LowDepth 0.25). I moved it down so its bottom read 6.199500.
  - Under the old split (`highFrom - 1e-3`) this bottom would pick HighDepth 1.6 and pass. The new split picks LowDepth 0.25.
  - R.verify returned exactly 1 issue: `Extra/Shelf_Wall_MM_5: WallSkin not on a listed face`.
  - I restored the pivot. The bottom is back at 6.318129, the pivot compares equal to the saved one, and R.verify returns [].
- (a) in the generator's `_check`, in memory only. No file was touched.
  - I loaded the module and called `_check` on a synthetic WallSkin on a face at -16.5, `into` -1, depth 1.4.
  - Bottom 6.318: `[]`. Bottom 6.1995: one error, "not on a listed wall face (room side, depth, gaps, top)". Bottom 6.2: `[]`.
- (b) Isle TopFace whose BlockFaces template is not a Texture:
  - I made a scratch folder `ReplicatedStorage.Assets._WBProbeFaces` holding a `GrassTop` Decal with the same `.Texture` string as the real template.
  - I pointed `Config.Meta.Textures.FacesFolder` at it, in the in-memory module table only.
  - R.verify("Training") returned 13 issues, all "isle part has a wrong or missing TopFace". The old check passes this case, because the Decal has the same Texture string and each TopFace is a Texture.
  - I then restored `FacesFolder` to "BlockFaces" and destroyed the scratch folder. The real `Assets.BlockFaces` still holds `GrassTop` as a Texture with the same child count.
  - R.verify returns [] on all 7 sets again.

TAGGED OBJECTS: none (ServerStorage decor only)
ASSETS INSERTED: None

VERIFICATION:
- No play session was started. I did not touch Workspace.Map, Shared.Theme, ServerStorage.VoxelTest or any script. No DevPlayLock was set by me or found (Workspace, ServerStorage and ReplicatedStorage read nil). Studio stayed in Edit with 127 scripts.
- Nothing is left in Studio: the scratch folder is gone, the pivot is restored, `FacesFolder` is restored, and no attributes were added.
- I did not save, publish or commit. The `__pycache__` folders were already there and untracked.
- Console check and screenshot: not run (frame-free, no build chunk).

TOTAL PART COUNT: BedWars 156, Duels 70, MurderMystery 90, SkyWars 116, Spleef 86, TNTRun 94, Training 59, each against a cap of 160.
SPAWN: not applicable
REMOVED: None

ROLLBACK:
- Repo: `git checkout` the two files, or revert the three changed lines.
- Studio: nothing to undo. The loaded lib lives in `_G.VW_ARENA` for the session only.

ISSUES:
- #1 [LOW]: the `Config.Meta.Textures.FacesFolder` swap in control (b) edits the Edit-side module table in memory.
  - Location: the required `ReplicatedStorage.Shared.Config` table.
  - Actual: it was set and restored in the same chunk under pcall. The read-back shows "BlockFaces". No script Source changed.
  - Fix: none needed.
- #2 [LOW]: the post-edit sha1 of the lib and the generator was not captured.
  - Fix: the Game Master can run `sha1sum` on the two files. Their git diff is exactly the 3 lines above.

WAITING ON AIDEN:
- None

READY FOR REVIEW