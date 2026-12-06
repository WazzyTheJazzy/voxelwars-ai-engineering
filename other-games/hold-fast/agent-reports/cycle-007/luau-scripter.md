=== SCRIPTER REPORT ===
Cycle: 7
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-007/luau-scripter.md
Architecture: gamemaster/architecture.md (cycle-7 revision; read in full: Cycle 7 385-440, GuideRules 935-1013, GuideView 1015-1121, GuideTrailRules 1123-1175, GuideTrail 1176-1247, Config 1454-1566, voxel exceptions and UI Brief trail rules, Script Modifications cycle 7, Build Order "M1 trail round" + both checks, PLAY-TEST WALKTHROUGH Trail snippet / ride probe / Trail table; patch list reports/cycle-007/roblox-architect.md P1-P41)
Mode: E cross-cutting
Task: TYPE C "Guide trail" for M1: the "Ember Path" client-only voxel chevron ground trail (GuideTrailRules + GuideTrail, GuideView hooks, Balance Guide.Trail, GuideRules key), plus LOW #19 (ATTR/MODE fold, 198 -> 187 locals) and the #19/#20 code-side items.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.GuideTrailRules (ModuleScript, 660 lines, 21365 bytes) — the pure trail rules: newRoute, zone, shipEnd, shipRoute, swimRoute, worldRoute (vias RampFoot/RampTop, GapInner, <Obstacle>A/B, HullA/B, PierEntry), the detour rule, setFeet, pointAt, window, slotU, slots, fade, band, settle, validate. Requires only Config.Balance; no service, instance or clock; allocates only in newRoute (and validate's answer).
- StarterGui.ShipHud.GuideTrail (ModuleScript, 1137 lines, 37811 bytes) — the renderer. start(layer) validates Guide.Trail and watches CurrentCamera (no part); update(...) at GuideView's tick decides the mode, builds the route, the height profile from cached ship-local/world raycasts, and the tick attributes; render(...) in GuideView's Camera+1 step places up to 8 chevrons with one BulkMoveTo from this frame's HullRoot.CFrame and returns onScreen; hide(); destroy(). Pool = Folder "GuideTrail" under the local Camera, 24 Neon Parts Chevron01Base..Chevron08Tip, made at the first Shown tick, destroyed on Off.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 251 -> 300 lines, 8927 -> 11926 bytes) — added the frozen `Guide.Trail` sub-table with the 39 Config rows at their defaults, each commented (Guide now has 47 keys). Every existing row unchanged; deepFreeze covers the new table and ObstacleNames. [surgical, multi_edit 1 edit]
- ReplicatedStorage.Shared.GuideRules (ModuleScript, 523 -> 530 lines, 17542 -> 18225 bytes) — "Trail" joins REQUIRED_GUIDE_KEYS (47); #20 code-side: rudderCoach's comment states the exact-5° boundary as built, edgePlacement's comment states the as-built notch rule. resolve, rudderCoach, edgePlacement and isOnScreen are byte-identical. [rewrite: one hash-gated whole-Source write from 3 plain-find hunks, compile-checked]
- StarterGui.ShipHud.GuideView (ModuleScript, 1446 -> 1552 lines, 45999 -> 50569 bytes) — changes:
  - #19: the 8 ATTR_* constants fold into the cycle-6 reviewer's frozen `ATTR` block and the 6 MODE_* into a frozen `MODE` (plus `Trail = "Trail"`); pure renames at all 23 use sites (11 ATTR, 12 MODE). 198 -> 187 top-level locals.
  - `type TrailView` and the one new top-level local `_trail = { view, onScreen }`.
  - start: while `Balance.Guide.Trail.Enabled` (read guarded), finds ShipHud.GuideTrail, requires it in pcall and calls its start(ui.layer) in pcall; missing / throw / false warns once ("trail") and the guide runs as cycle 6.
  - applyCue: after updateWorldTarget, for every cue kind, `pcall(view.update, cue, _snapshot, _ship, _hullRoot, _root, _worldKind, _worldLocal, _worldPart, _shipLocals)`.
  - render: World branch calls `pcall(view.render, now, camera, _reducedMotion, _layer)` before the marker; `_trail.onScreen` = its answer.
  - placeWorldCue: after the helm check, `not behind and _trail.onScreen` -> MODE.Trail (marker and edge arrow hidden by renderWorld); a target behind keeps the edge dock.
  - Either call's first error: warn once, `_trail.view = nil`, `onScreen = false`, `pcall(view.destroy)`.
  - Comments: header (cycle 7 + the local-ceiling rule), showCue's mode list, and #20's `_edgeHalfHeight` Offset term in readLayerGeometry's comment.
  [rewrite: one hash-gated whole-Source write from 10 plain-find hunks + 14 counted replace-all renames, compile-checked; then 1 one-line multi_edit (showCue comment)]

