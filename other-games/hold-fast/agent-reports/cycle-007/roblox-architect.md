=== CYCLE 7 PATCHES ===
### P1 — header: echo cycle 7
<<<<<<< FIND
Cycle: 6 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-006/roblox-architect.md
=======
Cycle: 7 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-007/roblox-architect.md
>>>>>>> REPLACE
### P2 — header: task
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE C "M1 polish": the steering chunk's close-gate rule and the coach (computer-player cycle-5 issue #1), and bugs #7, #8, #15 and #18, as patches to the cycle-5 document.
=======
Architecture: gamemaster/architecture.md | Task: TYPE C "Guide trail" for M1: make the tutorial guide as visible as Aiden's reference image (reports/cycle-007/aiden-reference-trail.png) with an on-the-ground arrow trail from the player to the current world target. It is decided from three explored designs and two judgings, folds in LOW #19 and #20, and comes as patches to the cycle-6 document.
>>>>>>> REPLACE
### P3 — header: feature
<<<<<<< FIND
Feature: M1 polish. A close-gate steering rule for the chunk and the coach, the step-done pulse and toast slide, button feedback numbers taken from Balance, the helm-exit hand-back warning, and an edge track sized to the arrow. 0 parts, 0 remotes, 0 new scripts.
=======
Feature: Guide trail. A voxel ground trail of marching Neon chevrons from your feet to the current world target, pink-red to yellow, that rides the ship. The edge arrow yields to it. Bugs #19 and #20 are folded in. 0 place parts (24 client-only runtime parts), 0 remotes, 2 new ModuleScripts.
>>>>>>> REPLACE
### P4 — header: originality carried
<<<<<<< FIND
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycles 4-6 change no loop, metadata or place structure
=======
Originality source: carried from cycle 3 (online: roblox.com games API 2026-09-24, plus rows from cycle 2); cycles 4-7 change no loop, metadata or place structure
>>>>>>> REPLACE
### P5 — header: budget
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 6 adds 0)
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 156 in Workspace plus the 158-part Sloop template in ServerStorage; cycle 7 adds 0 place parts, and the guide trail's 24 are client-only runtime parts)
>>>>>>> REPLACE
### P6 — place state
<<<<<<< FIND
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done. Cycle 5 adds 2 ModuleScripts (GuideRules, GuideView) and 0 parts (Build Order, "M1 guide round"). Cycle 6 adds no script and no part (18 scripts; Build Order, "M1 polish round").
=======
- **Place state (cycle 4).** M1 is built in the HOLD FAST place (placeId 111785691949117): 156 BaseParts under `Workspace.Map`, the 158-part Sloop in `ServerStorage.ShipTemplates`, and 16 scripts (mirror: `gamemaster/src-mirror/`). Build Order step 0 is done. Cycle 5 adds 2 ModuleScripts (GuideRules, GuideView) and 0 parts (Build Order, "M1 guide round"). Cycle 6 adds no script and no part (18 scripts; Build Order, "M1 polish round"). Cycle 7 adds 2 ModuleScripts (GuideTrailRules, GuideTrail) and 0 place parts (20 scripts; Build Order, "M1 trail round").
>>>>>>> REPLACE
### P7 — cycle-5 decision superseded
<<<<<<< FIND
- World beacons and deck chevron trails: they need runtime client parts and a new voxel exception, and they show a world arrow while the player should be pressing a button.
=======
- World beacons and deck chevron trails: they need runtime client parts and a new voxel exception, and they show a world arrow while the player should be pressing a button. **Superseded for trails in cycle 7** (Aiden, 2026-09-26): the trail's runtime parts are a named exception, and the trail never shows with a Button cue. Beacons stay out.
>>>>>>> REPLACE
### P8 — Cycle 7 changelog
<<<<<<< FIND
## Originality Check
=======
## Cycle 7 (M1 guide trail, TYPE C-SYSTEMIC)
Aiden played cycle 6 and wrote: "Arrows are a good start and they tell the user what they need. However, it doesn't look very visible." His reference image (`gamemaster/reports/cycle-007/aiden-reference-trail.png`) shows a bright trail of flat chevrons on the floor, from the player's feet to the target. They are evenly spaced, all point at the target, and run pink-red at the player to orange-yellow at the far end. He likes the rudder hints, the panel pulse and the toast slide, so none of them changes. This revision adds a ground trail to the "go here" cue and folds in LOW #19 and #20.
- 0 place parts, 0 remotes, 0 replicated attributes, no server script. Scripts go from 18 to 20 (GuideTrailRules, GuideTrail).
- **What the player sees ("Ember Path").**
  - Up to 7 glowing voxel chevrons lie flat on the pier, the plank, the deck, the ramp treads or the water. They start 3 studs ahead of the feet and run toward the target in a 24-stud window.
  - Each chevron is a stepped ▲ of 3 Neon boxes: rows 3, 2 and 1 wide, each 1 deep and 0.5 thick. That makes 3x3 studs on the 0.5-stud prop grid. Chevrons sit 3.5 studs apart.
  - The colour steps per chevron: pink-red #FF3B6B at the feet, orange #FF7A2F, then yellow #FFD24A toward the target.
  - They march toward the target one spacing per 0.9 s, the ▼ hop's rhythm, with quantised fades at both ends. Reduced motion stops the march and leaves a painted path.
  - The ▼ TargetMarker still marks the destination. The last chevron's tip reaches the stand point under it.
- **When it draws.** Only with a standing or swimming World cue:
  - Gangplank, on the pier or the beach;
  - HelmPedestal, Capstan, BoardPoint and JumpPort/JumpStarboard, aboard;
  - LadderPort/LadderStarboard, in the water.
  - It never draws with a Button cue, a Wait, at the helm (the rudder coach, compass and gate ▼ are unchanged) or Off. A Button cue hides it in the same applyCue, so one cue at a time still holds.
- **The edge arrow yields** (new GuideMode `Trail`) only while the target is ahead of the camera and at least 2 chevrons project on screen.
  - A target behind the camera keeps the cycle-6 edge dock while the trail draws at the feet. Boarding faces the bow, so this is the normal case in step 2.
  - First person, a camera turned to the sky, or no chevron on screen keeps the cycle-6 edge arrow.
- **Rides the ship.** Aboard, and while swimming to a ladder, the route and the chevrons live in HullRoot space. The guide's Camera+1 render step places them from that frame's HullRoot.CFrame with one BulkMoveTo, so they sit on the sailing deck and roll with it.
- **Routes** (GuideTrailRules, pure):
  - the feet;
  - RampFoot and RampTop when the deck level changes;
  - GapInner for the jump;
  - corner vias around the mast, the capstan and the helm pedestal;
  - a hull corner for swimmers;
  - PierEntry from the beach.
  - Ship vias come from the ship's own parts, read once per ship. Nothing is copied from Sloop.json.
- **Heights.** At the guide tick, heights are sampled every stud along the route from cached raycasts: ship-local rays on your ship, world rays elsewhere.
  - A rise above 1.5 studs is an obstacle and keeps the previous height.
  - Each chevron sits on the highest sample under it. So it hops up each tread, and leaves a deck edge only once it is clear.
- **Cost.**
  - 24 client-only Neon parts under the local Camera, with CanCollide, CanQuery and CanTouch false. They are made at the first trail and destroyed when the guide goes Off.
  - Per frame: at most 8 chevrons, one BulkMoveTo and at most 8 projections, with no raycast and no allocation.
  - A still player on a moored ship costs nothing.
- **Testability.**
  - Tick attributes on GuideLayer: GuideTrail, GuideTrailFrame, GuideTrailRoute, GuideTrailPolyline, GuideTrailCount, GuideTrailLength, GuideTrailStart, GuideTrailEnd and GuideTrailEndLocal.
  - Render attributes: GuideTrailDrawn, GuideTrailOnScreen and GuideTrailPhase.
  - Also: a Trail snippet, a ride probe on the moving deck, a pure table check, and screen captures beside Aiden's reference.
- **Art.** One named voxel exception (runtime client Neon boxes). No Beam, Decal, Texture, MeshPart, wedge or import is used. The cycle-3 "nothing imported" art path stands, and nothing needs an Aiden gate.
- **Kill switch.** Any of these gives exactly the cycle-6 guide: `Balance.Guide.Trail.Enabled = false`, a missing module, or the first trail error (caught and warned once).
- **Bugs folded in.**
  - #19: GuideView's 8 ATTR_* and 6 MODE_* constants fold into frozen `ATTR` and `MODE` tables. ATTR uses the cycle-6 reviewer's block. That leaves 187 of 200 top-level locals, and the GuideView spec records the ceiling.
  - #20: the rudderCoach 5° note, the `_edgeHalfHeight` Offset term and the edge track's notch rule now match the as-built code.
- **Decided against.**
  - **Untextured Beam triangles**, the look closest to the reference.
    - Beam is excluded by name, and its flat-plane axis and its sorting against water are unproven.
    - Building it before Aiden says yes would reverse the order of his approval.
    - GuideTrailRules does not depend on the renderer, so a Beam renderer can replace GuideTrail's drawing if he asks after seeing the captures.
  - **A textured Beam:** it needs an image import, which reverses the 2026-09-24 art-path decision.
  - **A sea trail at the helm:** the hull and sails hide the water ahead, it would blink with the 0.8 s coach hints, and Aiden already likes the rudder hints.
  - **Weaker construction choices:**
    - hand-typed via vectors;
    - sparse tick raycasts or linear slopes, which both bury the ramp trail;
    - slots counted from the feet, which make the whole trail slide as you walk;
    - Parent toggling, which churns instances;
    - hiding the edge arrow for a target behind the camera.
