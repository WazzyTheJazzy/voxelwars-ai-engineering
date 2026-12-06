=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 5.2 "the player's feel", release R-A, F1's world piece world/d52-01 (GM decision 94); live is v867 (Drop 5.1)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/263-world-builder-drop52-faces.md
Architecture: reports/v2/260-roblox-architect-drop52-feel.md section 4.1 and D42; the code side is reports/v2/261-luau-scripter-drop52-w1a-f1.md, "WORLD-BUILDER CONTRACT (F1, world/d52-01)"
Task: rebuild the twelve LanternFaces unions on the pumpkin's surface; write the replayable world/d52-01 script (apply, undo, status) and run apply and status; prove the geometry in Edit; take before and after pictures of the growers' giants in play.

BUILD TYPE: detail (twelve existing unions replaced in place; no zone, no Map part)
LIGHTING: skipped (not this task; Lighting untouched)

ZONES BUILT: none (the LanternFaces unions)

TAGGED OBJECTS: unchanged (no tag added or removed; the only attribute written is FaceFit = "Surface" on the 12 unions)

ASSETS INSERTED:
- None (the unions are built from 0.54 stud scratch cubes with UnionAsync; nothing generated, searched or inserted)

TOTAL PART COUNT: 886 / 900 (Workspace.Map BaseParts, unchanged at 886: read 886 before and after each apply, each undo and in the final read; the architecture's Map cap is 900, hard limit 1,200)
SPAWN: unchanged (not touched)

RESULT IN ONE LINE: both sides are APPLIED. ServerStorage.Templates.LanternFaces and ReplicatedStorage.Assets.LanternFaces each hold six surface unions with FaceFit "Surface"; the six d4-31 unions of each side are parked in ServerStorage.Undo52. The geometry proof passes. The five growers' giants wear the new faces in play, with FaceFill under them, and the console is clean.

FILES (all new, uncommitted, in T-Interactive/games/giant-pumpkin/):
- world/d52-01-lantern-faces.luau: the replay script, MODE "status" (default, read-only), "apply" or "undo", one chunk each.
- world/d52-02-lantern-faces-proof.luau: the read-only geometry proof (D42.1 and D42.2), one chunk, scratch destroyed inside it.
- reports/v2/263-captures/: 9 jpgs (3 before, 6 after), about 1.9 MB; after-00 (425 KB) is the one the GM may prune.
- The chunks that ran in Studio were each file's code with its header comment block left off (comments only).

## 1. The 12 unions

Templates and Assets rows are identical (the Assets six are Clone()s of the Templates six; the proof and the status compare CFrame, Size, FaceFit, look, flags and fidelity: equal, all six).

| Name | Cells | Size | CFrame (template pivot frame, rotation identity) | FaceFit |
|---|---|---|---|---|
| Face_smile | 12 | 4.04 x 2.54 x 1.54 | (0, 2.75, -2.75) | "Surface" |
| Face_wink | 12 | 4.04 x 2.54 x 1.54 | (0, 2.75, -2.75) | "Surface" |
| Face_stars | 14 | 4.04 x 2.54 x 1.54 | (0, 2.75, -2.75) | "Surface" |
| Face_kitty | 12 | 4.04 x 2.54 x 1.54 | (0, 2.75, -2.75) | "Surface" |
| Face_wow | 12 | 4.04 x 2.54 x 1.54 | (0, 2.75, -2.75) | "Surface" |
| Face_sleepy | 8 | 4.04 x 2.54 x 1.54 | (0, 2.75, -2.75) | "Surface" |

Why all six boxes are equal: every design reaches all four edges of the 8 x 5 grid and both depth 0 and depth 2, so each bounding box is 8 columns x 0.5 + 0.04, 5 rows x 0.5 + 0.04, 3 voxels x 0.5 + 0.04. Computed twice, in Luau (the script) and in node (offline): the same.

Every union: class UnionOperation (a BasePart), Neon #ffd35c, UsePartColor true, Anchored true, CanCollide / CanQuery / CanTouch false, CastShadow true, CollisionFidelity Box and RenderFidelity Precise (as d4-31's), Transparency 0. Exactly one attribute (FaceFit); the d4-31 unions had none. No tags.

Built from: Pumpkin.json's boxes, re-derived. DEPTH computed from the Body, Ribs and Face boxes (boxes and layers agree on all 112 (x, y) columns that hold a Body, Ribs or Face voxel) equals report 260's table exactly:

```
x:           3  4  5  6  7  8  9  10
y7:          2  2  2  1  1  2  2  2
y6:          2  1  1  0  0  1  1  2
y5:          1  1  1  0  0  1  1  1
y4:          1  1  1  0  0  1  1  1
y3:          2  1  1  0  0  1  1  2
```
A lit cell (row r, column i) is the surface voxel x = 11 - i, y = 8 - r, z = DEPTH[y][x]; its centre is (-3.5 + 0.5x + 0.25, 0.5y + 0.25, -3.5 + 0.5z + 0.25); its size is 0.54 cubed. The wink's wide eye ends up on the viewer's left in the pictures, as d4-31 drew it.

Frame asserted before anything moved: Templates.Pumpkin and Assets.PumpkinPreview both have pivot == CFrame.identity, scale 1, children 6, and their plain Face at (0, 2.75, -2.75), size (4, 2.5, 1.5). They, their Face parts, the folder names and Content.LanternFaces are untouched (read back in the final chunk). Content.LanternFaces' six templateName rows are present in the Content Source (checked by plain find; an Edit-mode require can be stale).

## 2. The geometry proof (D42.1, D42.2), Edit, read-only

How: world/d52-02-lantern-faces-proof.luau clones the Pumpkin template's Body, Ribs and plain Face (from both Templates.Pumpkin and Assets.PumpkinPreview) and each of the twelve unions into workspace.D52ProofScratch with CanQuery true and CollisionFidelity PreciseConvexDecomposition, yields twice, casts rays with an Include filter that holds only the clone under test, and destroys the scratch inside the same chunk (read back: gone). About 1,360 rays. It asserts the lock first (the scratch is a Workspace write).

Final result (run on the instances that remain, after the undo test and the second apply): RESULT: PASS.

| Check | Result |
|---|---|
| Clones that read back CanQuery true and PreciseConvexDecomposition after the yield | 18 of 18 |
| Templates.Pumpkin front surface (ray from z -6 through each voxel centre) against DEPTH | 40 of 40 equal, worst error 0.0000; flat under the whole voxel (centre and four corners at +-0.2): 40 of 40 |
| Assets.PumpkinPreview front surface against DEPTH | 40 of 40 equal, worst 0.0000; flat 40 of 40 |
| Lit pattern of each union against its design string (40 positions each): a ray hits a lit position and misses an unlit one | equal for all 12 unions, so the cell counts are 12, 12, 14, 12, 12, 8 on Templates and on Assets |
| Cell front: first hit from z -6 at z = -3.5 + 0.5 x DEPTH - 0.02 (+-0.01) | worst error 0.0000 on all 12 unions |
| Cell back: first hit from z +6 at z = -3.5 + 0.5 x (DEPTH + 1) + 0.02 (+-0.01) | worst error 0.0000 on all 12 (each cell is a 0.54 cube on its voxel) |
| Cell front in front of the template's measured surface at its column (D42.2 allows at most 0.03; below 0.01 would be buried) | 0.0200 to 0.0200 on every lit cell of all 12 unions |
| No cell floating off the pumpkin, none buried | none: the only offset is the designed 0.02 proud margin |
| Templates against Assets (CFrame, Size, FaceFit, look, flags, fidelity) | equal, all six |

One thing worth knowing about the first proof run: it FAILED (611 failures) because of my harness, not the geometry. A union clone's CollisionFidelity set before the clone is parented is silently ignored, so every ray hit the Box front at z -3.5. A diagnostic chunk showed the setter works when set after parenting and applies after one yield (the lit cell then hit at z -2.52 and the unlit cell missed). I fixed the proof (parent first, set, yield) and re-ran it; the comment in the file records the finding. Nothing in the world was changed by the failed run (its scratch was destroyed in the same chunk; the diagnostic's too).