REMOTES:
- No remote was added, removed or changed; no server script touched. The 3 existing RemoteEvents, for the cross-reference:
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.HelmService
- Ship_ReturnRequest (RemoteEvent, client->server, payload: none) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.BoardingService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: number?) fired by ShipRegistry, BoardingService, HelmService, CourseService, TutorialService; handled by StarterGui.ShipHud.HudController

INTERFACE CONTRACT:
- Attributes (client-local on PlayerGui.ShipHud.GuideLayer, never replicated; one writer each):
  - set by GuideTrail, read by the play-test Trail snippet / ride probe only: GuideTrail (string "Shown" | "Hidden" | "Off"), GuideTrailFrame (string "World" | "Ship" | ""), GuideTrailRoute (string, names joined by ">", or "NoShape" / "TooFar" / ""), GuideTrailPolyline (string "x,z;x,z", vias + end in the route frame, 1 dp; absent without a route), GuideTrailCount (number, slots at phase 0), GuideTrailLength (number, 1 dp; absent without a route), GuideTrailStart / GuideTrailEnd (Vector3 world; at Guide.AttributeHz and at once on a route change), GuideTrailEndLocal (Vector3 HullRoot-local, Ship frame only), GuideTrailDrawn (number, render), GuideTrailOnScreen (boolean, render), GuideTrailPhase (number, 2 dp, render at AttributeHz).
  - set by GuideView: GuideMode gains "Trail". All other Guide* attributes unchanged.
- Functions: GuideTrail.start(layer: Frame): boolean; update(cue, snapshot, ship, hullRoot, root, worldKind, worldLocal, worldPart, shipLocals); render(now, camera, reducedMotion, layer): boolean; hide(); destroy(). GuideTrailRules.newRoute(), zone(shape, x, z), shipEnd(shape, target, localPoint), shipRoute(out, shape, fx, fz, ex, ez, jumpSide?, endName), swimRoute(out, shape, fx, fz, ex, ez, endName), worldRoute(out, fx, fz, ex, ez, endName), setFeet(out, x, z), pointAt(route, u), window(length), slotU(k, phase), slots(uMin, uMax, phase), fade(u, uMin, uMax), band(u, uMin, uMax), settle(previous, raw), validate(). Route = { count, x, z, name, seg, length }.
- Config keys: Balance.Guide.Trail.Enabled = true, Chevrons = 8, WidthStuds = 3, RowStuds = 1, ThickStuds = 0.5, PitchStuds = 3.5, StartGapStuds = 3, EndGapStuds = 1.5, ShowStuds = 24, MaxRouteStuds = 200, MarchSeconds = 0.9, FadeStuds = 1.5, FadeSteps = 3, ColorSteps = 6, LiftStuds = 0.1, WaterLiftStuds = 0.3, StepMaxStuds = 1.5, ProfileStepStuds = 1, ProfileMarginStuds = 4, ShipCellStuds = 1, WorldCellStuds = 0.5, ShipRayTopY = 14, ShipRayLengthStuds = 20, WorldRayTopY = 30, WorldRayLengthStuds = 90, ObstacleNames = {"MainMast", "Capstan", "HelmPedestal"}, ObstaclePadStuds = 2, HullSwimPadStuds = 3, RampFootStuds = 1.5, RampTopStuds = 2, StandBackStuds = 2, GapInsetStuds = 3, LadderOutStuds = 2, ViaReachStuds = 1.5, PierEntry = (0, 0, 246), PierHalfWidthStuds = 12, PierShoreZ = 244, OnScreenMinChevrons = 2, MaxVertices = 10. New reads of existing rows: Guide.AttributeHz, World.SeaLevelY. Colours are GuideTrail art constants (ShipVisuals precedent): TRAIL_NEAR_COLOR FF3B6B, TRAIL_MID_COLOR FF7A2F, TRAIL_FAR_COLOR FFD24A; 6-band palette built once (NEAR->MID over the first half, MID->FAR over the second).
- Authority: none moves. The trail is presentation only; it fires nothing, writes no server-visible property, and the server is unchanged.