- Supersedes the cycle-5 "Decided against: deck chevron trails" (see there).

## Originality Check
>>>>>>> REPLACE
### P9 — service tree: GuideTrailRules
<<<<<<< FIND
    GuideRules              (ModuleScript) [M1]  pure tutorial-guide rules: snapshot -> cue, edge placement, rudder coach (cycle 5)
=======
    GuideRules              (ModuleScript) [M1]  pure tutorial-guide rules: snapshot -> cue, edge placement, rudder coach (cycle 5)
    GuideTrailRules         (ModuleScript) [M1]  pure ground-trail rules: routes, vias, window, march, fades, obstacle rule (cycle 7)
>>>>>>> REPLACE
### P10 — service tree: GuideTrail
<<<<<<< FIND
    GuideView               (ModuleScript) [M1]  the tutorial guide's client half; required only by HudController (cycle 5)
=======
    GuideView               (ModuleScript) [M1]  the tutorial guide's client half; required only by HudController (cycle 5)
    GuideTrail              (ModuleScript) [M1]  the ground trail: pooled Neon chevrons under the local Camera; required only by GuideView (cycle 7)
>>>>>>> REPLACE
### P11 — GuideRules required keys
<<<<<<< FIND
  - each missing Balance.Guide key (`REQUIRED_GUIDE_KEYS`: all 46 Guide rows of Config, including `OverboardLatchSeconds`, `EdgeKeepOutTopY` and `EdgeKeepOutBottomY`);
=======
  - each missing Balance.Guide key (`REQUIRED_GUIDE_KEYS`: all 47 Guide rows of Config, including `OverboardLatchSeconds`, `EdgeKeepOutTopY`, `EdgeKeepOutBottomY` and, from cycle 7, the `Trail` sub-table, whose own keys GuideTrailRules.validate checks);
>>>>>>> REPLACE
### P12 — #20 (a): coach 5° note
<<<<<<< FIND
  - Rules 1 and 4 stay exclusive (turn past 20, centre inside 5). The chunk centres at a ≤ 5, so the two differ only at exactly 5°, which is harmless.
=======
  - Rules 1 and 4 stay exclusive: turn past 20, centre inside 5. The chunk centres at a ≤ 5, so the two differ only at exactly 5°. There the chunk centres, while the coach shows nothing, or (rule 3, at ±1 toward a gate inside the ±1 circle) the same turn again. NextGateRelDeg is an unrounded float, so this never matters in play.
>>>>>>> REPLACE
### P13 — #20 (b): notch rule as built
<<<<<<< FIND
    - So the whole arrow, nudge included, stays in 0.255..0.615: the track is 0.33..0.55 at 0.045, and maxY is 0.5405 at 0.0625 (a 320-px layer).
=======
    - So the whole arrow, nudge included, stays in 0.255..0.615: the track is 0.33..0.55 at 0.045, and maxY is 0.5405 at 0.0625 (a 320-px layer).
    - As built: if the tightened track lies wholly beside the chat notch (EdgeNotchMaxY ≥ maxY), the ray track starts at x = EdgeNotchMaxX. If it lies wholly below the notch (EdgeNotchMaxY ≤ minY), nothing is cut. Both happen only at half heights above about 0.143 (layers under 140 px). The behind dock keeps EdgeMinX.
>>>>>>> REPLACE
### P14 — GuideView: local ceiling (#19) and trail load
<<<<<<< FIND
  - If either is missing, `start` warns once and returns, and `refresh()` stays a no-op. A throw at require is caught by HudController's pcall.
=======
  - If either is missing, `start` warns once and returns, and `refresh()` stays a no-op. A throw at require is caught by HudController's pcall.