The proof cannot use the drill's literal filter "Body, Ribs, FaceFill and the union": FaceFill exists only on a worn pumpkin, and the real Body, Ribs, Face and unions are CanQuery false (report 261 issue #3). It casts against the template's plain Face, which becomes FaceFill unchanged.

## 3. The replay script and the undo store

world/d52-01-lantern-faces.luau, MODE "status" by default. Each mode is one chunk. Asserts in this order: the ids (line 1), Edit with no play session, no DevPlayLock (status reports the lock instead of refusing, since it writes nothing); then for apply: both Pumpkin template frames, Content's six templateName rows, each side's state (BASE, or APPLIED with its undo store holding the six d4-31 unions; anything else refuses before one instance moves), no leftover scratch, and the hand-typed designs against the cell counts. Every refusal message is built only inside an `if ... error(...)` on a failure; there is no `assert(ok, "..." .. x)` in it.

- apply: builds the six in workspace.D52Temp (scratch, destroyed in the chunk), clones the Assets six, checks all twelve against the spec, re-checks Edit and the lock after the yields, then in one non-yielding stretch parks each old union in the undo store and parents its replacement in the same step (a face is never missing; Templates and Assets move in the same stretch). It reads everything back (spec, undo store, Templates against Assets, Map part count) and rolls the whole move back if anything is off. A half-finished earlier run (one side APPLIED) is completed.
- undo: expects each side APPLIED with the six d4-31 unions in its store, puts the old unions back in the same way, destroys the surface unions it replaced (apply rebuilds them identically), removes the emptied store folders and, if nothing else is in it, ServerStorage.Undo52. It rolls back on a failed read-back.
- status: both sides' state, every union against the spec (size, CFrame, FaceFit, flags, look), Templates against Assets, the undo store, leftover scratch, Workspace.Map part count.