INSTANCES CREATED:
- None in the place. The trail's Folder + 24 Parts exist only at runtime on the owning client under workspace.CurrentCamera. Temporary Edit-mode test instances (clone module trees, a TrailTestCharacter, two TrailTestShip Sloop clones) were created and destroyed in the same chunks; afterwards Workspace.Map holds 156 BaseParts (+ Terrain), Workspace.CurrentCamera has no children, no TrailTest* instance remains.

ASSETS USED:
- None (no Beam, Decal, Texture, MeshPart, wedge or rbxassetid in either new module; script_grep "rbxassetid": no matches).

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A (mode E). The #19 and #20 evidence is under VERIFICATION.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Every write was gated on the djb2 of a prepared, lint-clean file (refused otherwise) and compile-checked (loadstring) before assignment; read-back hash/bytes/lines equal: Balance 2952691015/11926/300, GuideRules 2142716345/18225/530, GuideTrailRules 642672398/21365/660, GuideTrail 3609523826/37811/1137, GuideView 160380790/50569/1552.
  - script_read of the last 20 lines of all five changed scripts shows the expected tails (`return deepFreeze(Balance)`, `return table.freeze(GuideRules)`, `... GuideTrailRules)`, GuideTrail.start + `return table.freeze(GuideTrail)`, GuideView.start + `return table.freeze(GuideView)`).
  - Whole place: 20 scripts (18 -> 20); all 20 compile and have `--!strict` on line 1; all 20 Studio sources are byte-identical (djb2 + bytes) to the prepared tree, and the 15 untouched ones (HudController 4103206372, UIAnimations 3772548571, every server script, ShipVisuals, DeckFollow, Content, ShipMath, VoxelParts) equal the committed cycle-6 mirror.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1) — unchanged: 2 client fires (HudController) match the 2 OnServerEvent handlers; 0 remotes added.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3) — no handler touched.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore in M1)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2) — every tunable is a Guide.Trail row; module constants are named structural facts (ROWS 3, MID_ROW 2, CHEVRON_HALF_ROWS 1.5, cell-key packing, TOUCH_STUDS, SHAPE_SLACK_STUDS) or art constants; script_grep "loadstring", "TODO", "[^%.:%w]wait%(": no matches in place code.