- **Local ceiling (bug #19, recorded in cycle 7).** The main chunk sits near Luau's limit of 200 top-level locals: 198 in cycle 6, where +3 failed to compile.
  - Cycle 7 folds the 8 ATTR_* constants (the cycle-6 reviewer's block) and the 6 MODE_* constants into frozen `ATTR` and `MODE` tables. MODE gains `Trail = "Trail"`. It adds one `_trail` table, for 187 in all.
  - New constants go into ATTR, MODE or another frozen table. New state goes into a table or into GuideTrail. New helpers go into GuideTrail or GuideRules. Never add a top-level local without taking one away.
  - The scripter's VERIFICATION compiles the Source with loadstring plus 12 extra top-level locals.
- **Trail load (cycle 7).** Only when `Balance.Guide.Trail.Enabled`:
  - `start` finds `deps.hud:FindFirstChild("GuideTrail")`, requires it in pcall, and calls its `start(ui.layer)` in pcall.
  - A missing module, a throw or a false return warns once ("trail"), and the guide runs as cycle 6.
  - `_trail = { view: GuideTrail?, onScreen: boolean }`.
>>>>>>> REPLACE
### P15 — GuideView: what it writes
<<<<<<< FIND
  - Only GuideLayer and its children: TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer, KeyCap, GuideHalo and HaloStroke, wherever GuidePointer and GuideHalo are parented.
=======
  - Only GuideLayer and its children: TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer, KeyCap, GuideHalo and HaloStroke, wherever GuidePointer and GuideHalo are parented. The ground trail's parts and the GuideTrail* attributes belong to GuideTrail (cycle 7); GuideView only calls it and writes GuideMode.
>>>>>>> REPLACE
### P16 — GuideView: trail calls
<<<<<<< FIND
- **Render.** `RunService:BindToRenderStep("HoldFastGuide", Enum.RenderPriority.Camera.Value + 1, render)`, so the camera and the hull are this frame's. `b = bounce(os.clock(), Guide.BobPeriodSeconds)`, or 0 under reduced motion.
=======
- **Render.** `RunService:BindToRenderStep("HoldFastGuide", Enum.RenderPriority.Camera.Value + 1, render)`, so the camera and the hull are this frame's. `b = bounce(os.clock(), Guide.BobPeriodSeconds)`, or 0 under reduced motion.
  - **Trail (cycle 7).**
    - Every applyCue (the tick and every refresh) calls `view.update(cue, _snapshot, _ship, _hullRoot, _root, _worldKind, _worldLocal, _worldPart, _shipLocals)` in pcall. It runs after updateWorldTarget, for every cue kind.
    - The render step's World branch calls `_trail.onScreen = view.render(now, camera, _reducedMotion, _layer)` in pcall, before the marker.
    - The first error in either call warns once, destroys the pool in pcall, and sets `_trail.view = nil` and `_trail.onScreen = false`. The cycle-6 guide then runs for the rest of the session.
    - Both calls pass existing values only; no table is built.
>>>>>>> REPLACE
### P17 — GuideView: Trail mode
<<<<<<< FIND
    - Off screen or behind, at the helm: mode Hidden.
    - Off screen or behind, standing: mode Edge.
=======
    - Off screen or behind, at the helm: mode Hidden.
    - Off screen but not behind, standing, while `_trail.onScreen` holds (at least Guide.Trail.OnScreenMinChevrons chevrons project on screen this frame): hide the marker and the edge arrow; mode Trail (cycle 7). The chevrons at the feet already show the way.
    - Otherwise, off screen or behind while standing: mode Edge. A target behind the camera keeps the edge dock while the trail draws at the feet.
>>>>>>> REPLACE
### P18 — #20 (c): half height with Offset
<<<<<<< FIND
      - edgePlacement's 6th argument is `_edgeHalfHeight` (cycle 6, bug #18) = max(EdgeArrow.Size.Y.Scale × layer height, `_edgeMinPx`) / (2 × layer height).
=======
      - edgePlacement's 6th argument is `_edgeHalfHeight` (cycle 6, bug #18) = max(EdgeArrow.Size.Y.Scale × layer height + EdgeArrow.Size.Y.Offset, `_edgeMinPx`) / (2 × layer height).
>>>>>>> REPLACE
### P19 — GuideView: GuideMode list
<<<<<<< FIND
  - GuideMode: Off, Wait, OnTarget, Edge, Hidden or Button;
=======
  - GuideMode: Off, Wait, OnTarget, Trail (cycle 7), Edge, Hidden or Button. The GuideTrail* attributes belong to GuideTrail (see there);
>>>>>>> REPLACE
### P20 — Scripts Detail: the two new modules
<<<<<<< FIND
**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
=======
**GuideTrailRules (ModuleScript) — ReplicatedStorage.Shared.GuideTrailRules [M1, cycle 7]**
- **Purpose.** The pure rules of the ground trail: routes, vias, the window, the march, fades, colour bands and the obstacle rule.
  - It requires only Balance (`Guide.Trail`). It touches no service, instance or clock, and allocates only in `newRoute`, so the playtester table-tests it in Edit (Build Order, "GuideTrailRules check").
  - Mirror: `gamemaster/src-mirror/ReplicatedStorage/Shared/GuideTrailRules.luau`.
- **Types.**
  - `Box = { minX, maxX, minZ, maxZ: number }`: XZ bounds, HullRoot-local for ship shapes.
  - `Shape = { deckHalfX: number, hull: Box, ramp: Box, quarterMinZ: number, obstacles: { [string]: Box } }`.
  - `Route = { count: number, x: { number }, z: { number }, name: { string }, length: number }`, with capacity Trail.MaxVertices. Vertex 1 is "Feet"; the last vertex is the end, named after the cue target.
- `newRoute(): Route`.
- `zone(shape, x, z): string`: "Upper" when z ≥ quarterMinZ; "Ramp" inside the ramp box; otherwise "Main". A point outboard of the deck counts as Main.
- `shipEnd(shape, target, localPoint): (x, z)`:
  - HelmPedestal → (box centre x, box minZ − StandBackStuds) = (0, 24);
  - Capstan → (centre x, maxZ + StandBackStuds) = (0, −8);
  - LadderPort/LadderStarboard → (localPoint.X + sign(localPoint.X) × LadderOutStuds, localPoint.Z) = (∓13, 0);
  - anything else (BoardPoint, JumpPort/JumpStarboard) → localPoint's XZ.
- `shipRoute(out, shape, fx, fz, ex, ez, jumpSide: number?, endName)`, in this order:
  1. Feet.
  2. Level vias from zone(feet) to zone(end). RampFoot is (ramp centre x, ramp minZ − RampFootStuds) = (0, 10.5), and RampTop is (ramp centre x, quarterMinZ + RampTopStuds) = (0, 20).
     - Main → Upper: RampFoot, then RampTop.
     - Upper → Main: RampTop, then RampFoot.
     - Ramp → Upper: RampTop only.
     - Ramp → Main: RampFoot only.
  3. With jumpSide ±1: GapInner (jumpSide × (deckHalfX − GapInsetStuds), ez) = (±7, 3).
  4. The end.
  5. Detours around each ObstacleNames box inflated by ObstaclePadStuds, in list order, with vias `<Name>A` and `<Name>B`.
  6. Drop any via within ViaReachStuds (flat) of the feet.
  7. Measure.
- `swimRoute(out, shape, fx, fz, ex, ez, endName)`: Feet, the end, then one detour around the hull box inflated by HullSwimPadStuds (vias HullA, HullB).
- `worldRoute(out, fx, fz, ex, ez, endName)`: Feet; PierEntry when the feet are off the pier (|fx − PierEntry.X| > PierHalfWidthStuds, or fz > PierShoreZ); the end.
- **Detour rule** (`detour(out, box, pad, nameA, nameB)`). It applies to each segment A→B that passes through the open inflated box: a slab clip with positive length strictly inside. Touching an edge counts as clear.
  - The travel axis is the segment's larger |delta|.
  - The side is the sign of A minus the box centre on the other axis. When |A − centre| < 0.5, use the sign of B instead; if that is also 0, use +1.
  - Insert the near-face corner of the inflated box on that side, unless A is already at or past the near face. Then, if the leg from that corner (or from A) to B still passes through the box, insert the far-face corner.
  - Each box is detoured at most once per build. A full buffer stops inserting: the trail may then clip a part, but it never errors.
- `setFeet(out, x, z)`: overwrites vertex 1 and re-measures. It is called every frame.
- `pointAt(route, u): (x, z, dx, dz)`: the point u studs before the end along the polyline, and the unit direction of its segment toward the end. u clamps to [0, length], and zero-length segments are skipped.
- `window(length): (uMin, uMax)`: uMax = length − StartGapStuds; uMin = max(EndGapStuds, uMax − ShowStuds).
- `slotU(k, phase)` = EndGapStuds + PitchStuds × (k − phase).
- `slots(uMin, uMax, phase): (kMin, count)`: kMin = ceil((uMin − EndGap) / Pitch + phase); count = min(Chevrons, max(0, floor((uMax − EndGap) / Pitch + phase) − kMin + 1)).
  - The grid is anchored at the route end, so chevrons stay put on the floor while the player walks.
  - Phase, in [0, 1), marches them toward the end. When it wraps, the same set of positions maps onto itself.
- `fade(u, uMin, uMax)`: with d = min(u − uMin, uMax − u), level = clamp(ceil(FadeSteps × (1 − d / FadeStuds)), 0, FadeSteps). It returns level / FadeSteps, the transparency.
- `band(u, uMin, uMax)`: clamp(floor(ColorSteps × (uMax − u) / (uMax − uMin)) + 1, 1, ColorSteps). That is 1 at the feet end and ColorSteps at the far end, and 1 when uMax ≤ uMin.
- `settle(previous, raw)`: raw when raw ≤ previous + StepMaxStuds, else previous. This is the obstacle rule; any drop is accepted.
- `validate(): { string }` returns one line for each of:
  - a missing or mistyped Guide.Trail key;
  - Chevrons < ceil(ShowStuds / PitchStuds) + 1;
  - 3 × RowStuds ≥ PitchStuds;
  - WidthStuds ≤ 2;
  - WidthStuds, RowStuds or ThickStuds off the 0.5 grid;
  - ProfileStepStuds > StepMaxStuds;
  - an empty ObstacleNames, or a non-string entry in it.

**GuideTrail (ModuleScript) — StarterGui.ShipHud.GuideTrail [M1, cycle 7]**
- **Purpose.** Draws the ground trail. Only GuideView requires it.
  - It writes only its own parts and the GuideTrail* attributes on GuideLayer. It fires nothing, and reads replicated state and the parts GuideView hands it.
  - Its state lives in a few tables. It is its own chunk, far from the local limit.
  - Mirror: `gamemaster/src-mirror/StarterGui/ShipHud/GuideTrail.luau`.
- **Load.** GuideTrailRules, GuideRules (for `isOnScreen`) and Config.Balance are found under `ReplicatedStorage.Shared` with FindFirstChild. If any is missing, the module is a stub whose `start` returns false.
- **Art constants** (UPPER_SNAKE, the ShipVisuals precedent): TRAIL_NEAR_COLOR #FF3B6B, TRAIL_MID_COLOR #FF7A2F, TRAIL_FAR_COLOR #FFD24A.
  - The ColorSteps palette is built once at load: NEAR→MID over the first half, MID→FAR over the second.
  - The row offsets are built once: Tip at −RowStuds along Z, Mid at 0, Base at +RowStuds, each raised ThickStuds/2.
- `start(layer: Frame): boolean`:
  - runs GuideTrailRules.validate(); a non-empty list warns once with the list and returns false;
  - keeps the layer;
  - connects `workspace:GetPropertyChangedSignal("CurrentCamera")` to re-parent the pool folder;
  - creates no part.
- `update(cue, snapshot, ship, hullRoot, root, worldKind, worldLocal, worldPart, shipLocals)`, called from GuideView's applyCue for every cue:
  1. **Mode.** The first match wins:
     - Cue Off: `destroy()`; GuideTrail "Off".
     - Not a World cue, `snapshot.atHelm`, worldKind "Gate" or "", or no root: `hide()`; "Hidden".
     - worldKind "Gangplank", not aboard and not in the water: frame World; `worldRoute(root XZ, worldPart XZ, "Gangplank")`.
     - Aboard and standing, with worldKind "Ship" (HelmPedestal, Capstan, BoardPoint) or "Jump": frame Ship; `shipRoute(root in HullRoot space, shipEnd(target, shipLocals[target] or worldLocal), jumpSide, target)`. jumpSide is sign(worldLocal.X) for Jump, else nil.
     - In the water with a LadderPort/LadderStarboard cue: frame Ship; `swimRoute(root in HullRoot space, shipEnd(ladder, shipLocals[ladder]), ladder)`.
     - Otherwise (BoardPoint or the Gangplank fallback from off the ship, or a ladder from dry land): hide; "Hidden". The marker and the edge arrow carry these short or rare cases.
     - A Ship frame without a complete shape: "Hidden", route "NoShape". A route longer than MaxRouteStuds: "Hidden", route "TooFar".
  2. **Shape.** Read once per HullRoot, and retried each tick until complete. A new ship or HullRoot clears it, and clears the ship cells.
     - HullBody (`GetBoundingBox`) gives the hull box and deckHalfX.
     - QuarterdeckRamp (`GetBoundingBox`) gives the ramp.
     - Quarterdeck (a BasePart, or a fallback Model's `GetBoundingBox`) gives quarterMinZ.
     - Each ObstacleNames part (BasePart or Model) gives its box.
     - Boxes go into HullRoot space by their eight corners, so a rotated part still boxes correctly.
     - On the Sloop: hull x −10..10, z −32..32; ramp x −4..4, z 12..18; quarterMinZ 18; MainMast x −1..1, z −3..−1; Capstan x −2..2, z −14..−10; HelmPedestal x −1..1, z 26..28.
  3. **Profile.** Samples run every ProfileStepStuds from the feet (u = length) down to uLo = max(0, uMin − 1.5 × RowStuds − ProfileMarginStuds). Each comes from a cached cell:
     - **Ship frame.** Cells are 1 stud, HullRoot-local, cached per ship.
       - A new cell costs one raycast from `HullRoot.CFrame * (cell centre, ShipRayTopY)` along −HullRoot up for ShipRayLengthStuds, with FilterType Include {own ship}.
       - A hit caches its local Y; no hit caches MISS.
       - MISS, and every ladder-route sample, is water: the local Y of the sea surface under it, from this tick's HullRoot CFrame.
     - **World frame.** Cells are 0.5 stud in world space, cached for the session (the world is anchored).
       - A new cell costs one raycast from (cell centre, WorldRayTopY) straight down WorldRayLengthStuds, excluding {character, Workspace.Ships}, with IgnoreWater true.
       - It caches max(hit Y, SeaLevelY), so the seabed, or no hit, reads as water.
     - Then, from the feet sample toward the end, height = settle(previous, raw), with a water flag.
  4. **Attributes**, written on change (the Vector3s at Guide.AttributeHz):
     - GuideTrail: "Shown" when the phase-0 count is above 0, else "Hidden";
     - GuideTrailFrame: "World", "Ship" or "";
     - GuideTrailRoute: the vertex names joined by ">", or NoShape/TooFar;
     - GuideTrailPolyline: the vias and the end in the route frame, as "x,z;x,z" to 1 decimal, rebuilt only when the route changes;
     - GuideTrailCount: the slots at phase 0;
     - GuideTrailLength: the route length, to 1 decimal;
     - GuideTrailStart: world, the point at uMax;
     - GuideTrailEnd: world, the end at its surface height;
     - GuideTrailEndLocal: the HullRoot-local end, Ship frame only; removed otherwise.
- `render(now, camera, reducedMotion, layer): boolean`, where layer is GuideView's `_layer` geometry. GuideView's render step calls it for World cues, before the marker. It returns onScreen:
  - Not Shown: return false (the pool is already hidden).
  - phase = 0 under reduced motion, else (now / MarchSeconds) % 1.
  - `setFeet` from the live root. Ship frame: `HullRoot.CFrame:PointToObjectSpace(root.Position)`, with one HullRoot.CFrame read per frame, reused for placement. World frame: `root.Position`.
  - `window`, then `slots`. For each drawn slot:
    - `slotU`, then `pointAt`;
    - surface = the highest profile sample in [u − 1.5 × RowStuds, u + 1.5 × RowStuds], plus LiftStuds (WaterLiftStuds on water);
    - `chevron = CFrame.lookAt(p, p + dir)`, times HullRoot.CFrame in the Ship frame;
    - the rows = chevron × the row offsets;
    - Color = palette[band] and Transparency = fade, each written only when it changes.
  - Slots beyond count take Transparency 1 and keep their CFrame.
  - One `workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)` moves the preallocated 24-entry arrays. It is skipped when the phase, the HullRoot CFrame (Ship frame) and the feet are unchanged since the last move.
  - onScreen: project the drawn Mid rows from the feet end outward with `camera:WorldToScreenPoint`. A row counts when its visible flag is true and `GuideRules.isOnScreen((x − layer.x) / layer.width, (y − layer.y) / layer.height, false)` holds. Stop at OnScreenMinChevrons.
  - (R) attributes: GuideTrailDrawn (slots with Transparency < 1) and GuideTrailOnScreen, on change; GuideTrailPhase, to 2 decimals, at AttributeHz.
  - No FindFirstChild, GetTagged, raycast, Instance, table or string creation per frame. The body sits inside `debug.profilebegin("HoldFastGuideTrail")`.
- `hide()`: every part to Transparency 1 (on change), GuideTrailDrawn 0, GuideTrailOnScreen false.
- `destroy()`: destroys the folder. The cell caches stay.
- **Pool.** Made at the first Shown tick, never in render.
  - Folder `GuideTrail` under `workspace.CurrentCamera`, holding Parts `Chevron01Base`, `Chevron01Mid`, `Chevron01Tip` … `Chevron08Tip`.
  - Sizes: (WidthStuds, ThickStuds, RowStuds), (WidthStuds − 1, …) and (WidthStuds − 2, …).
  - Anchored; CanCollide, CanQuery and CanTouch false; CastShadow false; Locked; Material Neon; Transparency 1.
  - Fallback: if BulkMoveTo on Camera children misbehaves in the first play session, write the drawn slots' CFrames part by part.

**DeckFollow (LocalScript) — StarterPlayer.StarterPlayerScripts.DeckFollow [M1]**
>>>>>>> REPLACE
### P21 — Config: Guide.Trail rows
<<<<<<< FIND
| Guide.ShowKeyCaps [M1] | boolean | true | GuideView | key letters from HelmCommands.Key while PreferredInput is KeyboardAndMouse |
=======
| Guide.ShowKeyCaps [M1] | boolean | true | GuideView | key letters from HelmCommands.Key while PreferredInput is KeyboardAndMouse |
| Guide.Trail.Enabled [M1] | boolean | true | GuideView | kill switch for the ground trail (cycle 7); false loads no GuideTrail, which gives exactly the cycle-6 guide |
| Guide.Trail.Chevrons [M1] | number | 8 | GuideTrail, GuideTrailRules | pool: 8 chevrons × 3 boxes = 24 client parts; validate needs ≥ ceil(ShowStuds / PitchStuds) + 1 |
| Guide.Trail.WidthStuds / RowStuds / ThickStuds [M1] | number | 3 / 1 / 0.5 | GuideTrail, GuideTrailRules | the stepped ▲: rows WidthStuds, −1 and −2 wide (3/2/1), each RowStuds deep and ThickStuds thick, on the 0.5-stud prop grid; about 50 pt wide near the feet on a 390-pt landscape phone |
| Guide.Trail.PitchStuds / StartGapStuds / EndGapStuds / ShowStuds / MaxRouteStuds [M1] | number | 3.5 / 3 / 1.5 / 24 / 200 | GuideTrailRules, GuideTrail | spacing (a 0.5 gap); the nearest centre ahead of the feet, so its back edge clears the character; the last centre before the end, so its tip touches the stand point; the visible window; a longer route draws nothing, and the marker and edge arrow carry it |
| Guide.Trail.MarchSeconds / FadeStuds / FadeSteps / ColorSteps [M1] | number | 0.9 / 1.5 / 3 / 6 | GuideTrailRules, GuideTrail | one pitch per ▼ hop (BobPeriodSeconds), about 3.9 studs/s; window-end fades in 4 transparency levels; 6 stepped colour bands from pink-red at the feet to yellow |
| Guide.Trail.LiftStuds / WaterLiftStuds / StepMaxStuds [M1] | number | 0.1 / 0.3 / 1.5 | GuideTrail, GuideTrailRules | the gap under a chevron on a floor, and on the water (waves 0.1); a rise above StepMaxStuds is an obstacle (treads rise 1, the capstan 2, the rails 3) |
| Guide.Trail.ProfileStepStuds / ProfileMarginStuds / ShipCellStuds / WorldCellStuds [M1] | number | 1 / 4 / 1 / 0.5 | GuideTrail | height samples along the route; slack for feet that move between ticks; the Sloop is on the 1-stud grid; the world planks end on half studs |
| Guide.Trail.ShipRayTopY / ShipRayLengthStuds / WorldRayTopY / WorldRayLengthStuds [M1] | number | 14 / 20 / 30 / 90 | GuideTrail | ship-local rays run from y 14 (above the rails at 11) down to −6; world rays run from y 30 down to −60, so the seabed at −48 reads as water |
| Guide.Trail.ObstacleNames [M1] | {string} | {"MainMast", "Capstan", "HelmPedestal"} | GuideTrail, GuideTrailRules | own-ship parts that routes go around; M2 adds its cannons as rows |
| Guide.Trail.ObstaclePadStuds / HullSwimPadStuds [M1] | number | 2 / 3 | GuideTrailRules | half the chevron width plus 0.5; swim routes stay 3 off the hull |
| Guide.Trail.RampFootStuds / RampTopStuds / StandBackStuds / GapInsetStuds / LadderOutStuds / ViaReachStuds [M1] | number | 1.5 / 2 / 2 / 3 / 2 / 1.5 | GuideTrailRules | RampFoot sits before the ramp; RampTop sits past the quarterdeck front, clear of the rail blocks at z 18..19; the helm and capstan stand points (0,24) and (0,−8); GapInner 3 studs inboard of the hull edge; the ladder water point (∓13, 0), which is the walkthrough's; a via this close to the feet is dropped |
| Guide.Trail.PierEntry / PierHalfWidthStuds / PierShoreZ [M1] | Vector3 / number / number | (0, 0, 246) / 12 / 244 | GuideTrailRules | a Gangplank route from off the pier (the beach, the hut or the shore steps) enters by the pier's shore end; the playtester checks these against the PierSection decks; M5 adds Pier2/3 rows |
| Guide.Trail.OnScreenMinChevrons / MaxVertices [M1] | number | 2 / 10 | GuideTrail, GuideTrailRules | the edge arrow yields only while this many chevrons project on screen; the route buffer size |
>>>>>>> REPLACE
### P22 — voxel exceptions: guide wording
<<<<<<< FIND
  - BillboardGui markers: OwnShipMarker (the bouncing ship finder over your mast, hidden while a tutorial guide cue shows), the floating-loot beacon [M4], the revenge marker [M5]. The tutorial guide (cycle 5) is HUD-only (`ShipHud.GuideLayer`) and adds no Part, BillboardGui, Beam or Attachment to the world.
=======
  - BillboardGui markers: OwnShipMarker (the bouncing ship finder over your mast, hidden while a tutorial guide cue shows), the floating-loot beacon [M4], the revenge marker [M5]. The tutorial guide adds no Part, BillboardGui, Beam or Attachment to the place. Its HUD cues live in `ShipHud.GuideLayer` (cycle 5), and its ground trail (cycle 7) is the runtime-only exception below.
>>>>>>> REPLACE
### P23 — voxel exceptions: the trail
<<<<<<< FIND
  - Nothing else: no Beam, Decal, Texture, MeshPart, WedgePart, CornerWedgePart, or cylinder or ball Part.
=======
  - Tutorial ground trail (cycle 7): GuideTrail's pooled Neon box Parts.
    - Guide.Trail.Chevrons (8) chevrons × 3 boxes = 24.
    - Each chevron is a stepped ▲: rows 3×1, 2×1 and 1×1 studs, 0.5 thick, on the 0.5-stud prop grid. It lies flat on the walk surface or the water and turns only in yaw, along the route.
    - The owning client creates them at runtime under `workspace.CurrentCamera`. They are never stored in the place, never replicated, and destroyed when the guide goes Off.
    - They are Neon because the trail is an emissive guide light, like the lamps.
    - There is no model JSON: this box spec is the contract.
  - Nothing else: no Beam, Decal, Texture, MeshPart, WedgePart, CornerWedgePart, or cylinder or ball Part.
>>>>>>> REPLACE
### P24 — UI Brief tree
<<<<<<< FIND
  GuideView       ModuleScript   (cycle 5)
=======
  GuideView       ModuleScript   (cycle 5)
  GuideTrail      ModuleScript   (cycle 7; draws the ground trail's world parts, no GuiObject)
>>>>>>> REPLACE
### P25 — UI Brief: trail rules
<<<<<<< FIND
    No gradient and no flashing.
=======
    No gradient and no flashing on the HUD glyphs.
  - **Ground trail (cycle 7).** It is world geometry, not UI, and the voxel exception list names it.
    - It draws only with a standing or swimming World cue. It never draws with a Button cue, a Wait, at the helm, or Off.
    - Its colours step per chevron: pink-red #FF3B6B at your feet, orange #FF7A2F, then yellow #FFD24A toward the target. There is no gradient object, and it marches rather than flashes.
    - The EdgeArrow yields to it only while the target is ahead and at least 2 chevrons are on screen. A target behind the camera keeps the edge dock.
    - It adds no GuiObject, no touch target and nothing interactive.
    - ui-designer judges its colours and size on phone-size captures and proposes Guide.Trail values or art-constant hexes; luau-scripter applies them.
>>>>>>> REPLACE
### P26 — Script Modifications: Cycle 7
<<<<<<< FIND
**Cycle 6** (M1 polish; CURRENTLY = the cycle-5 as-built mirror, 18 scripts).
=======
**Cycle 7** (M1 guide trail; CURRENTLY = the cycle-6 as-built mirror, 18 scripts).
- **Balance.**
  - CHANGE: `Guide.Trail`, a frozen sub-table holding the Config rows, each commented. The Guide table becomes 47 keys.
  - EDGE CASES: it is deep-frozen like the rest; a missing Trail table fails GuideRules.validate().
- **GuideRules.**
  - CURRENTLY: 46 required keys.
  - CHANGE: "Trail" joins REQUIRED_GUIDE_KEYS (47). resolve, rudderCoach, edgePlacement and isOnScreen are unchanged, so every cue is exactly cycle 6's.
- **GuideTrailRules (new) [M1].**
  - CHANGE: see Scripts Detail.
  - READS: Balance.Guide.Trail.
  - EDGE CASES:
    - zero-length segments are skipped;
    - a full vertex buffer stops inserting vias;
    - uMax < EndGap gives count 0;
    - a centreline tie takes the end's side, then starboard.
- **GuideTrail (new) [M1].**
  - CHANGE: see Scripts Detail.
  - READS:
    - Balance.Guide.Trail, Guide.AttributeHz and World.SeaLevelY;
    - the values GuideView passes;
    - your ship's HullBody, QuarterdeckRamp, Quarterdeck and ObstacleNames parts;
    - Workspace.Ships (the ray filter).
  - EDGE CASES:
    - respawn: every call brings the current root;
    - a replaced ship or HullRoot clears the shape and the ship cells;
    - a replaced CurrentCamera re-parents the folder;
    - an incomplete shape gives NoShape and Hidden;
    - a tutorial restart after Off rebuilds the pool lazily;
    - reduced motion toggled mid-trail gives phase 0 on the next frame.
- **GuideView.**
  - CURRENTLY: 198 top-level locals; modes Off/Wait/OnTarget/Edge/Hidden/Button.
  - CHANGE:
    - the ATTR fold (bug #19, the cycle-6 reviewer's block) and the MODE fold. Both are pure renames: ATTR_CUE → ATTR.Cue …, MODE_ON_TARGET → MODE.OnTarget ….
    - `_trail`;
    - the trail load in start;
    - the update call in applyCue;
    - the render call, and MODE.Trail in placeWorldCue;
    - the header comment.
    - The result is 187 locals.
  - READS (added): Balance.Guide.Trail.Enabled.
  - EDGE CASES:
    - a missing or failing trail gives the cycle-6 guide;
    - a Button cue hides the trail in the same applyCue;
    - at the helm the helm check runs first, so mode Trail is never reached.
- **Unchanged code:** HudController (pulse, slide, finder), UIAnimations, ShipVisuals, DeckFollow, every server script, Content, ShipMath and VoxelParts.

**Cycle 6** (M1 polish; CURRENTLY = the cycle-5 as-built mirror, 18 scripts).
>>>>>>> REPLACE
### P27 — Build Order: M1 trail round
<<<<<<< FIND
GuideRules check (`execute_luau`).
=======
**M1 trail round (cycle 7, C-SYSTEMIC; 0 place parts)**
1. **world-builder:** nothing to build. The Game Master skips the call and confirms that Workspace still holds 156 BaseParts.
2. **luau-scripter**, in order (Script Modifications, cycle 7):
   - Balance `Guide.Trail`;
   - GuideRules `REQUIRED_GUIDE_KEYS` (47);
   - `ReplicatedStorage.Shared.GuideTrailRules`;
   - `StarterGui.ShipHud.GuideTrail`;
   - GuideView: the ATTR fold first (the reviewer's block, reports/cycle-006/luau-reviewer.md #1), then the MODE fold, `_trail` and the four hooks.
   - Verify:
     - the GuideTrailRules check below and the GuideRules check both return `0 failed`;
     - both `validate()` calls return empty lists;
     - GuideView's Source compiles with loadstring plus 12 extra top-level locals;
     - in a play session at spawn, the Trail snippet reads `parts=24` and `trail=Shown`.
3. **luau-reviewer.** Focus:
   - no remote, server or replicated change;
   - one writer: GuideTrail owns its parts and the GuideTrail* attributes, and GuideView owns GuideMode;
   - no per-frame Instance, table or string creation, and no per-frame raycast;
   - both trail calls are pcall-isolated;
   - no trail with a Button, Wait or Off cue, or at the helm;
   - the skip rule;
   - reduced motion freezes the march;
   - both folds are pure renames;
   - no `Beam`, `Decal`, `Texture` or `rbxassetid` in either new module.
4. **ui-designer:** judge the trail's colour, size and density on screen captures at 1651x1153, 844x390 and 800x360, at spawn (pier), aboard (deck and ramp) and overboard (water). Propose Guide.Trail rows or art-constant hexes. No UI instance changes.
5. **roblox-playtester:**
   - Test 2: both new modules exist, are `--!strict` and are not skeletons.
   - Test 6:
     - both checks and both `validate()` calls;
     - Balance.Guide has 47 keys, with Trail at its Config defaults;
     - geometry: in `ServerStorage.ShipTemplates.Sloop`, HullBody, QuarterdeckRamp, Quarterdeck and each ObstacleNames part exist. In HullRoot space the ramp box is x −4..4, z 12..18, and Quarterdeck's min z is 18 (± 0.05);
     - the PierSection Deck unions span x ±12 and end at z 244, matching PierEntry.X ± PierHalfWidthStuds and PierShoreZ (± 0.5), and PierEntry lies on BeachMain.
   - Test 7: Workspace holds 156 BaseParts in Edit, and there is no `GuideTrail` folder in Edit.
   - Test 8: a clean boot, with no GuideView or GuideTrail warning.
6. **computer-player:** the walkthrough, including:
   - the Trail snippet with every Guide read on a World cue;
   - the ride probe at step 6;
   - `screen_capture` at step 1 (spawn), step 2 (facing the bow, then after turning toward the ramp), step 6 (under way) and step 8 (before the drop), saved beside aiden-reference-trail.png.
7. **Game Master:** move #19 and #20 to FIXED with the evidence, and put the captures in the cycle report for Aiden's review.

GuideRules check (`execute_luau`).
>>>>>>> REPLACE
### P28 — Build Order: GuideTrailRules check
<<<<<<< FIND
**Later milestones (each a TYPE C unless noted)**
=======
GuideTrailRules check (`execute_luau`). Run it in a play session, or in Edit against unparented clones, as with the GuideRules check. The shape holds the Sloop numbers from World Layout:
```lua
local T = require(game:GetService("ReplicatedStorage").Shared.GuideTrailRules)
local shape = { deckHalfX = 10, hull = { minX = -10, maxX = 10, minZ = -32, maxZ = 32 },
	ramp = { minX = -4, maxX = 4, minZ = 12, maxZ = 18 }, quarterMinZ = 18, obstacles = {
		MainMast = { minX = -1, maxX = 1, minZ = -3, maxZ = -1 }, Capstan = { minX = -2, maxX = 2, minZ = -14, maxZ = -10 },
		HelmPedestal = { minX = -1, maxX = 1, minZ = 26, maxZ = 28 } } }
local r, fails = T.newRoute(), {}
local function expect(label, want, length)
	local got = table.concat(r.name, ">", 1, r.count)
	if got ~= want or math.abs(r.length - length) > 0.2 then table.insert(fails, string.format("%s: %s %.1f", label, got, r.length)) end
end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local hx, hz = T.shipEnd(shape, "HelmPedestal", Vector3.zero)
local cx, cz = T.shipEnd(shape, "Capstan", Vector3.zero)
local lx, lz = T.shipEnd(shape, "LadderPort", Vector3.new(-11, -1, 0))
if not (near(hx, 0) and near(hz, 24) and near(cx, 0) and near(cz, -8) and near(lx, -13) and near(lz, 0)) then table.insert(fails, "shipEnd") end
T.shipRoute(r, shape, 0, 5, hx, hz, nil, "HelmPedestal")
expect("board", "Feet>RampFoot>RampTop>HelmPedestal", 19)
local x, z, dx, dz = T.pointAt(r, 2)
if not (near(x, 0) and near(z, 22) and near(dx, 0) and near(dz, 1)) then table.insert(fails, "pointAt") end
T.shipRoute(r, shape, 0, 15, hx, hz, nil, "HelmPedestal")
expect("ramp", "Feet>RampTop>HelmPedestal", 9)
T.shipRoute(r, shape, 0, -20, hx, hz, nil, "HelmPedestal")
expect("bow", "Feet>CapstanA>CapstanB>MainMastA>MainMastB>RampFoot>RampTop>HelmPedestal", 46.3)
T.shipRoute(r, shape, 3, 29.5, cx, cz, nil, "Capstan")
expect("exit>capstan", "Feet>HelmPedestalB>RampTop>RampFoot>MainMastA>MainMastB>Capstan", 40.2)
T.shipRoute(r, shape, 4, -8, hx, hz, nil, "HelmPedestal")
expect("walk>helm", "Feet>MainMastA>MainMastB>RampFoot>RampTop>HelmPedestal", 32.6)
T.shipRoute(r, shape, 3, 29.5, 16, 3, 1, "JumpStarboard")
expect("exit>jump", "Feet>HelmPedestalB>RampTop>RampFoot>GapInner>JumpStarboard", 39.3)
T.shipRoute(r, shape, -6, 3, -16, 3, -1, "JumpPort")
expect("gap>jump", "Feet>JumpPort", 10)
T.swimRoute(r, shape, 0, -50, lx, lz, "LadderPort")
expect("swim", "Feet>HullA>LadderPort", 54.8)
T.worldRoute(r, 0, 232, -11.5, 200, "Gangplank")
expect("spawn", "Feet>Gangplank", 34)
T.worldRoute(r, -60, 290, -11.5, 200, "Gangplank")
expect("hut", "Feet>PierEntry>Gangplank", 121.8)
local uMin, uMax = T.window(34)
local k, n = T.slots(uMin, uMax, 0)
if not (near(uMin, 7) and near(uMax, 31) and k == 2 and n == 7) then table.insert(fails, "window34") end
uMin, uMax = T.window(19)
k, n = T.slots(uMin, uMax, 0)
if not (near(uMin, 1.5) and near(uMax, 16) and k == 0 and n == 5) then table.insert(fails, "window19") end
k, n = T.slots(uMin, uMax, 0.5)
if not (k == 1 and n == 4 and near(T.slotU(1, 0.5), 3.25)) then table.insert(fails, "march") end
uMin, uMax = T.window(4)
if select(2, T.slots(uMin, uMax, 0)) ~= 0 then table.insert(fails, "arrived") end
if T.settle(5, 6) ~= 6 or T.settle(5, 7) ~= 5 or T.settle(4, 0) ~= 0 or T.settle(6, 7) ~= 7 then table.insert(fails, "settle") end
if T.band(31, 7, 31) ~= 1 or T.band(7, 7, 31) ~= 6 or T.fade(19, 7, 31) ~= 0 or T.fade(31, 7, 31) ~= 1 then table.insert(fails, "band/fade") end
if T.zone(shape, 0, 15) ~= "Ramp" or T.zone(shape, 3, 29.5) ~= "Upper" or T.zone(shape, 6, 14) ~= "Main" then table.insert(fails, "zone") end
local problems = T.validate()
if #problems > 0 then table.insert(fails, "validate: " .. table.concat(problems, "; ")) end
return #fails .. " failed " .. table.concat(fails, "; ")
```

**Later milestones (each a TYPE C unless noted)**
>>>>>>> REPLACE
### P29 — Part Budget note
<<<<<<< FIND
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks. Cycles 4 and 5 change no part: the cycle-5 tutorial guide is HUD-only, with no BasePart, BillboardGui or runtime client part. Counts are BaseParts after the listed unions.
=======
Existing actuals before this cycle (world-builder, cycle 4): Shore 30, HarborCove 99, BuoyCourse 27 = 156 in Workspace, plus the 158-part Sloop template; 0 union fallbacks. Cycles 4 to 7 change no place part. The tutorial guide's HUD cues (cycle 5) add none. Its ground trail (cycle 7) is 24 client-only Neon parts under the local Camera while a trail cue shows. They are never in the place and never replicated, and like the particles they sit outside this budget. Counts are BaseParts after the listed unions.
>>>>>>> REPLACE
### P30 — Guide checks: trail reads
<<<<<<< FIND
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 8 and 10; step 7 drops the anchor through the Motion probe).
=======
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 8 and 10; step 7 drops the anchor through the Motion probe).
- **Trail checks (cycle 7).** With every Guide read on a World cue, run the Trail snippet (Client) and compare it with the Trail table below.
  - Tick values never depend on frames: GuideTrail, GuideTrailFrame, GuideTrailRoute, GuideTrailCount, GuideTrailLength, GuideTrailStart, GuideTrailEnd and GuideTrailEndLocal.
  - These are (R): GuideTrailDrawn, GuideTrailOnScreen and GuideTrailPhase, the part checks (near, colours, buried, floating), mode Trail and the ride probe.
  - Report as MEDIUM a wrong trail read, a trail `bad=` entry, or a trail shown with a Button cue or at the helm.
>>>>>>> REPLACE
### P31 — Guide snippet: trail bad checks
<<<<<<< FIND
if p and not (halo and halo.Parent == pointer.Parent and shown(halo)) then table.insert(bad, "halo") end
=======
if p and not (halo and halo.Parent == pointer.Parent and shown(halo)) then table.insert(bad, "halo") end
local wp = a.GuideWorldPoint
local behind = typeof(wp) == "Vector3" and workspace.CurrentCamera.CFrame:PointToObjectSpace(wp).Z > -0.5
if a.GuideTrail == "Shown" and p then table.insert(bad, "trail+pointer") end
if a.GuideTrail == "Shown" and lp:GetAttribute("AtHelm") == true then table.insert(bad, "trail@helm") end
if a.GuideCue == "Off" and workspace.CurrentCamera:FindFirstChild("GuideTrail") then table.insert(bad, "trail+off") end
if (a.GuideTrailDrawn or 0) > 0 and a.GuideTrail ~= "Shown" then table.insert(bad, "drawn+hidden") end
if e.Visible and a.GuideTrailOnScreen == true and not behind then table.insert(bad, "trail+edge") end
>>>>>>> REPLACE
### P32 — Guide snippet: trail fields
<<<<<<< FIND
	if #bad == 0 then "none" else table.concat(bad, ","))
=======
	if #bad == 0 then "none" else table.concat(bad, ",")) .. string.format(" trail=%s frame=%s route=%s tc=%s tl=%s drawn=%s tos=%s",
	tostring(a.GuideTrail), tostring(a.GuideTrailFrame), tostring(a.GuideTrailRoute), tostring(a.GuideTrailCount),
	tostring(a.GuideTrailLength), tostring(a.GuideTrailDrawn), tostring(a.GuideTrailOnScreen))
>>>>>>> REPLACE
### P33 — Trail snippet and ride probe
<<<<<<< FIND
return string.format("dx=%.3f dy=%.3f", mp.X.Scale - q.X, mp.Y.Scale - q.Y)
```
=======
return string.format("dx=%.3f dy=%.3f", mp.X.Scale - q.X, mp.Y.Scale - q.Y)
```
Trail snippet (Client; cycle 7). `buried` counts drawn chevrons whose bottom sits under the floor below their centre. `floating` counts those more than 1.25 above it; a chevron hanging over a deck or pier edge is expected there.
```lua
local lp = game:GetService("Players").LocalPlayer
local a = lp.PlayerGui.ShipHud.GuideLayer:GetAttributes()
local folder = workspace.CurrentCamera:FindFirstChild("GuideTrail")
local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { lp.Character }
params.IgnoreWater = false
local parts, drawn, buried, floating, nearD, farD = 0, 0, 0, 0, math.huge, -1
local nearColor, farColor = Color3.new(), Color3.new()
if folder and root then
	for _, part in folder:GetChildren() do
		if not part:IsA("BasePart") then continue end
		parts += 1
		if part.Transparency >= 1 or string.sub(part.Name, -3) ~= "Mid" then continue end
		drawn += 1
		local d = ((part.Position - root.Position) * Vector3.new(1, 0, 1)).Magnitude
		if d < nearD then nearD, nearColor = d, part.Color end
		if d > farD then farD, farColor = d, part.Color end
		local up = part.CFrame.UpVector
		local hit = workspace:Raycast(part.Position + up * 2, up * -12, params)
		local gap = if hit then part.Position.Y - part.Size.Y / 2 - hit.Position.Y else 99
		if gap < 0.02 then buried += 1 elseif gap > 1.25 then floating += 1 end
	end
end
return string.format("trail=%s frame=%s route=%s count=%s len=%s start=%s end=%s endLocal=%s parts=%d drawn=%d near=%.1f nearRG=%.2f/%.2f farRG=%.2f/%.2f buried=%d floating=%d onScreen=%s phase=%s",
	tostring(a.GuideTrail), tostring(a.GuideTrailFrame), tostring(a.GuideTrailRoute), tostring(a.GuideTrailCount),
	tostring(a.GuideTrailLength), tostring(a.GuideTrailStart), tostring(a.GuideTrailEnd), tostring(a.GuideTrailEndLocal),
	parts, drawn, if drawn > 0 then nearD else -1, nearColor.R, nearColor.G, farColor.R, farColor.G, buried, floating,
	tostring(a.GuideTrailOnScreen), tostring(a.GuideTrailPhase))
```
Trail ride probe (Client, (R); step 6, on the moving ship while the World:Capstan trail shows). It samples 30 frames after the guide's render step.
- routeDev is each drawn chevron's HullRoot-local distance from the route (the live feet plus GuideTrailPolyline).
- yDev is its local height off a surface + 0.35 (LiftStuds + ThickStuds / 2 at the defaults).
- upDev is its tilt against the hull.
- A route change during the probe (`sameRoute=false`) voids routeDev; run it again.
```lua
local RunService = game:GetService("RunService")
local lp = game:GetService("Players").LocalPlayer
local layer = lp.PlayerGui.ShipHud.GuideLayer
local ship = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
local folder = workspace.CurrentCamera:FindFirstChild("GuideTrail")
local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
if not (ship and folder and root and layer:GetAttribute("GuideTrailFrame") == "Ship") then return "no ship-frame trail" end
local hull = ship.HullRoot
local vias = {}
for x, z in string.gmatch(layer:GetAttribute("GuideTrailPolyline") or "", "([%-%d%.]+),([%-%d%.]+)") do
	table.insert(vias, Vector2.new(tonumber(x) :: number, tonumber(z) :: number))
end
local function segDist(p: Vector2, a: Vector2, b: Vector2): number
	local ab = b - a
	local t = if ab.Magnitude > 0 then math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1) else 0
	return (p - (a + ab * t)).Magnitude
end
local route0 = layer:GetAttribute("GuideTrailRoute")
local samples, frames, routeDev, yDev, upDev = 0, 0, 0, 0, 0
local start, t0 = hull.Position, os.clock()
RunService:BindToRenderStep("TrailRideProbe", Enum.RenderPriority.Camera.Value + 2, function()
	frames += 1
	local f = hull.CFrame:PointToObjectSpace(root.Position)
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") and part.Transparency < 1 and string.sub(part.Name, -3) == "Mid" then
			local l = hull.CFrame:ToObjectSpace(part.CFrame)
			local p, a, best = Vector2.new(l.Position.X, l.Position.Z), Vector2.new(f.X, f.Z), math.huge
			for _, b in vias do
				best = math.min(best, segDist(p, a, b))
				a = b
			end
			local fy = (l.Position.Y - 0.35) % 1
			routeDev = math.max(routeDev, best)
			yDev = math.max(yDev, math.min(fy, 1 - fy))
			upDev = math.max(upDev, 1 - l.UpVector.Y)
			samples += 1
		end
	end
end)
while frames < 30 and os.clock() - t0 < 5 do task.wait() end
RunService:UnbindFromRenderStep("TrailRideProbe")
return string.format("samples=%d frames=%d routeDev=%.3f yDev=%.3f upDev=%.5f moved=%.1f elapsed=%.2f speed=%s sameRoute=%s",
	samples, frames, routeDev, yDev, upDev, ((hull.Position - start) * Vector3.new(1, 0, 1)).Magnitude, os.clock() - t0,
	tostring(ship:GetAttribute("Speed")), tostring(layer:GetAttribute("GuideTrailRoute") == route0))
```
>>>>>>> REPLACE
### P34 — row 1: Trail mode
<<<<<<< FIND
| 1 | 1 | World:Gangplank | mode OnTarget (Edge if the camera starts turned) (R); GuideWorldPoint (-11.5, 9.5, 200) ± 0.5; finder=false; bug #6 (R): arrowY differs across three reads 0.2 s apart, each in [0, 0.2] (under reduced motion it rests at 0.2) |
=======
| 1 | 1 | World:Gangplank | mode OnTarget, or Trail while the plank is off screen ahead, or Edge only while it is behind the camera (R); GuideWorldPoint (-11.5, 9.5, 200) ± 0.5; finder=false; bug #6 (R): arrowY differs across three reads 0.2 s apart, each in [0, 0.2] (under reduced motion it rests at 0.2); Trail table, step 1 |
>>>>>>> REPLACE
### P35 — row 2: Trail mode
<<<<<<< FIND
| 2 | 1 → 2 | World:Gangplank → on the plank: Button:ActionButton. The BoardPrompt is in reach there: the bollard is about 8.7 studs away, inside MaxActivationDistance 10. So Gangplank → ActionButton is the normal sequence → aboard (GuideStep 2): World:HelmPedestal. World:BoardPoint shows only while no BoardPrompt is shown on the plank. While crossing from the plank to the deck, a brief World:Gangplank or World:BoardPoint before AboardShipId arrives is expected | in=ActionButton on the Button cue; aboard: mode Edge or OnTarget (R), GuideShipLocal (0, 14.5, 27) ± 0.5 |
=======
| 2 | 1 → 2 | World:Gangplank → on the plank: Button:ActionButton. The BoardPrompt is in reach there: the bollard is about 8.7 studs away, inside MaxActivationDistance 10. So Gangplank → ActionButton is the normal sequence → aboard (GuideStep 2): World:HelmPedestal. World:BoardPoint shows only while no BoardPrompt is shown on the plank. While crossing from the plank to the deck, a brief World:Gangplank or World:BoardPoint before AboardShipId arrives is expected | in=ActionButton on the Button cue; aboard: mode Edge while the pedestal is behind the camera (boardTo faces the bow), else Trail or OnTarget (R), GuideShipLocal (0, 14.5, 27) ± 0.5; Trail table, step 2 |
>>>>>>> REPLACE
### P36 — row 7: Trail mode
<<<<<<< FIND
| 7 | 6 → 7 | World:HelmPedestal (Edge while facing the bow (R)) → Button:ActionButton (HelmPrompt) → Button:AnchorButton (key R) → Wait while the ship stops → GuideStep 7: Button:LeaveHelmButton, row 8's first cue | the Motion probe drops the anchor instead of a click (cycle 6; AnchorButton's click-through is checked at steps 4 and 10): AnchorDown=true |
=======
| 7 | 6 → 7 | World:HelmPedestal (Edge while it is behind the camera, else Trail or OnTarget (R)) → Button:ActionButton (HelmPrompt) → Button:AnchorButton (key R) → Wait while the ship stops → GuideStep 7: Button:LeaveHelmButton, row 8's first cue | the Motion probe drops the anchor instead of a click (cycle 6; AnchorButton's click-through is checked at steps 4 and 10): AnchorDown=true |
>>>>>>> REPLACE
### P37 — Trail table
<<<<<<< FIND
- eh is 0.045 on the desktop viewport. The GuideRules check proves the short-phone case.
=======
- eh is 0.045 on the desktop viewport. The GuideRules check proves the short-phone case.

**Trail table (cycle 7).** Judge each read by its GuideStep and cue, like the table above. (R) marks render-dependent values. Every read's `bad=` must hold none of trail+pointer, trail@helm, trail+off, drawn+hidden or trail+edge.

| Step | Cue | Trail snippet expects |
|---|---|---|
| 1 | World:Gangplank (at spawn) | trail=Shown, frame=World, route `Feet>Gangplank`, count 7 ± 1, len 34 ± 2, end (-11.5, 5, 200) ± 0.5, endLocal nil. (R) drawn = count ± 1; parts=24; near ≤ 7; nearRG R ≥ 0.95 and G ≤ 0.4; farRG G ≥ 0.6 when drawn ≥ 3; buried=0; floating ≤ 1; onScreen=true; phase changes between reads (0 under reduced motion). screen_capture |
| 2 | Button:ActionButton (on the plank) | trail=Hidden, count 0; (R) drawn=0 |
| 2 | World:HelmPedestal (aboard) | frame=Ship, route `Feet>RampFoot>RampTop>HelmPedestal` (`Feet>RampTop>HelmPedestal` from the ramp), endLocal (0, 8, 24) ± 0.5, count 4-5 at BoardPoint, len 19 ± 2. (R) buried=0: the chevrons hop up the treads. screen_capture facing the bow, then again after navigating a few studs toward the ship-relative (0, 8, 10) (mode Trail or OnTarget) |
| 3-5, 7-10 at the helm | every helm cue (Button, Wait, World:LaneExit or a gate) | trail=Hidden; (R) drawn=0 |
| 6 | World:Capstan (standing; moving ship) | frame=Ship, route `Feet>HelmPedestalB>RampTop>RampFoot>MainMastA>MainMastB>Capstan` at the helm exit, endLocal (0, 5, -8) ± 0.5, len 40 ± 3. Two reads 1 s apart: endLocal equal within 0.05 while end moves 12 ± 3 studs. Ride probe (R): samples ≥ 60, sameRoute=true, routeDev ≤ 0.15, yDev ≤ 0.03, upDev ≤ 0.0005, moved ≥ 0.8 × speed × elapsed. screen_capture |
| 7 | World:HelmPedestal (after the walk) | route ends `>RampFoot>RampTop>HelmPedestal`; from (4, 8, -8) it reads `Feet>MainMastA>MainMastB>RampFoot>RampTop>HelmPedestal` |
| 8 | World:JumpPort or JumpStarboard | route ends `>RampFoot>GapInner>JumpPort` (or Starboard); `Feet>JumpPort` once in the gap; endLocal (∓16, 0 ± 0.5, 3) ± 0.7. (R) the chevrons past the deck edge sit on the water (buried=0). screen_capture before the drop |
| 8-9 | World:LadderPort or LadderStarboard (in the water) | frame=Ship, route `Feet>LadderPort` (or with `HullA`), endLocal (∓13, 0 ± 0.5, 0) ± 0.7; count 0 on a short swim is expected |
| 9 | Button:ActionButton (ClimbPrompt) or Button:ReturnButton | trail=Hidden |
| 11 | Off | trail=Off; no GuideTrail folder under the camera |
>>>>>>> REPLACE
### P38 — step 6: ride probe
<<<<<<< FIND
     - Client snippet: local x 3 ± 1, y 11..12.5, z 24..30.5 (the exit point, seen up to about 5 studs forward on the owner's screen); state Running or Landed, never Freefall for more than 1 s.
=======
     - Client snippet: local x 3 ± 1, y 11..12.5, z 24..30.5 (the exit point, seen up to about 5 studs forward on the owner's screen); state Running or Landed, never Freefall for more than 1 s.
   - Before the walk, while World:Capstan shows, run the Guide snippet, the Trail snippet and the Trail ride probe (Client), and take a screen_capture (cycle 7; Trail table, step 6).
>>>>>>> REPLACE
### P39 — Risk Areas: trail
<<<<<<< FIND
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.**
=======
- **MEDIUM: tutorial ground trail (cycle 7).**
  - **Contrast.** The orange band sits close to the deck and pier tan (#A8743F). Neon's brightness should carry it, but phones at low graphics quality are unproven. The ui-designer judges captures. The fallbacks are one art constant (MID toward #FF6A2A, FAR toward #FFE066) or WidthStuds 4.
  - **Jitter.** Chevrons are placed in the guide's Camera+1 render step from the same HullRoot pose the deck renders with. The cycle-6 projection check proves that step for the marker, and the step-6 ride probe is the proof for the trail.
  - **Heights.**
    - Samples every stud, the obstacle rule, and the highest sample under each chevron keep the trail on treads, planks and water. The table check pins the routes, and `buried` must read 0.
    - A straight world leg passes through decor (barrels, lamp posts) at floor height. This is visual only: the parts neither collide nor query.
  - **Routes.**
    - Ship vias come from the ship's own parts, so a re-authored Sloop keeps working. A new deck item needs an ObstacleNames row (M2: the cannons).
    - PierEntry and the pier rows are the one hand-typed place, and the playtester's geometry check fails loudly if the pier moves.
    - From the shore steps, the route to PierEntry cuts across a water corner. M1 accepts this.
  - **Isolation.** GuideView wraps every trail call in pcall. The first error drops the trail for the session, never the guide or the HUD, and `Guide.Trail.Enabled` is a one-row kill switch.
  - **Clutter and meaning.** At most one trail and one ▼ show, never with the pointer or at the helm. Red near the feet could read as "danger", but it is Aiden's reference. The shape and the march carry the direction, including for colour-blind players.
  - **Helm.** There is no trail at sea, by design. If gates prove hard to find, a bigger gate marker is a separate knob (next_planned), never a trail that toggles with the coach.
  - **Look.** These are stepped voxel chevrons, not the reference's smooth triangles. A Beam renderer over the same rules is Aiden's call after the captures (see WAITING ON AIDEN).
- **MEDIUM [M5]: reserved servers need a published universe, and teleports add bounce.**
>>>>>>> REPLACE
### P40 — Mobile Checklist
<<<<<<< FIND
- [x] Parts are under budget: M1 is 156 in Workspace in Edit (slice 250) and 788 at the 4-berth harbor peak. The full game is 2800 including a 257 reserve, under the 3000 hard limit, with 0 generated meshes.
=======
- [x] Parts are under budget: M1 is 156 in Workspace in Edit (slice 250) and 788 at the 4-berth harbor peak. The tutorial's ground trail adds 24 client-only parts, on the tutorial player's own client only (cycle 7). The full game is 2800 including a 257 reserve, under the 3000 hard limit, with 0 generated meshes.
>>>>>>> REPLACE
### P41 — WAITING ON AIDEN: cycle-7 note
<<<<<<< FIND
## WAITING ON AIDEN
- None
=======
## WAITING ON AIDEN
- None

Cycle 7 adds no gate: the trail is voxel, imports nothing and changes no server rule. For Aiden's review (not a gate): smooth triangles exactly like the reference would need Beam (or WedgePart) back on the allowed list. If he asks for that after seeing the cycle-7 captures, a Beam renderer can replace GuideTrail's drawing over the same GuideTrailRules.
>>>>>>> REPLACE
=== DECISION SUMMARY ===
- I took kid-first-bold's scope and read, and voxel-chevrons' engine for heights, vias and riding the ship. No Beam is used, so nothing waits on Aiden.
  - Scope: chevrons only for standing and swimming World cues; never at the helm or with a Button, Wait or Off cue.
  - Engine: vias and heights come from the ship's own parts; chevrons sit in HullRoot space in GuideView's Camera+1 render step and move with one BulkMoveTo.
- **Look.** A 3-row stepped ▲ (3x3x0.5 studs, 0.5-stud grid), 7 visible at 3.5 pitch. Colours step pink-red #FF3B6B → orange #FF7A2F → yellow #FFD24A, like Aiden's image. It marches with the ▼ hop; reduced motion freezes it.
- **Must-fixes resolved:**
  - A per-frame on-screen test (at least 2 chevrons) decides whether the edge arrow yields, not a tick flag.
  - New GuideMode "Trail"; a target behind the camera keeps the cycle-6 edge dock.
  - Heights are sampled every stud, with an obstacle rule and the highest sample under each chevron. The ramp treads read 6/7/8; this is table-tested, and the snippet checks `buried`.
  - Ship vias come from the ship's own parts. The pier rows are checked against the pier by the playtester.
  - Slots are anchored at the route end, so the trail doesn't slide and is truly static under reduced motion.
  - Trail calls run in their own pcall and disable the trail on the first error.
  - The row sizes (the old 0.75/0.3) are snapped to the 0.5 grid.
  - Colours are ShipVisuals-style art constants, not Content rows.
  - The sea/sail trail is cut.
  - Walkthrough rows 1, 2 and 7 accept Trail, and a Trail table is added.
- **#19:** the reviewed ATTR fold plus a MODE fold take GuideView from 198 to 187 of 200 top-level locals. The ceiling rule is in the spec, and a loadstring check (+12 locals) is in VERIFICATION.
- **#20:** the three wording fixes are applied as the reviewer wrote them.
- **Scope:**
  - 2 new ModuleScripts: GuideTrailRules (pure) and GuideTrail (renderer).
  - Edits to GuideView, GuideRules and Balance.
  - 0 place parts, 0 remotes, no server change, and 24 client-only runtime parts.
- **Unchanged,** as Aiden asked: the rudder coach, the panel pulse, the toast slide, HudController and the ship finder.
- **Tests:**
  - a GuideTrailRules table check (11 routes plus the window, march, band, fade, zone and settle cases);
  - the Trail snippet on every World read;
  - a ride probe on the moving deck at step 6;
  - screen captures at steps 1, 2, 6 and 8, saved beside the reference.
- **Risks to watch:** orange on the tan deck on phones (ui-designer captures; one-constant fallback), trail passing through decor (visual only), and the route from the shore steps cutting across a water corner.
- **Patch target:** C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/gamemaster/architecture.md. New mirror paths: gamemaster/src-mirror/ReplicatedStorage/Shared/GuideTrailRules.luau and gamemaster/src-mirror/StarterGui/ShipHud/GuideTrail.luau.
=== WAITING ON AIDEN ===
- None (FYI only, not a gate: a smooth-triangle Beam renderer is possible later if Aiden asks after seeing the captures)
PATCHES COMPLETE