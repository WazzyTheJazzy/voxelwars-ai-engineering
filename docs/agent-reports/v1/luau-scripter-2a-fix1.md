<!-- Filed by the Game Master verbatim from luau-scripter's returned message (its harness forbids writing report files). 2026-11-11. -->

=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, slice 2a, review fix round 1
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), Edit only
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-2a-fix1.md (my harness forbids writing report files, so this text is the report; please file it there)
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md
Mode: B targeted fixes
Task: apply review #1, #2, #3 and #5 from reports/v1/luau-reviewer-2a.md. #4 stays with K2.

**All four fixes are in Studio, and PureMarks() passes in Edit.** That includes the new 8-angle Follow sweep, with its control flagged. The mirror-gate is clean on the 143-file scratch copy.

No play session ran, and nothing was saved, published or committed. Before writing, every target matched the expected pre-hash; after writing, each one matched its post-hash and was read back.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED (all surgical, each write all-or-nothing on its hash):

| Script | Before: bytes / djb2 / lines | After: bytes / djb2 / lines | Fix |
|---|---|---|---|
| ReplicatedStorage.Shared.WardrobeRules | 21782 / 3463171280 / 670 | 22293 / 1046747069 / 677 | #1 |
| StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage | 39500 / 2800143044 / 1351 | 39774 / 1449083812 / 1357 | #1, #3 |
| StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe | 54289 / 2099471197 / 1950 | 54744 / 3579998245 / 1963 | #2, #5 |
| ServerStorage.VoxelTest.WardrobeHarness | 43930 / 2884917156 / 1343 | 44926 / 111141170 / 1369 | #1 |
| ReplicatedStorage.Shared.Theme | 70819 / 1050132369 / 1971 | 70830 / 2879674340 / 1971 | #1, comment only |

Untouched, re-verified in Studio after the writes:

| Script | bytes / djb2 |
|---|---|
| MetaUI | 69386 / 3183157612 |
| RigPreview | 9773 / 2695443977 |
| AnimationPlayer | 52256 / 4167222909 |
| CosmeticService | 16943 / 2494150656 |
| StatsService (byte-identical) | 40407 / 1721791440 |

The place still has 143 scripts.

FIXES APPLIED:
- #1 [MEDIUM] Follow camera kept inside Room.CameraBox — VERIFIED.
  - WardrobeRules: `WardrobeRules.FollowCamera(cf, angle)` added right after `clampToBox`, as your replacement code; header line 18 rewritten and a FollowCamera line added.
  - WardrobeStage.stepCamera now calls `cf = WardrobeRules.FollowCamera(cf, s.LapAngle)`.
  - WardrobeHarness:
    - `FOLLOW_SAMPLES = 8` after PARITY_EPSILON;
    - the lap sweep sits after the "camera outside the cage" check. I confirmed that `free`, `row`, `where` and `cf` are the names in scope there;
    - the sweep has its own control. It counts the unclamped lap camera (`cf + LapPoint(angle) - LapPoint(0)`) outside the cage, and the Shots control now requires both that and the old corner control;
    - the evidence line now also reports the follow angles checked and the unclamped count.
  - Theme line 830 is now "Follow: Solve.FollowBox (Upper) on the clone as it laps" (comment only).
  - Evidence:
    - PureMarks Shots: `105 cases, 32 follow angles, 0 fail | control 8 corners outside, 12 unclamped follow cameras outside the cage`, pass=true, controlFailed=true. 32 = Phone844 and Phone772 expanded, rows as shipped and under DevSale, times 8 angles.
    - An independent 360-angle sweep reproduces your numbers: Phone844 and Phone772 at FOV 52, unclamped 165 of 360 angles outside (minimum Z -21.70), FollowCamera 0 of 360.
- #2 [LOW] Wardrobe cut() re-checks before building — VERIFIED.
  - After the token and roomState guard, Mode set calls `closeNow("match")` and `aliveHumanoid() == nil` calls `closeNow("died")`, each followed by a return.
  - Both names exist and are in scope: `aliveHumanoid` is a local function at line 243. `closeNow` is forward-declared at line 1290, before cut (1374), and assigned at 1557 during module load.
  - Wardrobe compiles (loadstring compile-only check).