What I ran, in order (all with DevPlayLock nil, Edit, no play session):
1. status: both sides BASE, no store, Map 886.
2. apply: Templates and Assets APPLIED in one pass; Map 886 -> 886.
3. proof 1 (harness bug, FAIL), diagnostic, proof 2 PASS.
4. status: APPLIED both, each store "the six d4-31 unions", spec met on all 12, Templates against Assets equal.
5. undo (a real test of the undo path): 12 surface unions destroyed, the 12 d4-31 unions back; ServerStorage.Undo52.LanternFaces, .AssetsLanternFaces and Undo52 removed; both sides BASE; Map 886 -> 886.
6. apply again: same result as step 2.
7. proof again on the final instances: PASS (the table in section 2 is from this run).
8. final read-only chunk after the "after" session (section 6).

The undo store (ServerStorage.Undo52, final read): LanternFaces holds the six d4-31 Templates unions, AssetsLanternFaces the six d4-31 Assets unions; each is UnionOperation, no FaceFit, size (4, 2.5, 1.5); nothing else is in Undo52. ServerStorage does not replicate, so players never download them; they do travel in the place file when it is published. To roll back: run the file with MODE "undo". Undo this world step BEFORE W1b's own undo (that one refuses while a FaceFit union exists). The store is removed only by undo; deleting it by hand would lose the rollback.

## 4. The pictures (play, Client)

Cameras were computed from each giant's pivot and scale, so before and after use identical positions: fern (smile) front, rosie (wink) front, fern three-quarter. The 3D view drew in all of them (display hold running). Originals are in the session's tool-results folder; copies are in reports/v2/263-captures/.

