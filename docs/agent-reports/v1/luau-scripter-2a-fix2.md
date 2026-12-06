<!-- Filed by the Game Master verbatim from luau-scripter's returned message (its harness forbids writing report files). 2026-11-11. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, slice 2a, review fix round 2
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), Edit only
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-2a-fix2.md (my harness forbids writing report files, so this text is the report; please file it there)
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md
Mode: B targeted fixes
Task: r2 #1 (Follow camera re-aimed with no roll, FOV widened, ease toward the moving target, harness centre/FOV/cage sweep with the clamp-only control) and r2 #3 (probe feed tokens escaped). r2 #2 stays with K2.

**Both fixes are in Studio, and the Shots line now matches the one you expected word for word.** The Follow camera stays inside the cage and keeps the clone centred at every lap angle on all three phone sizes. The clone is cropped by up to 11% on the 667 phone (details below).

No play session, no save, no publish, no commit. Every target matched its expected pre-hash before writing and its post-hash after, and was read back. Applied in the reviewer's order, as one round: FollowCamera's signature, then stepCamera, then the harness, then the probe.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (all surgical, each write all-or-nothing on its hash):

| Script | Before: bytes / djb2 / lines | After: bytes / djb2 / lines | Fix |
|---|---|---|---|
| ReplicatedStorage.Shared.WardrobeRules | 22293 / 1046747069 / 677 | 24139 / 1877051182 / 717 | #1 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage | 39774 / 1449083812 / 1357 | 39955 / 1675295098 / 1365 | #1 |
| ServerStorage.VoxelTest.WardrobeHarness | 44926 / 111141170 / 1369 | 46375 / 34391982 / 1405 | #1 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe | 47627 / 1429584352 / 1470 | 47685 / 2559637496 / 1470 | #3 |

Untouched, re-verified in Studio after the writes:

| Script | bytes / djb2 |
|---|---|
| Wear | 12272 / 2254300709 |
| MetaUI | 69386 / 3183157612 |
| RigPreview | 9773 / 2695443977 |
| AnimationPlayer | 52256 / 4167222909 |
| CosmeticService | 16943 / 2494150656 |
| StatsService | 40407 / 1721791440 |

The place still has 143 scripts. Every changed script has `--!strict` on line 1 and `return <Module>` as its last line.

FIXES APPLIED:
- #1 [MEDIUM] Follow camera re-aimed — VERIFIED.
  - Names checked before pasting; all exist as written, so no renames were needed:
    - `focalPx` (local, WardrobeRules 258);
    - `SOLVE.MinDistance` (0.01);
    - `ROOM.Camera.FovMin`/`FovMax`;
    - `Rect` (exported type, line 55);
    - `WardrobeRules.FollowBox(angle).Center` (line 242);
    - `WardrobeRules.Project(cf, fov, viewport, point): Vector2` (line 262);
    - `viewportOf(camera)` (WardrobeStage 175), where stepCamera's local `camera = s.Camera`.
  - Harness names in scope at the sweep: `cf`, `fov`, `free`, `row`, `where`, `fixture`, `camera` (ROOM.Camera) and `EPSILON`.
  - WardrobeRules: header line replaced (2 lines); `FollowCamera(cf, fov, angle, viewport, free): (CFrame, number)` pasted as written, with one deviation:
    - **Deviation:** I added `if position == raw then return cf + offset, fov end` right after the clamp. Without it, an unclamped camera would still be rebuilt through `CFrame.lookAt`, only close to exact. With it, the shot comes back moved, exactly, which is what the comment promises.
    - The `kept < SOLVE.MinDistance` guard follows unchanged.
  - WardrobeStage.stepCamera: pasted as written. `toCf`/`toFov` start at CamTo/CamToFov and become `FollowCamera(s.CamTo, s.CamToFov, s.LapAngle, viewportOf(camera), free)` on the expanded Follow strip. The lerp now runs CamFrom → toCf, so the doubled offset is gone.
  - WardrobeHarness: pasted as written:
    - `FOLLOW_CENTRE_PX = 1`;
    - the three counters (`followChecks`, `followUnclamped`, `followOffCentre`);
    - the sweep: cage, centre within ±1 px, FOV within [FovMin, FovMax] ± EPSILON;
    - the clamp-only control (round 1's camera);
    - the mark return, which now requires `followOffCentre > 0`.
  - Roll check: SolveShot's camera comes from `CFrame.lookAt(position, position + dir)` with world up (cameraAt). Measured |RightVector.Y| = 0 at all three sizes, so the closed form's no-roll assumption holds.
  - Lap angle 0: `FollowCamera` returns `cf` exactly (largest component deviation 0) and the same FOV, at Phone844, Phone772 and Phone667.
- #3 [LOW] WardrobeProbe.feedText — VERIFIED. Both patterns are wrapped as `(string.gsub(token, "%p", "%%%0"))`, the same escape as Wardrobe.literal. The output is the same for today's rows ("{killer} sent {victim} flying" gives "K sent V flying" both ways), and the probe compiles.

PureMarks() in Edit (fresh clones of Shared and the harness):

| Mark | pass | control flagged | Evidence |
|---|---|---|---|
| Rows | yes | yes | 2 problems, unchanged |
| Shots | yes | yes | `105 cases, 32 follow angles, 0 fail \| control 8 corners outside, 12 unclamped follow cameras outside the cage, 12 clamped-only follow cameras off centre` |
| Sources | yes | yes | unchanged: product-only 20 (sourced 18, kit 16), shipped 0, DevSale 16, PerItem 46, Head_Crown 0.93, all four action cases, controls Release1 0 / SourceAlways 18 |

Independent 360-angle sweep, expanded strip, Drop Trail (Follow on the Upper box); camera solved at FOV 52 on all three:

| Phone | Free rect | Angles clamped | Outside cage | Centre error, max | FOV range | Upper box inside, worst (at 180°) |
|---|---|---|---|---|---|---|
| Phone844 (844x390, origin 0,58) | (8, 66, 774x106) | 165 / 360 | 0 | 0.000 px | 52.00 to 60.00 | 95.3% |
| Phone772 (844x390, origin 36,58) | (44, 66, 702x106) | 165 / 360 | 0 | 0.000 px | 52.00 to 60.00 | 95.3% |
| Phone667 (667x375, origin 0,58) | (8, 66, 597x91) | 213 / 360 | 0 | 0.000 px | 52.00 to 60.00 | 88.9% |

My "inside" is the area of the 8-corner projected bounding rectangle that falls inside the free rect; the height fraction is the same. That is a stricter measure than whatever produced your port's 99% / 99% / 96%. The overflow appears where the FOV is capped at 60, which matches your note that corners are not asserted.

REMOTES:
- None (no remote added or changed)

INTERFACE CONTRACT:
- `WardrobeRules.FollowCamera(cf, fov, angle, viewport, free): (CFrame, number)` is pure. Its callers are WardrobeStage.stepCamera and the WardrobeHarness Shots sweep (both changed in this round). No Config values changed.

INSTANCES CREATED:
- None. The VW_WardrobeHarnessTest sandbox was destroyed, and 0 strays remain.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged, v3, ac396a5502ad4479)