- #3 [LOW] Both WardrobeStage lists are bounded — VERIFIED (read back; compiles).
  - stepTurn trims TickTimes to `2 * TicksPerSecondMax`.
  - Sparkle's live count walks `s.Temp` backwards and removes finished bursts.
- #5 [LOW] Feed tokens replaced literally — VERIFIED.
  - New local `literal(token)` (`string.gsub(token, "%p", "%%%0")`) just above renderFeed, used for both tokens.
  - MatchHud has no shared helper; it uses the same raw-pattern gsub, so I did not reuse it.
  - Output check: `{victim} got bonked by {killer}` gives the same result old and new; a `-b.c%` token now matches itself literally.
  - WardrobeProbe's `feedText` has the same raw-pattern gsub. It was not in this round's list, so it is unchanged. Its output is identical for today's tokens.

REMOTES:
- None (no remote added or changed)

INTERFACE CONTRACT:
- `WardrobeRules.FollowCamera(cf: CFrame, angle: number): CFrame` (pure) is the expanded strip's lap camera, clamped to Room.CameraBox. Its callers are WardrobeStage.stepCamera and the harness Shots sweep.
- No Config values changed.

INSTANCES CREATED:
- None. The temporary VW_WardrobeHarnessTest sandbox was destroyed, and 0 strays remain.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (unchanged, v3, ac396a5502ad4479)

VERIFICATION:
- [x] Every write read back: `--!strict` on line 1, last lines `return <Module>` intact, bytes and djb2 equal to the local formatted files.
- [x] PureMarks() in Edit, on fresh clones of Shared and the harness:
  - Rows pass with its control flagged (2 problems);
  - Shots pass with its control flagged, as above;
  - Sources pass with its control flagged. It is unchanged: product-only 20 (sourced 18, kit 16), shipped 0, DevSale 16, PerItem 46, Head_Crown 0.93, all four action cases, controls Release1 0 / SourceAlways 18.
- [x] No remote change (R1 to R3 not affected); ProcessReceipt untouched (1 assignment).
- [x] No DataStore code touched; SCHEMA_VERSION = 3.
- [x] No magic numbers outside Theme rows in game code. FOLLOW_SAMPLES is a named harness constant.
- [x] StyLua `--check` and Selene report 0 findings on all five changed files.
- [x] Scratch tree refreshed: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\src-mirror, 143 files, manifest updated.
- [x] Mirror-gate on C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\work2a\gamecopy: MIRROR GATE PASSED, 143 scripts, every gate 0 findings, schema v3 unchanged (S2 clean). Exit 0.
- [ ] Not verified in play or in frames this round, as instructed.
  Still to see in the frames session: the expanded phone Drop Trail still near lap angle pi shows the clone, not a wall, and the clamped, closer camera keeps the upper body inside the 106 px strip.

ISSUES:
- None new. #4 (ClassKit_Buy has no client caller) stays with K2, as directed.

WAITING ON AIDEN:
- studio_ui: save the place. These round-1 edits, and parts 1 and 2, exist only in the open Studio session.
- studio_ui: the frames session (the existing ask), which now also covers the #1 framing check above.

TOTAL: 5 scripts modified. Lines after the fix: WardrobeRules 677, WardrobeStage 1357, Wardrobe 1963, WardrobeHarness 1369, Theme 1971.
READY FOR REVIEW

---
GAME MASTER VERIFICATION (2026-11-11, Studio bdf0a278, Edit):
- 143 scripts; the 5 modified and 5 untouched hashes above equal Studio's, `--!strict` line 1 and `return <Module>` last on each; no VW_WardrobeHarnessTest; DevPlayLock nil; Edit only.
- Mirror run R2f1794455020: 143 files, 0 bad tags, equal to the scratch tree; numstat Theme +1/-1, WardrobeRules +8/-1, WardrobeHarness +29/-3, Wardrobe +15/-2, WardrobeStage +9/-3. mirror-gate (master) PASSED, 0 findings.
- DECISION: accepted; to luau-reviewer for the focused re-review.