| Before (old d4-31 unions, 17:43Z and 17:48Z) | After (surface unions, 18:06Z) | What changed |
|---|---|---|
| before-01-fern-smile-front.jpg | after-01-fern-smile-front.jpg | The eyes were tall slabs standing proud of the face and the smile a thick bar; the unlit plain-face cells were pits (dark hollows around the eyes and at the mouth corners). After: eyes and smile lie on the surface, the face area is body-coloured with no pits, and the smile bends with the pumpkin's stepped front |
| before-02-rosie-wink-front.jpg | after-02-rosie-wink-front.jpg | Same, for the wink (the wide eye is on the viewer's left in both) |
| before-03-fern-smile-three-quarter.jpg | after-03-fern-smile-three-quarter.jpg | The old right eye and the smile's end stood out past the pumpkin's outline, their glowing sides showing. After: nothing past the outline; every cell sits on the stepped surface |
| (none) | after-04-mabel-stars-front.jpg | The stars face (14 cells) flush, readable |
| (none) | after-05-fern-smile-side-profile.jpg | A pure side-on profile: the cells sit flush with the pumpkin's stepped silhouette. I enlarged the face region offline; the lowest cell's front edge lines up with the orange step above it, nothing is a bump |
| (none) | after-00-fern-smile-front-first-frame-of-session.jpg | The first capture of the after session, before the bed's soil had drawn: the foreground is grass, not soil. Not the unions; the retake (after-01) shows the soil as in the before shot |

What the five giants read in the Client datamodel after the swap (fern 1 smile, rosie 2 wink, mabel 3 stars, theo 5 wow, bert 6 sleepy): each has `Face` (UnionOperation, FaceFit "Surface", Neon, UsePartColor true, #ffd35c: the code never repainted it) and `FaceFill` (UnionOperation, SmoothPlastic, #f5a43a, the row's prizePalette.body) and exactly 6 BaseParts (Body, Face, FaceFill, Leaf, Ribs, Stem). Before the apply the same five had `Face` with no FaceFit and no FaceFill. That is D42.4 for the growers' giants. The giants are about 5.4 to 6.7 studs wide (scale 0.77 to 0.96); the 3, 10 and 20 stud sizes of D42.3 and D42.7 were not captured.

Not run by me (not in the task): D42.3 (a seeded server Prize; the server path SeasonService.buildPrize wearing the Templates six, so it was not exercised, though the Templates six equal the Assets six that the client exercised), D42.5 (JackGlow at Face), and the in-play old swap after an undo (D42.6; the "before" shots show the old swap working with the d4-31 unions, and the undo restoring BASE is proved in Edit). The kitty face (index 4) is worn by none of the five growers, so it has no picture, only the geometry proof; a seeded Prize with face 4 in D42.3 will be its first on-screen render.

Console after the "after" session, read before stopping play: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" (the designed notice) and 5 identical engine warnings (CorePackages UIBlox "FoundationProvider not found"). Nothing from Main, a Service, FairClient or a Client module; no "not built yet, the Jack face stands in" warning from SeasonService.

## 5. The lock times (UTC, 2026-10-26)

- 17:37:00 scripter-262 held DevPlayLock "scripter-262 2026-10-26T17:36:34Z". I read the lock through the Server datamodel of their running session with one read-only execute_luau (it only read ServerStorage's attributes; nothing written, no session touched). A second read-only query a few minutes later found the session over ("Server datamodel is not available in Edit mode"). I waited and wrote nothing in Studio meanwhile.
- 17:40:32 Studio in Edit, not running, DevPlayLock nil. I did not touch their lock or Dev* attributes.
- Play session 1 ("before"): Dev* before: none (12,780 instances scanned). DevPlayLock "world-263 2026-10-26T17:42:25Z" and DevDataMode "Memory" set 17:42:25; play started about 17:42:30; captures at 17:43:08 and 17:43:18; a third capture, batched in parallel with the 17:43:18 one, timed out and held the tool for about 5 minutes before returning; its retry captured at 17:48:28; play stopped about 17:48:35; both attributes cleared at 17:48:46 (the clearing chunk first checked the lock was mine). Dev* left anywhere: none. Studio Edit only. The session ran about 6 minutes: about 1 minute over the 5-minute limit (issue #1).
- 17:49 to 18:05: Edit-only work (status, apply, proofs, undo, apply, proof); every write chunk asserted Edit, not running, DevPlayLock nil in-chunk; no play session.
- Play session 2 ("after"): Dev* before: none (12,795 instances scanned). DevPlayLock "world-263 2026-10-26T18:05:41Z" and DevDataMode "Memory" set 18:05:41; play started right after; six captures 18:06:06 to 18:07:06; console read; play stopped; both attributes cleared at 18:07:40. Dev* left anywhere: none; scratch folders left in Workspace (D52Temp, D52ProofScratch, D52Diag): none. About 2 minutes. get_studio_state: Edit only.

## 6. Final state read-back (Edit, after session 2)

DevPlayLock nil, DevDataMode nil, Edit, not running. Both LanternFaces folders: six UnionOperations each, all as in section 1. Undo52 as in section 3. Templates.Pumpkin and Assets.PumpkinPreview: pivot identity, scale 1, 6 children, Face at (0, 2.75, -2.75) size (4, 2.5, 1.5), colour #f0841c (unchanged). The four scripts of report 261 are byte-for-byte as that report left them: Balance 61,475 B djb2 3935371881, Content 127,950 B 4021546426, SeasonService 53,762 B 4035816530, GrowerBeds 26,036 B 153480837 (all four equal). Workspace.Map BaseParts 886. No scratch in Workspace. ServerStorage.AgentHelpers: absent. I wrote no Studio script, GUI, tag or other world change, did not save or publish, and did not commit (the two world scripts, the captures folder and this report are new uncommitted files in the repo).

VERIFICATION:
- Unanchored parts: 0 (all 12 unions Anchored true); default-named instances: 0 (Face_<id>; the scratch folders and cubes are gone)
- Decorative or thin parts with CanCollide=true: 0 (all 12 unions CanCollide false, CanQuery false, CanTouch false)
- Untagged slabs with CanCollide=false: not applicable, no slab or floor was built (the 12 unions are decoration, all false by design)
- Interactive objects inside solid geometry: 0 (none built)
- Sealed openings: 0 (none built)
- Tag counts match the tags table: yes (no tag touched)
- Console errors or warnings after build: 0 from the game (5 engine UIBlox warnings, the designed Memory notice)
- Screenshot: taken, the faces sit on the pumpkin with no floating cell and no pit; the 3D view drew in all nine
- Geometry proof (D42.1, D42.2): PASS on the final instances (section 2)
- Replay script: status, apply, undo and re-apply all run live; the rollback paths were not triggered (no failure to roll back)

REMOVED: None. (The twelve d4-31 unions were moved to ServerStorage.Undo52, not deleted. The first apply's twelve surface unions were destroyed by my own undo test and rebuilt by the second apply; all mine, this cycle.)

ROLLBACK:
- Run world/d52-01-lantern-faces.luau with MODE = "undo" (one chunk, Edit, no lock held by anyone): the d4-31 unions return, the 12 surface unions are destroyed, ServerStorage.Undo52 is removed. Do this before W1b's undo.
- Nothing else changed: no Lighting, spawn, tag, Map part or script was touched; there is no lighting record to restore.

ISSUES:
#1 [LOW]: the "before" play session ran about 6 minutes, over the 5-minute limit
Location: play session of 17:42:25Z to about 17:48:35Z (DevPlayLock "world-263 2026-10-26T17:42:25Z")
Expected: at most 5 minutes   Actual: about 6 minutes, because one of two screen_capture calls I batched in one message timed out and held the tool for about 5 minutes; its retry captured at 17:48:28 and I stopped play at once
Impact: none seen: no other holder waited (the lock and the Studio state were clean at 17:48:46), nothing broken. Disclosed because the rule is a hard limit.
Fix: world-builder (done): never batch screen_capture calls; one at a time, with the clock checked. The second session ran 2 minutes.

#2 [LOW]: drill D42.1 as written cannot be run on the real instances, and a harness trap
Location: report 260 section 11 D42.1; world/d52-02-lantern-faces-proof.luau
Expected: "a ray first hits the union"   Actual: raycasts skip CanQuery-false parts (report 261 #3), FaceFill exists only on a worn pumpkin, and a union clone's CollisionFidelity set BEFORE the clone is parented is silently ignored (found 2026-10-26: 611 false failures); set it after parenting, then yield once
Impact: a drill author following the text would read "no hit" on correct geometry, or "box hit" on a clone whose fidelity never applied
Fix: GM: use world/d52-02 for D42.1 and D42.2 (it casts against the template's plain Face clone and the union clones); consider adding the parent-first fidelity finding to luau-notes under KNOWN GOTCHAS (the existing union-fidelity line says only that it applies after a yield).

#3 [LOW]: the kitty face has no on-screen picture
Location: Templates and Assets LanternFaces.Face_kitty (index 4)
Expected: a capture of each design   Actual: none of the five growers wears index 4 (fern 1, rosie 2, mabel 3, theo 5, bert 6); kitty is proved by geometry only (12 cells, pattern equal to the design, 0.02 proud)
Impact: none known; the kitty design (ears with a gap row) was redrafted in Drop 4 after it read as angry brows, so its first look on the new surface is worth one capture
Fix: GM: have D42.3's seeded Prize wear face 4 and capture it (front and three-quarter).

#4 [LOW]: ServerStorage.Undo52 will travel in the place file when published
Location: ServerStorage.Undo52 (12 old unions, a few KB, not replicated to clients)
Expected: nothing in the live place that is only for rollback   Actual: the store stays until undo removes it
Impact: none for players; the file carries 12 extra small unions
Fix: GM: decide at the release preflight: keep it as the in-place rollback, or accept that removing it means giving up the in-place undo (this file's undo is its only remover). No mode drops the store without restoring the old unions; say so if you want one.

WAITING ON AIDEN:
- None

READY FOR REVIEW

GAME MASTER (2026-10-26): ACCEPTED.
- Verified in Studio at about 18:12 UTC:
  - both LanternFaces folders hold the six UnionOperations with FaceFit "Surface";
  - ServerStorage.Undo52 holds LanternFaces 6 and AssetsLanternFaces 6;
  - Map 886, no D52 scratch, no Dev* attribute, Edit, no lock.
- The pictures, before-01 against after-01: the old smile's ends and the right eye stood past the pumpkin's outline. The new cells lie on the stepped front, with nothing past the outline and no pits.
- Rulings:
  - #1: disclosed, no harm.
  - #2: world/d52-02 is the D42.1/D42.2 proof. The parent-first fidelity finding goes to luau-notes' KNOWN GOTCHAS (GM follow-up).
  - #3: the D42 drill seeds a Prize wearing face 4 (kitty) and captures it.
  - #4: Undo52 stays as the in-place rollback, as Drop5Stage does. R-A's preflight expects it in ServerStorage.