VERIFICATION:
- [x] Every write read back with the hashes in the table above; `--!strict` on line 1, last lines intact.
- [x] WardrobeStage and WardrobeProbe compile (loadstring compile-only check; they cannot be required in Edit).
- [x] No remote, ProcessReceipt (still 1 assignment) or DataStore code touched; SCHEMA_VERSION = 3.
- [x] No magic numbers outside Theme rows in game code; `FOLLOW_CENTRE_PX` is a named test tolerance.
- [x] StyLua `--check` and Selene report 0 findings on all four changed files.
- [x] Scratch tree refreshed: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\src-mirror, 143 files, manifest updated.
- [x] Mirror-gate on C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\gamecopy: MIRROR GATE PASSED, 143 scripts, every gate 0 findings, schema v3 unchanged. Exit 0.
- [ ] Not verified on screen (no play or frames session this round).
  The frames session should take two stills at 844x390, expanded, on Drop Trail: one near lap angle 0 and one near pi. Both should show the clone's upper body centred, with no wall and no prop between the camera and the clone.

ISSUES:
- None new. r2 #2 (ClassKit_Buy has no client caller) stays with K2.

WAITING ON AIDEN:
- studio_ui: save the place. Parts 1 and 2 and fix rounds 1 and 2 exist only in the open Studio session.
- studio_ui: the display-awake frames session (the standing ask), now including the two Follow stills above.

TOTAL: 4 scripts modified. Lines after the fix: WardrobeRules 717, WardrobeStage 1365, WardrobeHarness 1405, WardrobeProbe 1470.
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-11, Studio bdf0a278, Edit):
- 143 scripts; the 4 modified and the untouched hashes above (plus Wardrobe 54744/3579998245 and Theme 70830/2879674340 from round 1) equal Studio's; `--!strict` on each; no strays; DevPlayLock nil.
- Mirror run R2g1794455983: 143 files, 0 bad tags, equal to the scratch tree; numstat WardrobeRules +45/-5, WardrobeHarness +46/-10, WardrobeProbe +2/-2, WardrobeStage +11/-3. mirror-gate (master) PASSED, 0 findings.
- DECISION: accepted; to luau-reviewer for the focused re-review, including the scripter's one deviation (the exact-return branch when the clamp does not bind) and the 88.9% worst case on Phone667.