- [x] Instances proved with search_game_tree / inspect_instance — search_game_tree "GuideTrail": StarterGui.ShipHud.GuideTrail (ModuleScript) and ReplicatedStorage.Shared.GuideTrailRules (ModuleScript), nothing else in the place.
- [x] get_console_output clean (or: 2 lines, listed under ISSUES) — neither comes from place code (ISSUES #1).
- [x] GuideTrailRules check (Build Order, the architecture's chunk verbatim, run in Edit against unparented clones Shared/{Config/{Balance,Content},GuideTrailRules}): `0 failed` — 11 routes (board 19, ramp 9, bow 46.3, exit>capstan 40.2, walk>helm 32.6, exit>jump 39.3, gap>jump 10, swim 54.8, spawn 34, hut 121.8, plus shipEnd and pointAt), window34/window19, march, arrived, settle, band/fade, zone, validate. Re-run after the final write: `0 failed`. My extra float-noise cases (1e-7 offsets on the swim, capstan and board routes) also pass.
- [x] GuideRules check (the architecture's chunk verbatim, against clones): `0 failed` (32 resolve, 16 coach, 10 edge cases). GuideRules.validate() = [] and GuideTrailRules.validate() = []. Balance.Guide has 47 keys, Trail 39 keys at the Config defaults; Guide, Trail and ObstacleNames are frozen.
- [x] validate() negative cases (clone Balance patched): no Trail table -> both validates name "Balance.Guide.Trail is missing" (no throw); MaxVertices missing, WidthStuds 3.25, PitchStuds 3, Chevrons 6, empty ObstacleNames -> one line each; Enabled = false still validates (GuideView simply loads no trail).
- [x] GuideView ceiling (#19): its Source with 12 extra top-level locals inserted after line 1 compiles; +13 compiles; +14 fails "Out of local registers ... exceeded limit 200" -> 187 of 200 top-level locals, as specified.
- [x] Edit exercise of GuideTrail against clones (update + render called directly, reduced motion; ships are temporary Sloop clones, one level and one at yaw 117° / pitch 1° / roll -0.8°; results identical in both poses):
  - spawn (0, 8, 232) -> Gangplank: trail=Shown frame=World route Feet>Gangplank count 7 len 34 end (-11.50, 5.00, 200.00) endLocal nil; parts=24, drawn 7, buried 0, floating 0 (every gap 0.10); with the march running (phase 0.36) drawn 6.
  - hut (-60, 8, 290): route Feet>PierEntry>Gangplank len 121.8; the hut counter (8) and HutColliderSouth (15) rises are rejected by settle; buried 0, floating 0.
  - aboard: board Feet>RampFoot>RampTop>HelmPedestal count 5 len 19 endLocal (0, 8, 24), chevrons hop the treads (local y 5.35 / 6.35 / 8.35 on deck / tread / quarterdeck); exit>capstan Feet>HelmPedestalB>RampTop>RampFoot>MainMastA>MainMastB>Capstan len 40.2 endLocal (0, 5, -8); walk>helm, bow, exit>jump (endLocal (16, ~0, 3), world end y 0.00), gap>jump Feet>JumpPort, swim Feet>HullA>LadderPort len 55 endLocal (-13, ~0, 0) with chevrons at sea level + 0.3; buried 0 in every case; upDev 0.
  - ride (render only, no tick): after moving the ship 12 studs forward with a new roll, every drawn chevron keeps its HullRoot-local CFrame (max deviation 0.00003 level, 0.00006 rotated).
  - Button cue -> Hidden, drawn 0; at the helm (Gate cue) -> Hidden; BoardPoint from off the ship -> Hidden; Off -> trail=Off and no GuideTrail folder under the camera. No "BulkMoveTo failed" warning: BulkMoveTo moved Camera children in Edit.
- [x] Scratch Foreman pre-check: `foreman.mjs mirror-gate <scratch copy>` on the prepared 20-file tree (byte-identical to Studio) -> MIRROR GATE PASSED: remote-audit 0 (handlers 2, callers 2), exploit-lint 0, content-lint 0, selene 0, stylua 0; blocking 0. It wrote only under my scratchpad; gamemaster/src-mirror and reports/last-gate.json were not touched. The official mirror + gate is the Game Master's.
- [x] Per-frame path (GuideTrail.render -> placeChevrons / countOnScreen): at most 8 chevrons, one BulkMoveTo of the preallocated 24-entry arrays (skipped when phase, feet and HullRoot CFrame are unchanged), at most 8 WorldToScreenPoint projections, no raycast, no FindFirstChild/GetTagged, no Instance, table or string creation (CFrame/Vector3 values only, as the spec's placement requires); Color and Transparency written only on change; body inside debug.profilebegin("HoldFastGuideTrail"). Raycasts, FindFirstChild and string building happen only at the tick, on new cells, or on a route change.
- [x] Studio left in Edit, no play session; nothing saved or published (the MCP has no such tool; Team Create saves edits itself). No AgentHelpers in ServerStorage.
- [ ] Strict type analysis
  No Luau analyzer is reachable (no luau-analyze binary; Studio Script Analysis is not exposed through the MCP). Types were checked by hand; GuideTrail's module crosses into GuideView as `any` from a dynamic require, typed there by `TrailView`.
- [ ] Runtime behaviour in a play session
  Scripts do not run in Edit, so these were not exercised live: GuideView's trail load and the two pcall hooks, GuideMode Trail vs Edge, the march at 60 fps, the pool under a real player camera, GuideTrailDrawn/OnScreen/Phase from the render step, the ride on a physics-driven deck. They are for roblox-playtester (Test 8: no GuideView or GuideTrail warning at boot) and computer-player (Trail snippet at every World read, the step-6 ride probe, captures).

ISSUES:
#1 [LOW]: Output log holds two lines that are not from place code
Location: Studio Output (get_console_output)
Expected: no line from this cycle.   Actual: (a) "[AgentControl] teleport Partydude896 -> ..." is left over from an earlier play-test session; (b) "GuideTrail:58: attempt to index nil with 'FindFirstChild'" came from my first Edit test harness, which required a test clone of GuideTrail whose `ReplicatedStorage` line was swapped for `script.Parent` while the clone was unparented. The real module was never involved (it uses game:GetService), and the corrected harness ran clean.
Impact: none for players; a reader of the log could mistake (b) for a GuideTrail bug.
Fix: Game Master — ignore both lines; the playtester's Test 8 boot check is the real signal.

#2 [LOW]: Documented departures from the letter of the spec (supersets, defaults unaffected)
Location: ReplicatedStorage.Shared.GuideTrailRules; StarterGui.ShipHud.GuideTrail
Expected: the spec's rules as written.   Actual:
- (a) The open-box test treats a segment within TOUCH_STUDS (0.001) of a face as touching. Found by the rotated-ship exercise: HullRoot-space reads carry ~1e-7 noise, and the swim leg along the inflated hull face (x = -13) was read as "inside", so the route went round the far end (Feet>HullA>HullB>LadderPort, 124.8) instead of Feet>HullA>LadderPort (54.8). With the slack both poses give 54.8 and the table check is unchanged.
- (b) The drop-vias-near-the-feet step (ViaReachStuds) also runs in swimRoute and worldRoute, not only shipRoute (a PierEntry or hull corner under the feet no longer makes a stub first segment).
- (c) Level vias also cover Main->Ramp (RampFoot) and Upper->Ramp (RampTop); no current target stands on the ramp.
- (d) validate() adds: positive values for divisors/counts/sizes, whole numbers for Chevrons/FadeSteps/ColorSteps/OnScreenMinChevrons/MaxVertices, and MaxVertices >= 5.
- (e) Route carries a `seg` array (per-segment lengths) so pointAt and setFeet do no allocation and no repeated square roots.
- (f) GuideTrail rejects a shape whose ramp, quarterdeck or obstacle boxes fall outside the hull box (a half-streamed ship) as NoShape, retried next tick.
- (g) BulkMoveTo runs in pcall; on an error it warns once and places the parts one by one (the spec's named fallback).
- (h) GuideTrailStart/End/EndLocal are written at once when the route changes, then at Guide.AttributeHz.
- (i) With no route: GuideTrailRoute is "" (or NoShape / TooFar), GuideTrailCount 0, and Polyline, Length (kept for TooFar), Start, End, EndLocal are removed.
Impact: none at the defaults; (a) fixes a real misroute.
Fix: architect — adopt (a)-(i) into the GuideTrailRules/GuideTrail spec wording, or name any to revert.

#3 [LOW]: Height samples that land exactly on a 1-stud cell edge can go either way
Location: StarterGui.ShipHud.GuideTrail sampleHeight / surfaceAt
Expected: a chevron straddling the deck edge sits on the deck (overhang) until clear.   Actual: when the feet sit at an exact whole-stud offset, a sample falls exactly on the hull edge and float noise picks the deck or the water cell. In the rotated exercise one chevron over the gap sat on the water with half its back row inside the hull wall (hidden); the level pose put it on the deck. Also seen: a window-end fade flipping at exact values (drawn 4 vs 3 at BoardPoint).
Impact: visual only and rare (live feet are never at exact offsets); the hidden half is inside the hull. The Trail snippet's `buried` check reads the Mid row only, which stayed clear.
Fix: none now; roblox-playtester / computer-player — report it if a capture shows it.

#4 [LOW]: Other players' characters are not in the world-ray exclude list
Location: StarterGui.ShipHud.GuideTrail refreshWorldFilter / castWorldCell
Expected (spec): world rays exclude {your character, Workspace.Ships}.   Actual: as specified. A world cell first sampled under another player caches that player's head height for the session; settle() rejects it along the route, but the unsettled end sample (GuideTrailEnd y) could read it if someone stands on your gangplank at that moment.
Impact: at worst a wrong GuideTrailEnd y in a debug read; chevrons are unaffected.
Fix: architect — decide in a later cycle whether world rays should skip all characters (a PlayerAdded-maintained list).

WAITING ON AIDEN:
- None

TOTAL: 20 scripts, 8332 lines
READY FOR REVIEW
