=== SCRIPTER REPORT ===
Cycle: 8
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-008/luau-scripter.md
Architecture: gamemaster/architecture.md (cycle 8 patches Q1-Q59, gamemaster/reports/cycle-008/roblox-architect.md)
Mode: E cross-cutting
Task: Build Order "M1 LOW round (cycle 8)" step 2: #21, #22, #23, #24, #25 and #27, written in the order Balance → GuideRules → GuideTrailRules → GuideTrail → GuideView. #26 is walkthrough-only.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- game.ReplicatedStorage.Shared.Config.Balance (ModuleScript, 319 -> 327 lines), djb2 2022288671 -> 3444285963, 13325 -> 13865 bytes [surgical]
  - Guide.Trail: WidthStuds 5 -> 4 and RowNarrowStuds 2 -> 1.5 (#27).
  - New row: SwimObstacleNames = {"RudderBlade"} (#22). Guide.Trail now has 49 keys.
  - The ObstaclePadStuds comment now reads exactly "route clearance from an obstacle; cannot grow (helm stand point); equals half the 4-wide chevron".
  - Updated comments: the chevron block (4/2.5/1), HullSwimPadStuds, and SideHysteresisStuds (it now also holds the target ladder).
- game.ReplicatedStorage.Shared.GuideRules (ModuleScript, 530 -> 553 lines), djb2 2142716345 -> 2602603599, 18225 -> 19577 bytes [surgical]
  - #21: edgePlacement's ray now starts at O = (0.5, clamp(0.5, minY, maxY)). It is written as max(minY, min(0.5, maxY)), so a track whose bounds cross cannot throw.
    - Its direction is still (qx − 0.5, qy − 0.5).
    - With no crossing, the arrow sits at O.
    - The no-direction park (0.5, minY, 0) and the behind dock are unchanged.
  - #25: new pure `ladderSide(current, localX)` with TARGET_LADDER_PORT and TARGET_LADDER_STARBOARD constants, and the header and CENTER comments updated.
- game.ReplicatedStorage.Shared.GuideTrailRules (ModuleScript, 827 -> 887 lines), djb2 476960666 -> 3144010475, 27708 -> 30054 bytes [surgical]
  - #22:
    - Shape gains `swimObstacles: { [string]: Box }?`, and KEY_TYPES gains SwimObstacleNames ("table").
    - VIA_A and VIA_B are built from ObstacleNames and SwimObstacleNames.
    - `detour(out, box, pad, nameA, nameB, awayFrom: Box?)`: with awayFrom, the side is sign(this box's centre − awayFrom's centre) on the other axis, and the ordinary rule applies when that is 0. With awayFrom given, the other-side fallback is off.
    - swimRoute detours each shape.swimObstacles box after the hull, padded by HullSwimPadStuds, with awayFrom = the hull.
  - #24: new `cellSpan(coord, size, slack)`.
  - validate: one line per non-string SwimObstacleNames entry; the list may be empty.
- game.StarterGui.ShipHud.GuideTrail (ModuleScript, 1585 -> 1658 lines), djb2 707230366 -> 952763621, 53727 -> 56326 bytes [surgical]
  - #22: ensureShape reads each SwimObstacleNames part into shape.swimObstacles.
    - It clears the table first and skips a missing part. There is no insideHull test.
    - The boxes are preallocated in buildDerived (`_derived.swimObstacleBoxes`).
  - #24: sampleHeight reads every cell in cellSpan(x) × cellSpan(z), with CELL_EDGE_SLACK_STUDS = 0.001, and takes the highest.
    - Ship frame: water only when every one of those cells is MISS.
    - World frame: the highest max(hit, sea).
  - #23: refreshWorldFilter() excludes Workspace.Ships plus every Players:GetPlayers() Character, in order.
    - At the World-frame tick it compares the kept list, and builds a new list only on a difference.
    - `_worldFilter` is now { count, list }.
  - Also: `local Players` was added, and the header now reads rows 4, 2.5 and 1.
  - The tilt section, the Frame section, placeChevrons and updateVisibility are byte-identical to the fix3 version.
- game.StarterGui.ShipHud.GuideView (ModuleScript, 1552 -> 1548 lines), djb2 160380790 -> 376303810, 50569 -> 50357 bytes [surgical]
  - #25: its only change: while both ladders are cached, `_nearLadder = GuideRules.ladderSide(_nearLadder, hullRoot.CFrame:PointToObjectSpace(root.Position).X)`. This replaces the distance compare.
  - The one-ladder fallbacks are unchanged. No top-level local was added; the count stays at 187.

REMOTES:
- None
  - Client-only visual rules. No remote, server script or replicated state changed.

INTERFACE CONTRACT:
- Attributes: none new or changed.
  - GuideTrail* on GuideLayer: GuideTrail is still the only writer.
  - GuideView still writes the snapshot's nearLadder, now via GuideRules.ladderSide.
- Config keys:
  - Balance.Guide.Trail.WidthStuds = 4
  - Balance.Guide.Trail.RowNarrowStuds = 1.5
  - Balance.Guide.Trail.SwimObstacleNames = {"RudderBlade"} (deep-frozen; 49 Guide.Trail keys)
  - Balance.Guide.Trail.ObstaclePadStuds = 2 (comment only)
  - Balance.Guide.SideHysteresisStuds = 2 (readers: GuideView, and now GuideRules.ladderSide)
- Functions:
  - GuideRules.ladderSide(current: string, localX: number): string. Pure; called by GuideView.updatePlaceFields.
  - GuideTrailRules.cellSpan(coord, size, slack): (number, number). Pure; called by GuideTrail.sampleHeight.
  - GuideTrailRules.Shape.swimObstacles: written by GuideTrail.ensureShape, read by GuideTrailRules.swimRoute.
  - detour(..., awayFrom: Box?) is private to GuideTrailRules.
  - GuideTrail constant CELL_EDGE_SLACK_STUDS = 0.001: a float tolerance like TOUCH_STUDS, not a Balance row.
- Authority: nothing authoritative. Every change is client-side drawing and cue selection; the server owns tutorial progress, as before.

INSTANCES CREATED:
- None
  - Temporary test instances were destroyed in the same call and confirmed absent afterwards. They were:
    - the ServerStorage folders C8GuideRulesCheck, C8TrailRulesCheck, C8ValidateNeg, C8EdgeSweep and C8EdgeSweep2;
    - the Edit-harness Sloop clones C8TrailTestShip and C8SwimShip, with their test characters;
    - the in-play probe folder ReplicatedFirst.C8FilterProbe.
  - Workspace still has 156 BaseParts under Map, plus Terrain, and no GuideTrail folder in Edit.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED: (mode E; one line per buglist item, for the Game Master's step 7)
- #21 [LOW] ReplicatedStorage.Shared.GuideRules — edge-arrow ray origin O. VERIFIED:
  - The GuideRules check (cycle-8 rows) returns `0 failed`, including the 4 new short-layer edge cases; validate() is empty.
  - Sweep: 20000 random inputs with the centre in the track (half height ≤ 0.103, or nil, both behind and not) were compared with cycle 6's algorithm (the same clone with the origin and fallback reverted). All 20000 are bit-identical.
  - Sweep on 133-194 px layers (half height 0.103-0.168), 37509 off-screen targets:
    - whole arrow outside 0.255..0.615: 0;
    - arrow neither on its ray from O nor at O: 0;
    - under cycle 6's code, 19593 of them sat off their ray, e.g. q=(0.53, 1.80) at half height 0.122 parked at (0.500, 0.389), where it now sits at (0.500, 0.481).
- #22 [LOW] Balance / GuideTrailRules / GuideTrail — swim routes go round the rudder. VERIFIED:
  - The GuideTrailRules check returns `0 failed` with the cycle-8 rows:
    - swim astern `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort` 57.395;
    - swim off stern (5, 33) the same route, 57.899.
  - With swimObstacles nil or {}, swim astern stays cycle 7's `Feet>HullA>LadderPort` 52.0.
  - Edit exercise, level and rotated Sloop clones:
    - RudderBlade boxes to x −1.00..1.00, z 32.00..36.00 in HullRoot space.
    - The swim from (5, 33) reads the swim off stern route.
    - Every drawn chevron centre stays ≥ 3 studs from the RudderBlade box: min 3.000000 over 20 march phases (138 centres) in both poses. From (5, 34): 3.000000 level, 3.000011 rotated.
- #23 [LOW] GuideTrail — world rays skip every character. VERIFIED in a play session (Client, 1 player), on a clone of the live module that exposes its filter:
  - the filter holds exactly [Workspace.Ships, Workspace.Partydude896];
  - a second tick did not rebuild the list;
  - in Edit (0 players) the list is [Workspace.Ships] and a second tick does not rebuild it.
- #24 [LOW] GuideTrailRules / GuideTrail — cell-edge samples. VERIFIED:
  - cellSpan rows pass in the check.
  - Edit exercise, both poses: ship samples at x = −10 − 1e-7, −10 and −10 + 1e-7 (and the same at +10), z = 3, all read the deck height 5.00 with no water. The corner (−10 + 1e-7, 3 − 1e-7) also reads 5.00, not water.
  - With whole-stud feet at (−6, 3) (gap>jump, samples on the hull edge), the chevron over the edge sits on the deck in both poses: buried 0.
- #25 [LOW] GuideRules / GuideView — held target ladder. VERIFIED:
  - The 5 ladder rows pass in the GuideRules check.
  - GuideView's only diff is the nearLadder line (1 hunk). It compiles with loadstring plus 12 extra top-level locals, and plus 13. Plus 14 fails ("Out of local registers"), so the count is exactly 187.
- #27 [LOW] Balance — 4/2.5/1 chevron. VERIFIED:
  - Validate on patched Balance clones gives exactly one line for each case:
    - SwimObstacleNames {1} → "SwimObstacleNames[1] is not a string";
    - RowNarrowStuds 1.75 → "RowNarrowStuds is off the 0.5 grid";
    - WidthStuds 3 → "WidthStuds - 2 x RowNarrowStuds < 0.5".
  - Also: SwimObstacleNames {} gives 0 lines, and a missing SwimObstacleNames gives 1 line.
  - Built rows measure Base 4.00, Mid 2.50 and Tip 1.00 wide in Edit and in play.

EDIT EXERCISE (the round-1 harness with a level and a rotated Sloop clone; top-down test camera, reduced motion):
- Every ship run reads buried 0 in both poses, with the same routes and lengths as cycle 7:
  - board `Feet>RampFoot>RampTop>HelmPedestal` 19;
  - ramp 9;
  - bow 46.3;
  - exit>capstan 40.2;
  - walk>helm 32.6;
  - exit>jump 39.3;
  - gap>jump `Feet>JumpPort` 10;
  - swim `Feet>HullA>LadderPort` 54.8.
- Treads: board reads local y 5.35 / 6.35 / 8.35 (deck, tread, quarterdeck), exactly cycle 7's reading. The three tread heights 6.35 / 7.35 / 8.35 all appear: exit>jump 7.35@z13.7, exit>capstan 6.35@12.8 and 8.35@16.3.
- gap>jump reads floating=1. That is its water chevron outboard of the hull edge (local y 0.55 = sea + 0.3 + 0.25) over hull geometry, which the snippet notes as expected.
- World frame (Edit): spawn `Feet>Gangplank` count 7, parts 24, drawn 7, buried 0.

VERIFICATION:
- [x] Every script read back after writing; line counts match (327, 553, 887, 1658, 1548); --!strict on line 1
  - Each write was hash-gated (pre and post djb2 and bytes), and every hunk was asserted present and unique.
  - Each was compile-checked with loadstring before the write.
  - script_read of the tails (the last 10 lines) and of the changed regions matches.
- [x] Remote cross-reference: no remote touched; scratch remote-audit 0 (handlers 2, callers 2) (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (none touched)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3); no handler added or changed
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); none touched; SCHEMA_VERSION = N/A
- [x] No magic numbers outside Balance: new tunables are Balance rows; CELL_EDGE_SLACK_STUDS is a named float tolerance, as the architecture specifies. No loadstring in game code (E3); no permission flag set to false (E2)
- [x] Instances proved with search_game_tree / inspect_instance: no persistent instance; every temporary test instance confirmed destroyed; Workspace 156 Map BaseParts + Terrain; AgentHelpers absent, as found
- [x] get_console_output clean in Edit and in play; LogService in play shows 0 client and 0 server warnings or errors
- [x] The GuideRules check and the GuideTrailRules check both return `0 failed` with the cycle-8 rows; both validate() lists are empty
- [x] The 15 untouched scripts are unchanged by djb2/bytes/lines:
  - Content 1867563909, ShipMath 1792200756, VoxelParts 3777051255;
  - Main 3163133240, BoardingService 942229552, CourseService 1909831970, HelmService 1652539488, RateLimiter 2139290368, ShipController 2830935710, ShipRegistry 1325783432, TutorialService 3358536576;
  - HudController 4103206372, UIAnimations 3772548571, DeckFollow 1453872251, ShipVisuals 197502950.
- [x] Scratch mirror gate (20 files; Studio hashes matched the scratch tree, 0 mismatches): MIRROR GATE PASSED, 0 findings.
  - remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0 dirty.
  - The repo's gamemaster/src-mirror and last-gate.json are untouched; only the five changed files differ from it.
  - Line width: every new line is ≤ 100 columns except Balance:280, the ObstaclePadStuds comment the task quotes verbatim (133 columns, tabs counted as 4). StyLua --check passes, since it never wraps a trailing comment.
- [x] In play at spawn, the Trail snippet reads trail=Shown frame=World route=`Feet>Gangplank` count=7 len=34 parts=24, step=1, cue=World:Gangplank
- [x] In play, the world filter holds Workspace.Ships + 1 character (1 player), with no rebuild on the next tick
- [ ] In play, the step-1 tilt pass line (Idle→Tilting→Tilted within 3 s, pitch 50 ± 1.5, clear ≥ 3)
  Not verified: Studio drew no frames. RenderStepped was 0 in three windows (8 s, 1 s and 1 s) and ViewportSize was 1x1, so the tilt stayed Idle and drawn=0. ISSUES #1. No computer-use was used, as instructed. Play was stopped and get_studio_state shows Edit.

ISSUES:
#1 [MEDIUM]: The in-play step-1 tilt pass line is unverified because Studio rendered no frames
Location: Studio session 0f455378-7797-40b0-8f0a-ac40443baa41 (HOLD FAST), Client datamodel in play
Expected: RenderStepped > 0, then GuideTrailTilt Idle → Tilting → Tilted within 3 s, pitch 50 ± 1.5, GuideTrailClear ≥ 3.
Actual:
- RenderStepped was 0 per second across all three windows, and Camera.ViewportSize was 1x1: the window is covered or minimised (Build Order step 0 was not met).
- GuideLayer read Tilt=Idle, Trail=Shown, parts=24, drawn=0.
- 0 warnings.
- The tilt code is byte-identical to fix3's, which was verified in play in round 2. Cycle 8 changes only the chevron size and the rules under it.
Impact: none on players. Only the render-dependent line is unproven this round.
Fix: Game Master:
- Front the HOLD FAST Studio window, confirm the Render snippet reads > 0, and re-run the spawn check. Alternatively, hand it to roblox-playtester or computer-player, who run it in their pass lines anyway.
- Watcher (Client, run right after start_stop_play): C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\23e9367c-4995-436e-9371-0fac0dbbbc4c\scratchpad\c8\tiltwatch.luau

#2 [LOW]: On short layers, a target below the screen docks at the bottom centre (as designed; for the ui-designer's look)
Location: ReplicatedStorage.Shared.GuideRules edgePlacement, layers of 133-194 px (half height > 0.103)
Expected: per the architecture, "If there is no crossing, the arrow sits at O".
Actual:
- In the sweep, 18587 of 37509 off-screen targets had no crossing and sat at O, pointing at the target. On these layers the track lies above the centre, so O is (0.5, maxY) on the track's bottom edge, and a ray heading downward leaves the track at once. That includes down-left and down-right targets.
- Cycle 6's fallback was (0.5, minY), the top centre, off the ray; 19593 of the same targets landed off their ray under that code.
Impact: none for layers of 194 px or more (every current device); on a tiny layer the arrow sits bottom-centre rather than on a side edge.
Fix: none needed by the scripter. If the ui-designer prefers side docking for down-left and down-right targets on tiny layers, the architect can specify it.

WAITING ON AIDEN:
- None

TOTAL: 5 scripts, 4973 lines
READY FOR REVIEW
