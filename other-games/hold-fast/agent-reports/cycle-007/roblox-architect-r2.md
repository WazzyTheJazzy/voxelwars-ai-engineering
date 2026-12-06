=== CYCLE 7 ROUND 2 PATCHES ===
### R1 — header: report path
<<<<<<< FIND
Cycle: 7 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-007/roblox-architect.md
=======
Cycle: 7 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-007/roblox-architect-r2.md
>>>>>>> REPLACE
### R2 — header: task
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE C "Guide trail" for M1: make the tutorial guide as visible as Aiden's reference image (reports/cycle-007/aiden-reference-trail.png) with an on-the-ground arrow trail from the player to the current world target. It is decided from three explored designs and two judgings, folds in LOW #19 and #20, and comes as patches to the cycle-6 document.
=======
Architecture: gamemaster/architecture.md | Task: TYPE C "Guide trail" for M1: make the tutorial guide as visible as Aiden's reference image (reports/cycle-007/aiden-reference-trail.png) with an on-the-ground arrow trail from the player to the current world target. It is decided from three explored designs and two judgings, folds in LOW #19 and #20, and comes as patches to the cycle-6 document. Round 2 (2026-09-26, after the first rendered frames) makes the trail read from the default follow camera and folds the reviewed code into the spec. It counts only chevrons you can see, adds a one-shot look-down tilt on the on-foot tutorial legs, never draws a chevron cut by the screen edge or too close to the camera, and uses opaque 5/3/1 arrowheads.
>>>>>>> REPLACE
### R3 — header: feature
<<<<<<< FIND
Feature: Guide trail. A voxel ground trail of marching Neon chevrons from your feet to the current world target, pink-red to yellow, that rides the ship. The edge arrow yields to it. Bugs #19 and #20 are folded in. 0 place parts (24 client-only runtime parts), 0 remotes, 2 new ModuleScripts.
=======
Feature: Guide trail. A voxel ground trail of marching Neon chevrons from your feet to the current world target, pink-red to yellow, that rides the ship. The edge arrow yields to it. Bugs #19 and #20 are folded in. 0 place parts (24 client-only runtime parts), 0 remotes, 2 new ModuleScripts. Round 2 (0 parts, 0 remotes, 0 new scripts):
- chevrons your avatar hides no longer count as on screen;
- on each on-foot tutorial leg, the camera eases once to a 50° look-down and gives your own angle back at the helm;
- chevrons that are off screen or too close to the camera are not drawn;
- the arrowheads are 5/3/1 and never translucent.
>>>>>>> REPLACE
### R4 — Cycle 7: chevron shape
<<<<<<< FIND
rows 3, 2 and 1 wide, each 1 deep and 0.5 thick. That makes 3x3 studs on the 0.5-stud prop grid.
=======
rows 5, 3 and 1 wide, each 1 deep and 0.5 thick. That makes 5x3 studs on the 0.5-stud prop grid. (Round 2; round 1's 3, 2 and 1 read as a blob from the default camera's grazing angle.)
>>>>>>> REPLACE
### R5 — Cycle 7: no translucent fades
<<<<<<< FIND
with quantised fades at both ends.
=======
and at both ends of the window the rows appear and vanish one at a time, always opaque. (Round 2; round 1's whole-chevron fades read as translucent smears on short routes.)
>>>>>>> REPLACE
### R6 — Cycle 7: the edge arrow yields only to clear chevrons
<<<<<<< FIND
- **The edge arrow yields** (new GuideMode `Trail`) only while the target is ahead of the camera and at least 2 chevrons project on screen.
  - A target behind the camera keeps the cycle-6 edge dock while the trail draws at the feet. Boarding faces the bow, so this is the normal case in step 2.
  - First person, a camera turned to the sky, or no chevron on screen keeps the cycle-6 edge arrow.
=======
- **The edge arrow yields** (new GuideMode `Trail`) only while the target is ahead of the camera and at least 2 chevrons are clear: drawn, on screen and not behind your avatar's screen box. (Round 2; round 1 also counted chevrons your avatar hid.)
  - A target behind the camera keeps the cycle-6 edge dock while the trail draws at the feet. Boarding faces the bow, so this is the normal case in step 2.
  - A camera turned to the sky, or fewer than 2 clear chevrons, keeps the cycle-6 edge arrow. In first person the engine fades your avatar, so every on-screen chevron counts as clear.
>>>>>>> REPLACE
### R7 — Cycle 7: cost, and the reviewer's "still player" note
<<<<<<< FIND
- Per frame: at most 8 chevrons, one BulkMoveTo and at most 8 projections, with no raycast and no allocation.
  - A still player on a moored ship costs nothing.
=======
- Per frame: at most 8 chevrons, one BulkMoveTo and at most 16 projections (round 2: 8 avatar-box corners and 8 chevrons). No raycast, and no allocation beyond the placement CFrames.
  - A still player on a moored ship costs nothing only under reduced motion, through the skip rule. Otherwise the march moves the phase every frame, so the one BulkMoveTo runs every frame, within budget (review round 1 note).
>>>>>>> REPLACE
### R8 — Cycle 7: testability
<<<<<<< FIND
- Render attributes: GuideTrailDrawn, GuideTrailOnScreen and GuideTrailPhase.
=======
- Render attributes: GuideTrailDrawn, GuideTrailOnScreen and GuideTrailPhase, plus GuideTrailClear and GuideTrailHidden from round 2. The camera tilt writes GuideTrailTilt and GuideTrailTiltFrom.
>>>>>>> REPLACE
### R9 — Cycle 7: kill switches
<<<<<<< FIND
- **Kill switch.** Any of these gives exactly the cycle-6 guide: `Balance.Guide.Trail.Enabled = false`, a missing module, or the first trail error (caught and warned once).
=======
- **Kill switch.** Any of these gives exactly the cycle-6 guide: `Balance.Guide.Trail.Enabled = false`, a missing module, or the first trail error (caught and warned once). From round 2, `Guide.Trail.TiltEnabled = false` keeps the trail and never moves the camera.
>>>>>>> REPLACE
### R10 — Cycle 7: the round-2 record
<<<<<<< FIND
- Supersedes the cycle-5 "Decided against: deck chevron trails" (see there).
=======
- Supersedes the cycle-5 "Decided against: deck chevron trails" (see there).

**Round 2 (default camera; 2026-09-26).** The first rendered frames showed a trail close to the reference from a raised camera. From the default follow camera it failed in three ways. The frames are in `gamemaster/reports/cycle-007/`: trail-spawn-default.png, trail-step1-spawn.png, trail-step2-aboard-bow.png, trail-step2-aboard-ramp.png and trail-step8-before-drop.png. This round fixes all three with 0 parts, 0 remotes, no server change and no new script.
- **Failure 1: hidden behind the avatar.**
  - The engine's spawn camera sits 12.5 studs behind your head, 15° down (PlayerModule's INITIAL_CAMERA_ANGLE). On phones the Follow camera swings behind you as you walk.
  - A ground point ahead then projects between your feet and the horizon, inside your avatar's outline:
    - for a default-size avatar, every chevron within about 27 studs, which is the whole 24-stud window;
    - for the 8.4-stud test avatar (4.9 wide with wings, standing on the 1-stud spawn box), all of it.
  - Only the ends of a bending route peeked out.
- **Failure 2: too close to the camera.** When the trail runs toward the camera (in step 2 the helm is behind you), the nearest chevrons filled the bottom of the frame as flat pink and yellow slabs, cut by the screen edge.
- **Failure 3: smears at grazing angles.** On short routes such as the step-8 jump, most chevrons sat in the window-end fades. The 3/2/1 steps are also too shallow to read edge-on.
- **Fix 1: clear chevrons** (GuideTrail).
  - Each frame, your avatar's bounding box is projected to a screen box.
  - A chevron is hidden when its centre lies inside that box and deeper than the box's nearest corner.
  - GuideTrailOnScreen counts only clear chevrons, so the edge arrow comes back when your avatar hides the trail. Round 1 let it yield to chevrons nobody could see.
  - GuideTrailClear and GuideTrailHidden make this measurable.
- **Fix 2: the look-down tilt** (GuideTrail; the on-foot tutorial legs, GuideSteps 1, 2, 5, 6 and 7).
  - Trigger: your avatar hides at least 3 on-screen chevrons for 0.4 s while the camera is still.
  - The camera then eases once per step to 50° down over 0.8 s. That is about the raised view in the first capture, and the trail shows past your head. Predicted at spawn: 6 of 7 chevrons clear past a default avatar, and 3-4 past the test avatar.
  - It changes only the pitch, never the yaw or the zoom. It stops for good the moment you move the camera.
  - When you sit at the helm it eases back to your own pitch, unless you re-aimed it, so the sea and the gates are in view while sailing.
  - It never runs at the helm, in first person, under reduced motion, in VR or with a scripted camera.
- **Fix 3: only chevrons you can see whole.**
  - A chevron is drawn only while its centre is on screen and at least 9 studs in front of the camera.
  - When the target is behind you, the chevron at your feet still points at the camera, and the docked edge arrow says to turn around.
- **Fix 4: opaque 5/3/1 arrowheads.**
  - Rows are 5, 3 and 1 wide (WidthStuds 5, RowNarrowStuds 2), which keeps a clear ▲ outline edge-on.
  - At the window ends the Tip and Base rows appear and vanish one at a time instead of fading, so no chevron is ever translucent.
  - FadeStuds and FadeSteps retire, and GuideTrailRules' `fade` becomes `rowsShown`.
- **Cost.**
  - GuideTrail gains the avatar box, the clear count, the screen rule, per-row visibility, 4 attributes and the tilt. The tilt uses one temporary render binding, only while easing.
  - GuideTrailRules gains `rowsShown`, `tiltEase`, `pitchDeg`, `withPitch` and new validate rules.
  - Guide.Trail goes from 39 to 48 rows.
  - GuideView and GuideRules do not change, and GuideView stays at 187 top-level locals.
  - Per frame: at most 16 projections.
- **Decided against.**
  - **Wider chevrons alone.** From the 15° camera, a wing tip must sit about 3 studs off the path 3 studs ahead and about 8 studs off it 27 studs ahead to clear a 4.9-stud avatar. That means WidthStuds 7-16: a floor stripe a third of the pier wide that still never clears the crest.
  - **A longer window or a later start.** At 15° the test avatar's crest reaches the horizon, so no distance ahead clears it.
  - **Lateral placement.** An offset trail no longer leads to the target, and its offset would have to follow the camera.
  - **A see-through local character** (LocalTransparencyModifier).
    - The engine's TransparencyController also writes it: on zoom, and whenever a part is added, such as accessories loading at spawn.
    - A faded self reads as "hurt" or "ghost" to a young player.
    - It hides the avatar they chose, on the first screen they see.
  - **An AlwaysOnTop Highlight per chevron.** An X-ray trail is painted over your body and through the hull and mast. It is also a new render class outside the voxel rules, which is Aiden's call.
  - **Zooming out.** It needs a Player camera-property write, and at 15° it barely helps: the crest still reaches the horizon.
  - **Humanoid.CameraOffset.** It turns with the character, so the camera swings on every turn.
  - **A held pitch floor.** It would fight every player who looks up. The one-shot tilt yields at once.
  - **Hiding the whole trail while the target is behind the camera.** On a Classic desktop camera you walk toward the helm with the camera still facing the bow, and the chevron at your feet is the only ground cue there.
- **Folded in** (spec wording to match the reviewed code):
  - the detour rule of review round 1 #1, and its three check rows;
  - the on-screen hold of review round 1 #2;
  - the scripter's departures (a)-(i);
  - the reviewer's "still player" note.
- Known LOW items are listed under Risk Areas.
>>>>>>> REPLACE
### R11 — GuideView: mode Trail reads clear chevrons
<<<<<<< FIND
- Off screen but not behind, standing, while `_trail.onScreen` holds (at least Guide.Trail.OnScreenMinChevrons chevrons project on screen this frame): hide the marker and the edge arrow; mode Trail (cycle 7). The chevrons at the feet already show the way.
=======
- Off screen but not behind, standing, while `_trail.onScreen` holds, hide the marker and the edge arrow: mode Trail (cycle 7). The chevrons ahead already show the way.
      - `_trail.onScreen` holds while at least Guide.Trail.OnScreenMinChevrons chevrons are clear this frame: drawn, on screen and not behind your avatar (cycle 7 round 2).
>>>>>>> REPLACE
### R12 — GuideView: round 2 needs no GuideView change
<<<<<<< FIND
- Both calls pass existing values only; no table is built.
=======
- Both calls pass existing values only; no table is built.
    - Round 2 changes no GuideView code. `_trail.onScreen` now carries GuideTrail's clear answer, and the camera tilt lives in GuideTrail, with its own render binding.
>>>>>>> REPLACE
### R13 — GuideTrailRules: purpose
<<<<<<< FIND
It requires only Balance (`Guide.Trail`). It touches no service, instance or clock, and allocates only in `newRoute`, so the playtester table-tests it in Edit (Build Order, "GuideTrailRules check").
=======
It requires only Balance (`Guide.Trail`). It touches no service, instance or clock. It allocates only in `newRoute` and in validate's answer, so the playtester table-tests it in Edit (Build Order, "GuideTrailRules check"). Round 2 adds the pure helpers `rowsShown`, `tiltEase`, `pitchDeg` and `withPitch`.
>>>>>>> REPLACE
### R14 — GuideTrailRules: Route as built (departure e)
<<<<<<< FIND
`Route = { count: number, x: { number }, z: { number }, name: { string }, length: number }`, with capacity Trail.MaxVertices. Vertex 1 is "Feet"; the last vertex is the end, named after the cue target.
=======
`Route = { count: number, x: { number }, z: { number }, name: { string }, seg: { number }, length: number }`, with capacity Trail.MaxVertices. Vertex 1 is "Feet"; the last vertex is the end, named after the cue target.
    - As built, `seg[i]` is the flat length of the segment that ends at vertex i (`seg[1]` = 0), and `length` is their sum.
    - So `setFeet` and `pointAt` allocate nothing and repeat no square root.
>>>>>>> REPLACE
### R15 — GuideTrailRules: level vias as built (departure c)
<<<<<<< FIND
- Ramp → Main: RampFoot only.
=======
- Ramp → Main: RampFoot only.
     - As built, also Main → Ramp: RampFoot, and Upper → Ramp: RampTop. No current target stands on the ramp.
>>>>>>> REPLACE
### R16 — GuideTrailRules: swimRoute drops near vias (departure b)
<<<<<<< FIND
HullSwimPadStuds (vias HullA, HullB).
=======
HullSwimPadStuds (vias HullA, HullB). As built, it then drops vias within ViaReachStuds of the feet and measures, as shipRoute does.
>>>>>>> REPLACE
### R17 — GuideTrailRules: worldRoute drops a near PierEntry (departure b)
<<<<<<< FIND
or fz > PierShoreZ); the end.
=======
or fz > PierShoreZ); the end. As built, it also drops a PierEntry within ViaReachStuds of the feet.
>>>>>>> REPLACE
### R18 — Detour rule: touch slack (departure a) and review round 1 #1
<<<<<<< FIND
Touching an edge counts as clear.
=======
Touching an edge counts as clear.
  - As built (departure a), a segment within TOUCH_STUDS (0.001) of a face only touches it, because HullRoot-space reads carry float noise.
  - The rule below is review round 1 #1, as built.
>>>>>>> REPLACE
### R19 — Detour rule: leaving the pad needs no detour
<<<<<<< FIND
- The travel axis is the segment's larger |delta|.
=======
- No detour when A starts inside the pad (more than TOUCH_STUDS inside every face) and the segment heads away from the part itself.
    - This is `leavesBox`: A's distance to the unpadded box only grows along the segment.
    - A swimmer beside the hull swimming to its ladder, or a player beside the pedestal walking off, goes straight.
  - The travel axis is the segment's larger |delta|.
>>>>>>> REPLACE
### R20 — Detour rule: sideVias and the other side
<<<<<<< FIND
- Insert the near-face corner of the inflated box on that side, unless A is already at or past the near face. Then, if the leg from that corner (or from A) to B still passes through the box, insert the far-face corner.
=======
- `sideVias` builds that side's vias:
    - while A is before the near face: the near-face corner;
    - once A is at or past the near face, but not on that side's face (inside the pad): the exit, straight out to that side's face at A's travel coordinate;
    - then the far-face corner, if the leg from the first via (or from A) to B still passes through the box.
  - If that side cannot reach B clear of the box (B lies across it), the other side is used, when it reaches B clear and its first leg from A keeps clear of the part itself.
  - The near corner or the exit is named `<Name>A`. The far corner is `<Name>B`, even when it is the only via.
>>>>>>> REPLACE
### R21 — Detour rule: pinned rows and sweeps
<<<<<<< FIND
- Each box is detoured at most once per build. A full buffer stops inserting: the trail may then clip a part, but it never errors.
=======
- Each box is detoured at most once per build. A full buffer stops inserting: the trail may then clip a part, but it never errors. No allocation.
  - Three check rows pin the rule:
    - swim beside hull: `Feet>LadderPort`, 15;
    - swim astern: `Feet>HullA>LadderPort`, 52;
    - bow>capstan: `Feet>CapstanA>Capstan`, 13.9.
  - The reviewers' sweeps found 0 legs through the hull in 11630 nearest-ladder swims, and 0 through any obstacle for the five ship targets.
>>>>>>> REPLACE
### R22 — GuideTrailRules: fade becomes rowsShown
<<<<<<< FIND
- `fade(u, uMin, uMax)`: with d = min(u − uMin, uMax − u), level = clamp(ceil(FadeSteps × (1 − d / FadeStuds)), 0, FadeSteps). It returns level / FadeSteps, the transparency.
=======
- `rowsShown(u, uMin, uMax): (boolean, boolean)` (round 2; replaces round 1's `fade`) says whether two rows lie inside [uMin, uMax]:
  - the Tip row, at u − RowStuds;
  - the Base row, at u + RowStuds.
  - The Mid row always lies inside, because `slots` draws only chevrons whose centre is inside.
  - So a chevron enters at the feet end and leaves at the target end one opaque row at a time. Nothing is ever translucent.
>>>>>>> REPLACE
### R23 — GuideTrailRules: tilt helpers
<<<<<<< FIND
This is the obstacle rule; any drop is accepted.
=======
This is the obstacle rule; any drop is accepted.
- Tilt helpers (round 2), used by GuideTrail's camera tilt:
  - `tiltEase(t)`: smoothstep, t²(3 − 2t), with t clamped to [0, 1].
  - `pitchDeg(look: Vector3): number` = deg(asin(clamp(−look.Y, −1, 1))). Positive looks down.
  - `withPitch(look: Vector3, pitchDeg: number): Vector3`: the unit vector with look's yaw at that downward pitch, flat.Unit × cos + (0, −sin, 0). A look whose flat part is under 1e-6 comes back unchanged.
>>>>>>> REPLACE
### R24 — validate: keys and as-built number rules (departure d)
<<<<<<< FIND
- a missing or mistyped Guide.Trail key;
=======
- a missing or mistyped Guide.Trail key (48 rows from round 2);
  - as built: a count, size or divisor that is not above 0. These are the POSITIVE_KEYS; round 2 adds RowNarrowStuds, TiltPitchDeg, TiltSeconds, TiltHiddenChevrons, TiltInputDeg and TiltKeepDeg to them;
  - as built: a count that is not whole (Chevrons, ColorSteps, OnScreenMinChevrons, MaxVertices, TiltHiddenChevrons);
>>>>>>> REPLACE
### R25 — validate: the tip row keeps a cell
<<<<<<< FIND
- WidthStuds ≤ 2;
=======
- WidthStuds − 2 × RowNarrowStuds < 0.5, so the Tip row keeps at least one prop cell (round 2; round 1 checked WidthStuds ≤ 2);
>>>>>>> REPLACE
### R26 — validate: grid keys
<<<<<<< FIND
- WidthStuds, RowStuds or ThickStuds off the 0.5 grid;
=======
- WidthStuds, RowNarrowStuds, RowStuds or ThickStuds off the 0.5 grid;
>>>>>>> REPLACE
### R27 — validate: as-built and round-2 rules
<<<<<<< FIND
- an empty ObstacleNames, or a non-string entry in it.
=======
- an empty ObstacleNames, or a non-string entry in it;
  - as built: MaxVertices < 5;
  - round 2:
    - NearCameraStuds, TiltDelaySeconds or TiltMinZoomStuds below 0;
    - a TiltSteps entry that is not a whole number in 1..8;
    - TiltPitchDeg at 75 or more (the engine camera clamps pitch at 80°);
    - TiltKeepDeg < TiltInputDeg;
    - TiltHiddenChevrons > Chevrons.
>>>>>>> REPLACE
### R28 — GuideTrail: what it writes
<<<<<<< FIND
It writes only its own parts and the GuideTrail* attributes on GuideLayer. It fires nothing, and reads replicated state and the parts GuideView hands it.
=======
It writes only its own parts and the GuideTrail* attributes on GuideLayer. From round 2 it also writes `workspace.CurrentCamera.CFrame`, but only inside a camera-tilt ease. It fires nothing. It reads replicated state, the camera, and the parts GuideView hands it.
>>>>>>> REPLACE
### R29 — GuideTrail: half-streamed shape (departure f)
<<<<<<< FIND
- A Ship frame without a complete shape: "Hidden", route "NoShape". A route longer than MaxRouteStuds: "Hidden", route "TooFar".
=======
- A Ship frame without a complete shape: "Hidden", route "NoShape".
       - As built (departure f), the shape is also incomplete when its ramp, quarterdeck or obstacle boxes fall more than 0.05 studs outside the hull box (a half-streamed ship). It is read again next tick.
     - A route longer than MaxRouteStuds: "Hidden", route "TooFar".
>>>>>>> REPLACE
### R30 — GuideTrail: attribute timing (h, i) and the tick's avatar box
<<<<<<< FIND
- GuideTrailEndLocal: the HullRoot-local end, Ship frame only; removed otherwise.
=======
- GuideTrailEndLocal: the HullRoot-local end, Ship frame only; removed otherwise.
     - As built (departures h and i):
       - GuideTrailStart, GuideTrailEnd and GuideTrailEndLocal are written at once when the route changes, then at Guide.AttributeHz.
       - With no route, GuideTrailRoute is "" (or NoShape or TooFar) and GuideTrailCount is 0.
       - GuideTrailPolyline, GuideTrailStart, GuideTrailEnd and GuideTrailEndLocal are then removed. GuideTrailLength is kept, for TooFar only.
  5. **Avatar box and tilt (round 2).**
     - While Shown, `character:GetBoundingBox()` (character = root.Parent) gives 8 corners. They are stored in root space, in a preallocated 8-entry array.
     - The Humanoid is cached when the root changes.
     - The tilt reads snapshot.step (the snapshot type gains `step: number?`) and sets its eligibility for this tick. At the helm it restores a tilted camera (see Camera tilt).
>>>>>>> REPLACE
### R31 — GuideTrail: per-row visibility
<<<<<<< FIND
- Color = palette[band] and Transparency = fade, each written only when it changes.
  - Slots beyond count take Transparency 1 and keep their CFrame.
=======
- Color = palette[band], written only when it changes.
    - The window rows (round 2; round 1 wrote Transparency = fade): Mid always, and Tip and Base by `rowsShown`.
  - Slots beyond count keep their CFrame and show no row.
  - Every row's Transparency is 0 or 1, written on change. A row shows only while both hold: its window flag, and its chevron's screen flag (Visibility, below).
>>>>>>> REPLACE
### R32 — GuideTrail: BulkMoveTo as built, visibility, clear count, hold
<<<<<<< FIND
- One `workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)` moves the preallocated 24-entry arrays. It is skipped when the phase, the HullRoot CFrame (Ship frame) and the feet are unchanged since the last move.
  - onScreen: project the drawn Mid rows from the feet end outward with `camera:WorldToScreenPoint`. A row counts when its visible flag is true and `GuideRules.isOnScreen((x − layer.x) / layer.width, (y − layer.y) / layer.height, false)` holds. Stop at OnScreenMinChevrons.
  - (R) attributes: GuideTrailDrawn (slots with Transparency < 1) and GuideTrailOnScreen, on change; GuideTrailPhase, to 2 decimals, at AttributeHz.
  - No FindFirstChild, GetTagged, raycast, Instance, table or string creation per frame. The body sits inside `debug.profilebegin("HoldFastGuideTrail")`.
=======
- One `workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)` moves the preallocated 24-entry arrays. It is skipped when the phase, the HullRoot CFrame (Ship frame) and the feet are unchanged since the last move.
    - As built (departure g), it runs in pcall. The first error warns once, and the parts are then placed one by one for the rest of the session.
  - **Visibility (round 2).** It runs every frame, after placement.
    - **Avatar box.** The tick's 8 root-space corners are placed by this frame's `root.CFrame` and projected with `camera:WorldToScreenPoint`.
      - They give a screen box (the min and max x and y) and the box's nearest depth.
      - If any corner's depth is under Guide.NearClipStuds, there is no box. That covers first person, where the engine fades your avatar, and a camera inside the avatar.
    - **Screen flag.** Each chevron in the window is projected at its Mid row.
      - Its screen flag holds while that point is visible (in front of the camera and inside the viewport) and its depth is at least NearCameraStuds.
      - Otherwise all its rows hide. A chevron under or beside the camera, or cut by the screen edge, is never drawn.
    - **On screen.** A shown chevron is on screen when `GuideRules.isOnScreen((x − layer.x) / layer.width, (y − layer.y) / layer.height, _st.onScreen)` holds. Once the trail counts as on screen, the leave margin applies (review round 1 #2).
    - **Clear.** A chevron is clear when it is on screen and not hidden. Hidden means its centre is inside the avatar's screen box and deeper than the box's nearest depth.
    - **onScreen** = clear ≥ OnScreenMinChevrons. This is what GuideView's mode Trail reads.
      - Once true, it holds for one MarchSeconds after the count drops (`lastOnScreenAt`, reset by hide()).
      - So a chevron crossing the screen edge, leaving the window or slipping behind your avatar cannot blink the edge arrow (review round 1 #2).
    - Then the tilt trigger runs (Camera tilt), with hidden = on screen − clear.
  - (R) attributes, each written on change:
    - GuideTrailDrawn: chevrons with a row shown;
    - GuideTrailOnScreen;
    - GuideTrailClear: the clear count;
    - GuideTrailHidden: on screen − clear.
    - GuideTrailPhase is written to 2 decimals at AttributeHz.
  - No FindFirstChild, GetTagged, raycast, Instance, table or string creation per frame, and at most 16 projections (8 corners, 8 chevrons). The body sits inside `debug.profilebegin("HoldFastGuideTrail")`.
>>>>>>> REPLACE
### R33 — GuideTrail: hide and destroy
<<<<<<< FIND
- `hide()`: every part to Transparency 1 (on change), GuideTrailDrawn 0, GuideTrailOnScreen false.
- `destroy()`: destroys the folder. The cell caches stay.
=======
- `hide()`:
  - sets every part to Transparency 1 (on change);
  - sets GuideTrailDrawn, GuideTrailClear and GuideTrailHidden to 0, and GuideTrailOnScreen to false;
  - resets the on-screen hold;
  - never stops a tilt ease.
- `destroy()`:
  - destroys the folder (the cell caches stay);
  - unbinds a running tilt ease;
  - resets the tilt to Idle, ready for a tutorial restart.
>>>>>>> REPLACE
### R34 — GuideTrail: row sizes
<<<<<<< FIND
(WidthStuds − 1, …) and (WidthStuds − 2, …).
=======
(WidthStuds − RowNarrowStuds, …) and (WidthStuds − 2 × RowNarrowStuds, …): 5, 3 and 1 at the defaults (round 2).
>>>>>>> REPLACE
### R35 — GuideTrail: fallback as built, and the camera tilt
<<<<<<< FIND
- Fallback: if BulkMoveTo on Camera children misbehaves in the first play session, write the drawn slots' CFrames part by part.
=======
- Fallback (as built, departure g): if BulkMoveTo throws, it warns once and writes the CFrames part by part for the rest of the session.
- **Camera tilt (round 2).** On each on-foot tutorial leg, the camera looks down once, so the trail shows past your head from the default camera. It is handed back at the helm.
  - **State.** One table, `_tilt`, holds: state, step, eligible, tiltedStep, hiddenSince, lastSeenPitch, fromPitch, easeFrom, easeTo, startedAt, lastWritten and the bound camera.
    - GuideTrailTilt mirrors the state on change: Idle, Tilting, Tilted, Restoring, Done or Off. start writes Idle, or Off when TiltEnabled is false.
    - GuideTrailTiltFrom is the pitch a tilt started from, to 1 decimal.
  - **Eligible** (update, each tick while Shown) when all hold:
    - TiltEnabled;
    - the state is not Off, and no ease runs;
    - snapshot.step is in TiltSteps and is not tiltedStep;
    - the trail is a standing trail, not the swim route.
    - A step change clears hiddenSince.
  - **Trigger** (render, every frame while eligible). Let pitch = `pitchDeg(camera.CFrame.LookVector)`. All of these must hold, and hiddenSince restarts whenever one fails or a frame is skipped:
    1. not reducedMotion, and `UserInputService.VREnabled` false (read in start);
    2. camera.CameraType is Custom, and camera.CameraSubject is your Humanoid;
    3. the camera is at least TiltMinZoomStuds from camera.Focus (not first person);
    4. pitch < TiltPitchDeg − TiltInputDeg (not already looking down that far);
    5. |pitch − lastSeenPitch| ≤ TiltInputDeg (you are not tilting the camera yourself);
    6. hidden ≥ TiltHiddenChevrons.
    - After TiltDelaySeconds in a row:
      - fromPitch = easeFrom = lastWritten = pitch, and easeTo = TiltPitchDeg;
      - startedAt = now, and tiltedStep = step;
      - GuideTrailTiltFrom = pitch;
      - the state becomes Tilting, and the ease is bound.
  - **Ease.** `RunService:BindToRenderStep("HoldFastGuideTilt", Enum.RenderPriority.Camera.Value + 2, ease)`.
    - The binding runs after the engine camera (Camera) and after the guide's own step (Camera + 1), so the order is fixed. The ▼ marker lags the tilt by one frame, for 0.8 s.
    - The body runs in pcall. Each frame:
      - **Stop** (unbind; state Done) when any of these holds:
        - workspace.CurrentCamera is not the bound camera;
        - trigger check 2 or 3 fails;
        - |pitchDeg(look) − lastWritten| > TiltInputDeg. That means you moved the camera, and it is yours from then on.
      - t = (now − startedAt) / TiltSeconds, and pitch = easeFrom + (easeTo − easeFrom) × `tiltEase(t)`.
      - focus = camera.Focus.Position; distance = (camera.CFrame.Position − focus).Magnitude; look = `withPitch(camera.CFrame.LookVector, pitch)`; camera.CFrame = CFrame.lookAt(focus − look × distance, focus).
        - The yaw, the zoom and the occlusion pull-in stay the engine's.
        - The engine camera starts each frame from CurrentCamera.CFrame.LookVector (PlayerModule, BaseCamera.GetCameraLookVector), so the pitch stays after the ease.
        - The touch Follow camera turns only the yaw.
      - lastWritten = pitch.
      - At t ≥ 1: unbind. The state becomes Tilted after a tilt, or Done after a restore.
      - **On an error:** unbind, set the state to Off for the session, and warn once ("GuideTrail: camera tilt dropped: …"). The trail and the guide carry on.
  - **Restore** (update, at the tick), when the state is Tilted and snapshot.atHelm:
    - If |pitch − lastWritten| ≤ TiltKeepDeg (you did not re-aim), ease from the current pitch back to fromPitch; the state becomes Restoring.
      - Under reduced motion (as render last saw it), this is one write, and the state becomes Done.
    - Otherwise the state becomes Done, and the camera stays as you set it.
    - So the tilt never outlives the walk to the wheel.
  - **Lifecycle.**
    - destroy() unbinds and resets to Idle, with no tiltedStep.
    - hide() never stops an ease.
    - A respawn gets the engine's 15° spawn camera, and that step's tilt is spent.
  - **Writes:** only `workspace.CurrentCamera.CFrame`, only inside the ease, after the engine camera in that frame. Never CameraType, CameraSubject, Focus, FieldOfView, the zoom, or any Player or UserGameSettings camera property.
>>>>>>> REPLACE
### R36 — Config: 5/3/1 arrowhead
<<<<<<< FIND
| Guide.Trail.WidthStuds / RowStuds / ThickStuds [M1] | number | 3 / 1 / 0.5 | GuideTrail, GuideTrailRules | the stepped ▲: rows WidthStuds, −1 and −2 wide (3/2/1), each RowStuds deep and ThickStuds thick, on the 0.5-stud prop grid; about 50 pt wide near the feet on a 390-pt landscape phone |
=======
| Guide.Trail.WidthStuds / RowNarrowStuds / RowStuds / ThickStuds [M1] | number | 5 / 2 / 1 / 0.5 | GuideTrail, GuideTrailRules | the stepped ▲: rows WidthStuds, WidthStuds − RowNarrowStuds and WidthStuds − 2 × RowNarrowStuds wide (5/3/1; round 2, was 3/2/1), each RowStuds deep and ThickStuds thick, on the 0.5-stud prop grid. The 1-stud steps keep an arrow outline when seen edge-on from the default camera. About 75 pt wide near the feet on a 390-pt landscape phone |
>>>>>>> REPLACE
### R37 — Config: fades retire
<<<<<<< FIND
| Guide.Trail.MarchSeconds / FadeStuds / FadeSteps / ColorSteps [M1] | number | 0.9 / 1.5 / 3 / 6 | GuideTrailRules, GuideTrail | one pitch per ▼ hop (BobPeriodSeconds), about 3.9 studs/s; window-end fades in 4 transparency levels; 6 stepped colour bands from pink-red at the feet to yellow |
=======
| Guide.Trail.MarchSeconds / ColorSteps [M1] | number | 0.9 / 6 | GuideTrailRules, GuideTrail | one pitch per ▼ hop (BobPeriodSeconds), about 3.9 studs/s; 6 stepped colour bands from pink-red at the feet to yellow. Round 2 retires FadeStuds and FadeSteps: rows clip at the window ends (`rowsShown`), so no chevron is ever translucent |
>>>>>>> REPLACE
### R38 — Config: obstacle pad wording
<<<<<<< FIND
| Guide.Trail.ObstaclePadStuds / HullSwimPadStuds [M1] | number | 2 / 3 | GuideTrailRules | half the chevron width plus 0.5; swim routes stay 3 off the hull |
=======
| Guide.Trail.ObstaclePadStuds / HullSwimPadStuds [M1] | number | 2 / 3 | GuideTrailRules | the clearance a ship route keeps from an obstacle part. It cannot grow: the helm stand point (0, 24) sits on the pedestal's padded face. Since round 2's 5-wide chevrons, a wing tip can pass up to 0.5 into a padded part's face; this is visual only (Risk Areas, known LOW). Swim routes stay 3 off the hull, 0.5 clear of a wing tip |
>>>>>>> REPLACE
### R39 — Config: clear count, near-camera rule, tilt rows
<<<<<<< FIND
| Guide.Trail.OnScreenMinChevrons / MaxVertices [M1] | number | 2 / 10 | GuideTrail, GuideTrailRules | the edge arrow yields only while this many chevrons project on screen; the route buffer size |
=======
| Guide.Trail.OnScreenMinChevrons / MaxVertices [M1] | number | 2 / 10 | GuideTrail, GuideTrailRules | the edge arrow yields only while this many chevrons are clear: drawn, on screen and not behind your avatar's screen box (round 2); the route buffer size |
| Guide.Trail.NearCameraStuds [M1] | number | 9 | GuideTrail, GuideTrailRules | a chevron is drawn only while its centre is on screen and at least this deep in front of the camera. With the default camera 12.5 studs from your head, that keeps the chevron at your feet and drops the slabs under the camera (round 2) |
| Guide.Trail.TiltEnabled [M1] | boolean | true | GuideTrail | kill switch for the look-down tilt only (round 2). False keeps the trail and fixes 1, 3 and 4 (clear chevrons, the near-camera rule, the arrowheads) and never moves the camera |
| Guide.Trail.TiltSteps [M1] | {number} | {1, 2, 5, 6, 7} | GuideTrail, GuideTrailRules | the GuideSteps whose standing trail may tilt the camera, once each: Board, TakeHelm, WalkUnderWay, DropAnchor and Overboard. These are all the on-foot legs, and each ends at the helm, where the pitch is handed back |
| Guide.Trail.TiltPitchDeg / TiltSeconds / TiltDelaySeconds [M1] | number | 50 / 0.8 / 0.4 | GuideTrail, GuideTrailRules | the tilt eases the camera to 50° down over 0.8 s (smoothstep), once the avatar has hidden the trail for 0.4 s with the camera still. At spawn, 50° keeps 3-4 of 7 chevrons clear past the 8.4-stud test avatar (45° keeps 2-3) and 6 past a default avatar. The raised capture Aiden saw is about 53°. validate keeps the pitch under 75 (the engine clamps pitch at 80°) |
| Guide.Trail.TiltHiddenChevrons [M1] | number | 3 | GuideTrail, GuideTrailRules | the trigger: at least this many on-screen chevrons hidden behind your avatar. At the 15° spawn camera that is 4 for a default avatar and 6-7 for the test avatar. It is 0-1 when the trail runs toward the camera or across the view |
| Guide.Trail.TiltInputDeg / TiltKeepDeg / TiltMinZoomStuds [M1] | number | 0.75 / 3 / 2 | GuideTrail, GuideTrailRules | a pitch change the tilt did not write is the player's, and the ease stops for good. At the helm, the pitch is restored only while it is within 3° of where the tilt left it. There is no tilt with the camera within 2 studs of Focus (first person; the engine fades the avatar under 2) |
>>>>>>> REPLACE
### R40 — voxel exception: the new rows
<<<<<<< FIND
rows 3×1, 2×1 and 1×1 studs, 0.5 thick
=======
rows 5×1, 3×1 and 1×1 studs (round 2; round 1 was 3/2/1), 0.5 thick, always opaque
>>>>>>> REPLACE
### R41 — UI Brief: trail rules
<<<<<<< FIND
- The EdgeArrow yields to it only while the target is ahead and at least 2 chevrons are on screen. A target behind the camera keeps the edge dock.
=======
- The EdgeArrow yields to it only while the target is ahead and at least 2 chevrons are clear: drawn, on screen and not behind your avatar (cycle 7 round 2). A target behind the camera keeps the edge dock.
    - A chevron is drawn only while its centre is on screen and at least 9 studs in front of the camera, so the trail never fills the bottom of the frame with slabs. Its rows are always opaque (round 2).
    - **Look-down tilt (round 2).**
      - On the on-foot tutorial legs (Guide.Trail.TiltSteps), when your avatar hides the trail, the camera eases once to 50° down so the trail shows past your head.
      - It eases back to your own pitch when you take the helm.
      - It never takes the yaw. It never runs at the helm, in first person, under reduced motion or with a scripted camera, and it stops the moment you move the camera.
      - No GuiObject changes. The ui-designer judges TiltPitchDeg and the arrowheads on the captures.
>>>>>>> REPLACE
### R42 — Script Modifications: cycle 7 round 2
<<<<<<< FIND
**Cycle 7** (M1 guide trail; CURRENTLY = the cycle-6 as-built mirror, 18 scripts).
=======
**Cycle 7 round 2** (the default-camera fix; CURRENTLY = the cycle-7 mirror after review round 2, 20 scripts: GuideTrailRules 744 lines, GuideTrail 1143).
- **Balance.**
  - CHANGE:
    - Guide.Trail loses FadeStuds and FadeSteps.
    - It gains RowNarrowStuds, NearCameraStuds and the 9 Tilt rows: TiltEnabled, TiltSteps, TiltPitchDeg, TiltSeconds, TiltDelaySeconds, TiltHiddenChevrons, TiltInputDeg, TiltKeepDeg and TiltMinZoomStuds. Each row is commented.
    - WidthStuds goes from 3 to 5.
    - Guide.Trail becomes 48 keys; Guide stays at 47.
  - EDGE CASES: TiltSteps is deep-frozen, like ObstacleNames.
- **GuideTrailRules.**
  - CHANGE:
    - KEY_TYPES, POSITIVE_KEYS, INTEGER_KEYS and GRID_KEYS follow the rows;
    - the round-2 validate rules;
    - `fade` becomes `rowsShown`;
    - `tiltEase`, `pitchDeg` and `withPitch` are new.
    - Routes, detours, window, slots, band and settle stay byte-identical.
  - READS: Balance.Guide.Trail.
  - EDGE CASES: withPitch returns a vertical look unchanged; tiltEase clamps t.
- **GuideTrail.**
  - CHANGE:
    - the snapshot type gains `step`;
    - the tick's avatar box (8 root-space corners and the cached Humanoid);
    - per-row visibility: the window rows from `rowsShown`, plus the screen rule;
    - row sizes from RowNarrowStuds; the ROW_WIDTH_STEP_STUDS constant goes;
    - countOnScreen becomes the clear count, keeping the as-built margin and hold;
    - GuideTrailClear, GuideTrailHidden, GuideTrailTilt and GuideTrailTiltFrom;
    - the `_tilt` table: the trigger in render, the ease in a temporary `HoldFastGuideTilt` binding at Camera+2, and the restore in update;
    - destroy unbinds.
  - READS (added):
    - snapshot.step;
    - `camera.CameraType`, `CameraSubject`, `Focus` and `CFrame`;
    - `UserInputService.VREnabled` (once, in start);
    - the character's bounding box, at the tick.
  - EDGE CASES:
    - first person, or a camera inside the avatar: no box, every on-screen chevron is clear, and there is no tilt;
    - a scripted camera or another CameraSubject: no tilt and no restore;
    - the player moves the camera mid-ease, or the CurrentCamera is replaced: the ease stops (Done);
    - a tilt error: unbind, Off for the session, warn once. The trail and the guide carry on;
    - reduced motion: no tilt. A restore still owed from before the toggle is one write;
    - respawn: the new root re-caches the Humanoid, the engine resets the camera to 15°, and that step's tilt is spent;
    - a target behind the camera: the chevron at your feet that points at the camera stays, and the ones under the camera go.
- **Unchanged:** GuideView, GuideRules, HudController and every other script.
  - GuideView keeps 187 top-level locals. Its `_trail.onScreen` now carries the clear answer.
  - The scripter reports GuideView's and GuideRules' djb2 equal to the review round 2 values.

**Cycle 7** (M1 guide trail; CURRENTLY = the cycle-6 as-built mirror, 18 scripts).
>>>>>>> REPLACE
### R43 — Build Order: M1 trail round 2
<<<<<<< FIND
7. **Game Master:** move #19 and #20 to FIXED with the evidence, and put the captures in the cycle report for Aiden's review.
=======
7. **Game Master:** move #19 and #20 to FIXED with the evidence, and put the captures in the cycle report for Aiden's review.

**M1 trail round 2 (cycle 7, C-SYSTEMIC; the default-camera fix; 0 place parts)**
0. **Game Master:** before any (R) check, bring Studio to the front (computer-use `open_application` "Roblox Studio"), then confirm with the Render snippet that the Client's RenderStepped is above 0.
   - The tilt, the screen rule and every clear count run in render steps.
   - The cycle-7 ui-designer and playtester sessions drew no frames.
1. **world-builder:** nothing to build. Workspace stays at 156 BaseParts.
2. **luau-scripter:** Balance, then GuideTrailRules, then GuideTrail (Script Modifications, cycle 7 round 2). GuideView, GuideRules and the other 15 scripts stay byte-identical. Verify:
   - The GuideTrailRules check (with the round-2 rows) and the GuideRules check both return `0 failed`, and both validate() lists are empty.
   - On a patched Balance clone, validate reports exactly one line for each of these: TiltSteps {0}, TiltPitchDeg 80, TiltKeepDeg 0.5, TiltHiddenChevrons 9, RowNarrowStuds 2.25, WidthStuds 4.
   - Extend the round-1 Edit exercise:
     - every part's Transparency is 0 or 1;
     - chevrons show 3 rows, 2 rows, or none;
     - with the Edit camera turned away, every chevron hides.
   - In a play session with Studio in front, at spawn with no camera input:
     - GuideTrailTilt goes Idle → Tilting → Tilted within 3 s;
     - the camera pitch is 50 ± 1.5;
     - GuideTrailClear is ≥ 3.
3. **luau-reviewer.** Focus:
   - The camera write: only `workspace.CurrentCamera.CFrame`, and only inside the bound ease at Camera+2. Never any other camera property.
   - The guards:
     - once per GuideStep in TiltSteps, and only on standing trails;
     - reduced motion, VR, first person, a scripted camera, and a camera following anyone else;
     - the input cancel;
     - the restore, only at the helm and within TiltKeepDeg.
   - The binding is unbound on every path: end, cancel, guard, error and destroy.
   - Per frame: at most 16 projections, no Instance, table or string creation, and GetBoundingBox only at the tick.
   - GuideTrailOnScreen counts clear chevrons, with the as-built margin and hold, and has one writer.
   - No Transparency strictly between 0 and 1 anywhere in GuideTrail.
   - GuideView is byte-identical.
4. **ui-designer:** judge the round-2 captures from steps 1, 2, 6 and 8, beside aiden-reference-trail.png and the cycle-7 default-camera captures.
   - Does the trail read at a glance?
   - Do far chevrons sit under the Toast or CompassBar band?
   - Is 50° too top-down?
   - Do the 5/3/1 arrowheads read?
   - Add 844x390 if the device emulator can be set.
   - Propose TiltPitchDeg in 45..55. Below 50, the test avatar keeps fewer than 3 chevrons clear at spawn. WidthStuds or NearCameraStuds may be proposed too.
   - No instance change.
5. **roblox-playtester:**
   - Test 2: both modules have substance.
   - Test 6: Guide.Trail has 48 keys at the Config defaults, with no FadeStuds or FadeSteps, and both checks return `0 failed`.
   - Test 7: 156 BaseParts and no GuideTrail folder in Edit.
   - Test 8: clean boot and no GuideTrail warning. With RenderStepped above 0, GuideTrailTilt reaches Tilted within 3 s at spawn.
6. **computer-player:** the walkthrough with the round-2 reads (Trail checks, the Visibility and Camera yaw snippets, the Trail table). Move the camera only with the Camera yaw snippet at step 2.
   - **Pass lines** (measurable, default camera, the test avatar):
     - **Step 1** (spawn, no camera input): within 3 s, tilt=Tilted, from 15 ± 2 and pitch 50 ± 1.5.
       - The Visibility snippet reads clear ≥ 3 in at least 2 of 3 reads taken 0.3 s apart, each within 1 of aClear, with translucent=0 and offScreen=0.
       - Mode is Trail or OnTarget. Take a screen_capture.
     - **Step 2** (aboard at (0, 8, 5)):
       - Facing the bow: mode Edge, hidden=0, offScreen=0. Take a screen_capture.
       - Run the Camera yaw snippet toward the helm (yawToTarget ≤ 5). Expect pitch 50 ± 1.5, and clear ≥ 2 in at least 2 of 3 reads. Take a screen_capture.
       - Run the Camera yaw snippet toward the bow, to hand the camera back.
     - **Steps 3, 7 and 10** (seated at the helm): within 1.5 s of AtHelm, tilt=Done and the pitch is within 2 of `from`.
     - **Step 6** (before the walk): within 3 s of leaving the helm, tilt=Tilted, and clear ≥ 2 in at least 2 of 3 reads. Take a screen_capture.
     - **Step 8** (before the drop): translucent=0 and drawn ≥ 1. Take a screen_capture.
     - **Every read:** `bad=` holds neither `tilt@helm` nor `trail+edge`.
   - A failed pass line is a MEDIUM trail issue; attach the reads.
   - `Guide.Trail.TiltEnabled = false` removes the tilt and keeps the other three fixes.
7. **Game Master:** put the round-2 captures from steps 1, 2 and 8 in the cycle report, beside trail-spawn-default.png, trail-step2-aboard-ramp.png, trail-step8-before-drop.png and aiden-reference-trail.png, with the camera-tilt note for Aiden (WAITING ON AIDEN).
>>>>>>> REPLACE
### R44 — GuideTrailRules check: the reviewer's three rows
<<<<<<< FIND
T.swimRoute(r, shape, 0, -50, lx, lz, "LadderPort")
expect("swim", "Feet>HullA>LadderPort", 54.8)
=======
T.swimRoute(r, shape, 0, -50, lx, lz, "LadderPort")
expect("swim", "Feet>HullA>LadderPort", 54.8)
T.swimRoute(r, shape, -12.5, 15, lx, lz, "LadderPort")
expect("swim beside hull", "Feet>LadderPort", 15)
T.swimRoute(r, shape, 5, 34, lx, lz, "LadderPort")
expect("swim astern", "Feet>HullA>LadderPort", 52)
T.shipRoute(r, shape, -9, -16.5, cx, cz, nil, "Capstan")
expect("bow>capstan", "Feet>CapstanA>Capstan", 13.9)
>>>>>>> REPLACE
### R45 — GuideTrailRules check: rows instead of fades
<<<<<<< FIND
if T.band(31, 7, 31) ~= 1 or T.band(7, 7, 31) ~= 6 or T.fade(19, 7, 31) ~= 0 or T.fade(31, 7, 31) ~= 1 then table.insert(fails, "band/fade") end
=======
local tipMid, baseMid = T.rowsShown(19, 7, 31)
local tipFeet, baseFeet = T.rowsShown(30.5, 7, 31)
local tipEnd, baseEnd = T.rowsShown(7.5, 7, 31)
if T.band(31, 7, 31) ~= 1 or T.band(7, 7, 31) ~= 6 or not (tipMid and baseMid and tipFeet and not baseFeet and not tipEnd and baseEnd) then table.insert(fails, "band/rows") end
>>>>>>> REPLACE
### R46 — GuideTrailRules check: tilt helpers
<<<<<<< FIND
local problems = T.validate()
=======
local down = T.withPitch(Vector3.new(0, -0.26, -0.97).Unit, 50)
local turned = T.withPitch(Vector3.new(0.6, -0.1, -0.8).Unit, 40)
if not (math.abs(T.pitchDeg(down) - 50) < 1e-4 and math.abs(down.X) < 1e-6 and down.Z < 0 and math.abs(down.Magnitude - 1) < 1e-6
	and math.abs(T.pitchDeg(turned) - 40) < 1e-4 and math.abs(turned.X / turned.Z + 0.75) < 1e-6) then table.insert(fails, "withPitch") end
if not (T.tiltEase(0) == 0 and T.tiltEase(1) == 1 and math.abs(T.tiltEase(0.5) - 0.5) < 1e-9 and math.abs(T.tiltEase(0.25) - 0.15625) < 1e-9
	and T.tiltEase(2) == 1 and T.tiltEase(-1) == 0) then table.insert(fails, "tiltEase") end
local problems = T.validate()
>>>>>>> REPLACE
### R47 — Trail checks: round-2 reads
<<<<<<< FIND
- These are (R): GuideTrailDrawn, GuideTrailOnScreen and GuideTrailPhase, the part checks (near, colours, buried, floating), mode Trail and the ride probe.
=======
- These are (R): GuideTrailDrawn, GuideTrailOnScreen and GuideTrailPhase, the part checks (near, colours, buried, floating), mode Trail and the ride probe.
    - From round 2, these are also (R): GuideTrailClear, GuideTrailHidden, GuideTrailTilt, the camera pitch, and everything the Visibility snippet reads.
    - The tilt runs in a render step, so a Studio that draws no frames never tilts.
  - **Round 2.** With every Guide read, also run the Visibility snippet (Client) and compare it with the Trail table.
    - Leave the camera alone: the default camera is what is under test.
    - The only camera move is the Camera yaw snippet at step 2. It is a designed test transport, like the steering chunk, so report its use.
    - The Visibility snippet computes the clear count on its own, from the character's bounding box and the drawn Mid rows. It checks GuideTrailClear rather than trusting it.
>>>>>>> REPLACE
### R48 — Guide snippet: tilt@helm
<<<<<<< FIND
if e.Visible and a.GuideTrailOnScreen == true and not behind then table.insert(bad, "trail+edge") end
=======
if e.Visible and a.GuideTrailOnScreen == true and not behind then table.insert(bad, "trail+edge") end
if a.GuideTrailTilt == "Tilting" and lp:GetAttribute("AtHelm") == true then table.insert(bad, "tilt@helm") end
>>>>>>> REPLACE
### R49 — Guide snippet: format fields
<<<<<<< FIND
drawn=%s tos=%s",
=======
drawn=%s tos=%s clr=%s tilt=%s",
>>>>>>> REPLACE
### R50 — Guide snippet: format arguments
<<<<<<< FIND
tostring(a.GuideTrailDrawn), tostring(a.GuideTrailOnScreen))
=======
tostring(a.GuideTrailDrawn), tostring(a.GuideTrailOnScreen), tostring(a.GuideTrailClear), tostring(a.GuideTrailTilt))
>>>>>>> REPLACE
### R51 — Visibility and Camera yaw snippets
<<<<<<< FIND
| Step | GuideStep | GuideCue, in order | Also expect |
=======
Visibility snippet (Client, (R); cycle 7 round 2).
- It projects your character's bounding box and every drawn Mid row, the way GuideTrail does.
- `clear` counts the rows on screen (0.04..0.96 of GuideLayer) that are not inside the box's screen rectangle at a greater depth than its nearest corner.
- `offScreen` counts drawn rows whose centre is off screen or nearer than NearCameraStuds; it should read 0.
- `translucent` counts parts with a Transparency strictly between 0 and 1; it should read 0.
- `from` is the pitch the last tilt started from.
```lua
local lp = game:GetService("Players").LocalPlayer
local Trail = require(game:GetService("ReplicatedStorage").Shared.Config.Balance).Guide.Trail
local cam = workspace.CurrentCamera
local layer = lp.PlayerGui.ShipHud.GuideLayer
local a = layer:GetAttributes()
local look = cam.CFrame.LookVector
local head = string.format("tilt=%s from=%s pitch=%.1f dist=%.1f mode=%s aClear=%s aHidden=%s",
	tostring(a.GuideTrailTilt), tostring(a.GuideTrailTiltFrom), math.deg(math.asin(-look.Y)),
	(cam.CFrame.Position - cam.Focus.Position).Magnitude, tostring(a.GuideMode), tostring(a.GuideTrailClear),
	tostring(a.GuideTrailHidden))
local folder = cam:FindFirstChild("GuideTrail")
local character = lp.Character
if not (folder and character) then return head .. " no trail" end
local cf, size = character:GetBoundingBox()
local minX, minY, maxX, maxY, minZ, inside = math.huge, math.huge, -math.huge, -math.huge, math.huge, false
for _, sx in { -0.5, 0.5 } do
	for _, sy in { -0.5, 0.5 } do
		for _, sz in { -0.5, 0.5 } do
			local p = cam:WorldToScreenPoint(cf * (size * Vector3.new(sx, sy, sz)))
			if p.Z < 0.5 then inside = true end
			minX, maxX, minY, maxY = math.min(minX, p.X), math.max(maxX, p.X), math.min(minY, p.Y), math.max(maxY, p.Y)
			minZ = math.min(minZ, p.Z)
		end
	end
end
local origin, extent = layer.AbsolutePosition, layer.AbsoluteSize
local drawn, onScreen, clear, offScreen, translucent = 0, 0, 0, 0, 0
for _, part in folder:GetChildren() do
	if not part:IsA("BasePart") then continue end
	if part.Transparency > 0 and part.Transparency < 1 then translucent += 1 end
	if part.Transparency >= 1 or string.sub(part.Name, -3) ~= "Mid" then continue end
	drawn += 1
	local p, visible = cam:WorldToScreenPoint(part.Position)
	if not visible or p.Z < Trail.NearCameraStuds then offScreen += 1 end
	local qx, qy = (p.X - origin.X) / extent.X, (p.Y - origin.Y) / extent.Y
	if visible and qx >= 0.04 and qx <= 0.96 and qy >= 0.04 and qy <= 0.96 then
		onScreen += 1
		local behindAvatar = not inside and p.Z > minZ and p.X >= minX and p.X <= maxX and p.Y >= minY and p.Y <= maxY
		if not behindAvatar then clear += 1 end
	end
end
return string.format("%s drawn=%d onScreen=%d clear=%d hidden=%d offScreen=%d translucent=%d box=(%.0f,%.0f)-(%.0f,%.0f) view=%.0fx%.0f",
	head, drawn, onScreen, clear, onScreen - clear, offScreen, translucent, minX, minY, maxX, maxY, cam.ViewportSize.X, cam.ViewportSize.Y)
```
Camera yaw snippet (Client; step 2 only; a designed test transport, so report its use). It turns the camera's yaw about Focus to face a ship-local point and keeps the pitch, as a mouse drag would.
- Run it toward the helm (0, 8, 24) for the step-2 reads, then toward the bow (0, 8, -24) to hand the camera back.
- `yawToTarget` ≤ 5 after 0.5 s shows that the engine camera keeps a written CFrame, which is the mechanism the tilt relies on.
```lua
local LOCAL_TARGET = Vector3.new(0, 8, 24) -- the helm stand point; Vector3.new(0, 8, -24) turns you back toward the bow
local lp = game:GetService("Players").LocalPlayer
local cam = workspace.CurrentCamera
local ship = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
if not ship then return "no ship" end
local focus = cam.Focus.Position
local flat = ((ship.HullRoot.CFrame * LOCAL_TARGET) - focus) * Vector3.new(1, 0, 1)
if flat.Magnitude < 1 then return "at the target" end
local pitch = math.asin(-cam.CFrame.LookVector.Y)
local look = flat.Unit * math.cos(pitch) - Vector3.new(0, math.sin(pitch), 0)
cam.CFrame = CFrame.lookAt(focus - look * (cam.CFrame.Position - focus).Magnitude, focus)
task.wait(0.5)
local after = cam.CFrame.LookVector
local afterFlat = (after * Vector3.new(1, 0, 1)).Unit
return string.format("yawToTarget=%.1f pitch=%.1f", math.deg(math.acos(math.clamp(afterFlat:Dot(flat.Unit), -1, 1))),
	math.deg(math.asin(-after.Y)))
```

| Step | GuideStep | GuideCue, in order | Also expect |
>>>>>>> REPLACE
### R52 — Guide table row 1: Trail needs clear chevrons
<<<<<<< FIND
mode OnTarget, or Trail while the plank is off screen ahead, or Edge only while it is behind the camera (R);
=======
mode OnTarget; or Trail while the plank is off screen ahead and at least 2 chevrons are clear; or Edge while the plank is behind the camera or fewer than 2 chevrons are clear (R). After the round-2 tilt the plank often sits above the top edge, so Trail is normal;
>>>>>>> REPLACE
### R53 — Trail table: header
<<<<<<< FIND
drawn+hidden or trail+edge.
=======
drawn+hidden, trail+edge or tilt@helm (round 2). From round 2, every read also runs the Visibility snippet, and `translucent` and `offScreen` must read 0 on every read.
>>>>>>> REPLACE
### R54 — Trail table: step 1
<<<<<<< FIND
| 1 | World:Gangplank (at spawn) | trail=Shown, frame=World, route `Feet>Gangplank`, count 7 ± 1, len 34 ± 2, end (-11.5, 5, 200) ± 0.5, endLocal nil. (R) drawn = count ± 1; parts=24; near ≤ 7; nearRG R ≥ 0.95 and G ≤ 0.4; farRG G ≥ 0.6 when drawn ≥ 3; buried=0; floating ≤ 1; onScreen=true; phase changes between reads (0 under reduced motion). screen_capture |
=======
| 1 | World:Gangplank (at spawn) | trail=Shown, frame=World, route `Feet>Gangplank`, count 7 ± 1, len 34 ± 2, end (-11.5, 5, 200) ± 0.5, endLocal nil. (R) drawn = count ± 1; parts=24; near ≤ 7; nearRG R ≥ 0.95 and G ≤ 0.4; farRG G ≥ 0.6 when drawn ≥ 3; buried=0; floating ≤ 1; onScreen=true; phase changes between reads (0 under reduced motion). Round 2 (R), with no camera input since spawn, within 3 s: tilt=Tilted, from 15 ± 2, pitch 50 ± 1.5, and clear ≥ 3 in at least 2 of 3 Visibility reads taken 0.3 s apart, each within 1 of aClear; mode Trail or OnTarget. screen_capture (the default camera after the tilt) |
>>>>>>> REPLACE
### R55 — Trail table: step 2 aboard
<<<<<<< FIND
| 2 | World:HelmPedestal (aboard) | frame=Ship, route `Feet>RampFoot>RampTop>HelmPedestal` (`Feet>RampTop>HelmPedestal` from the ramp), endLocal (0, 8, 24) ± 0.5, count 4-5 at BoardPoint, len 19 ± 2. (R) buried=0: the chevrons hop up the treads. screen_capture facing the bow, then again after navigating a few studs toward the ship-relative (0, 8, 10) (mode Trail or OnTarget) |
=======
| 2 | World:HelmPedestal (aboard) | frame=Ship, route `Feet>RampFoot>RampTop>HelmPedestal` (`Feet>RampTop>HelmPedestal` from the ramp), endLocal (0, 8, 24) ± 0.5, count 4-5 at BoardPoint, len 19 ± 2. (R) buried=0: the chevrons hop up the treads. Round 2 (R), at (0, 8, 5): first a screen_capture facing the bow, where the mode is Edge (the pedestal is behind the camera) and the Visibility snippet reads hidden=0 and offScreen=0, so no slab is cut by the bottom edge. Then the Camera yaw snippet toward the helm (yawToTarget ≤ 5), after which expect tilt=Tilted, the pitch kept at 50 ± 1.5, clear ≥ 2 in at least 2 of 3 reads, and mode Trail or OnTarget; take a screen_capture. Last, the Camera yaw snippet toward the bow |
>>>>>>> REPLACE
### R56 — Trail table: the helm restore
<<<<<<< FIND
| 3-5, 7-10 at the helm | every helm cue (Button, Wait, World:LaneExit or a gate) | trail=Hidden; (R) drawn=0 |
=======
| 3-5, 7-10 at the helm | every helm cue (Button, Wait, World:LaneExit or a gate) | trail=Hidden; (R) drawn=0. Round 2 (R): within 1.5 s of each sit at the helm (steps 3, 7 and 10), tilt=Done and the pitch within 2 of `from` (the restore); never Tilting at the helm |
>>>>>>> REPLACE
### R57 — Trail table: step 6
<<<<<<< FIND
moved ≥ 0.8 × speed × elapsed. screen_capture |
=======
moved ≥ 0.8 × speed × elapsed. Round 2 (R): within 3 s of leaving the helm, tilt=Tilted (GuideStep 5), pitch 50 ± 1.5, and clear ≥ 2 in at least 2 of 3 Visibility reads. screen_capture |
>>>>>>> REPLACE
### R58 — Trail table: step 8
<<<<<<< FIND
(R) the chevrons past the deck edge sit on the water (buried=0). screen_capture before the drop |
=======
(R) the chevrons past the deck edge sit on the water (buried=0). Round 2 (R): translucent=0 and drawn ≥ 1; tilt=Tilted (GuideStep 7) is expected. screen_capture before the drop |
>>>>>>> REPLACE
### R59 — Steps: step 1 reads
<<<<<<< FIND
- `ShipHud.TutorialPanel` is visible.
=======
- `ShipHud.TutorialPanel` is visible.
   - Round 2: leave the camera alone for 3 s; the look-down tilt runs once. Then run the Visibility snippet three times, 0.3 s apart, then the Guide snippet and the Trail snippet, and take a screen_capture (Trail table, step 1).
>>>>>>> REPLACE
### R60 — Steps: step 2 reads
<<<<<<< FIND
- Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
=======
- Expect `AboardShipId = "Ship_<UserId>"` and `TutorialStep=2`.
   - Round 2, at (0, 8, 5) (Trail table, step 2):
     - Take a screen_capture facing the bow, and run the Visibility snippet.
     - Run the Camera yaw snippet toward the helm. Then run the Visibility snippet three times, 0.3 s apart, and take a second screen_capture.
     - Run the Camera yaw snippet toward the bow.
>>>>>>> REPLACE
### R61 — Steps: step 3 restore
<<<<<<< FIND
- `HullRoot:GetNetworkOwner()` still nil.
=======
- `HullRoot:GetNetworkOwner()` still nil.
   - Round 2: within 1.5 s of AtHelm, the Visibility snippet reads tilt=Done and a pitch within 2 of `from`. This is the camera restore (Trail table).
>>>>>>> REPLACE
### R62 — Steps: step 6 reads
<<<<<<< FIND
run the Guide snippet, the Trail snippet and the Trail ride probe (Client), and take a screen_capture (cycle 7; Trail table, step 6).
=======
run the Guide snippet, the Trail snippet, the Trail ride probe and, from round 2, the Visibility snippet three times, 0.3 s apart (Client). Then take a screen_capture (cycle 7; Trail table, step 6).
>>>>>>> REPLACE
### R63 — Risk Areas: contrast settled
<<<<<<< FIND
- **Contrast.** The orange band sits close to the deck and pier tan (#A8743F). Neon's brightness should carry it, but phones at low graphics quality are unproven. The ui-designer judges captures. The fallbacks are one art constant (MID toward #FF6A2A, FAR toward #FFE066) or WidthStuds 4.
=======
- **Contrast (settled in round 2).** The first rendered frames (2026-09-26) show the Neon chevrons self-lit and bright on the pier and deck. The ui-designer's flat-Color3 proposals (#FF5580, #FF8F40) are declined, and the art constants stay.
>>>>>>> REPLACE
### R64 — Risk Areas: default camera, tilt, known LOWs
<<<<<<< FIND
- **Look.** These are stepped voxel chevrons, not the reference's smooth triangles. A Beam renderer over the same rules is Aiden's call after the captures (see WAITING ON AIDEN).
=======
- **Look.** These are stepped voxel chevrons, not the reference's smooth triangles. A Beam renderer over the same rules is Aiden's call after the captures (see WAITING ON AIDEN).
  - **Default camera (round 2).** The engine's follow camera caused three failures (Cycle 7, Round 2):
    - it hid the trail behind the avatar;
    - it cut near chevrons into slabs;
    - fades smeared short routes.
    - Fixes 1-4 answer them.
    - The walkthrough pins the result with the 8.4-stud test avatar: clear ≥ 3 at spawn; clear ≥ 2 on the deck and after leaving the helm; translucent 0 and offScreen 0 everywhere.
  - **Camera tilt (round 2).**
    - It relies on the engine camera continuing from a written `CurrentCamera.CFrame`.
      - BaseCamera.GetCameraLookVector reads CurrentCamera.CFrame.LookVector every frame (Roblox-Client-Tracker, read 2026-09-26), and the Camera yaw snippet proves it in play.
      - If a future engine keeps its own pitch, the first eased frame reads as input and the ease stops, so the worst case is one frame per step. `TiltEnabled = false` is the switch.
    - Touch devices default to the Follow camera, which turns only the yaw, so the pitch holds on phones. The play-test runs on desktop, so a phone check needs the device emulator.
    - A player who flattens the camera again sees one more tilt at most, at the next leg. A player on Follow who walks off at once can cut the ease short: a partial tilt, then Done.
    - Tall avatars keep fewer chevrons clear: 3-4 of 7 at spawn for the test avatar. The edge arrow and the ▼ carry the rest.
    - The helm restore gives back your own pitch before any sailing.
  - **Known LOW, no change this cycle.**
    - **Wing overlap.** A 5-wide chevron's wing tip can pass up to 0.5 into a padded obstacle's face (the mast, the capstan, the pedestal), or into the rail end beside the jump gap. This is visual only. ObstaclePadStuds cannot grow, because the helm stand point sits on the pedestal's padded face.
    - **Rudder clip.** Swim chevrons astern can clip RudderBlade (HullRoot-local x −1..1, z 32..36), which lies outside the HullBody box; this affects 27 of 11630 swim positions. A later cycle may add a swim-obstacle row (reviewer round 2, #1).
    - **Other players under world rays.** World rays exclude only your character and Workspace.Ships, so a cell first sampled under another player can cache a head height. settle() rejects it along the route; only GuideTrailEnd's y can read it (scripter #4).
    - **Cell-edge samples.** A height sample exactly on a 1-stud cell edge can go either way. This is visual only and rare (scripter #3).
    - **Ladder flip.** nearLadder has no hysteresis, so a swimmer bobbing across the centreline astern can flip the target ladder, and with it the side the swim trail takes round the stern. Watch for it at steps 8-9 (reviewer round 2).
>>>>>>> REPLACE
### R65 — WAITING ON AIDEN: round-2 note
<<<<<<< FIND
Cycle 7 adds no gate: the trail is voxel, imports nothing and changes no server rule. For Aiden's review (not a gate): smooth triangles exactly like the reference would need Beam (or WedgePart) back on the allowed list. If he asks for that after seeing the cycle-7 captures, a Beam renderer can replace GuideTrail's drawing over the same GuideTrailRules.
=======
Cycle 7 adds no gate: the trail is voxel, imports nothing and changes no server rule. For Aiden's review (not a gate): smooth triangles exactly like the reference would need Beam (or WedgePart) back on the allowed list. If he asks for that after seeing the cycle-7 captures, a Beam renderer can replace GuideTrail's drawing over the same GuideTrailRules.

Cycle 7 round 2 adds no gate either. For Aiden's review (not a gate):
- On the on-foot tutorial legs (steps 1, 2, 5, 6 and 7), when your avatar hides the trail, the camera eases once to a 50° look-down. It gives your own angle back when you take the helm.
- The arrowheads are 5/3/1 and never translucent.
- Each part is a Balance row:
  - `Guide.Trail.TiltEnabled = false` turns the tilt off;
  - `TiltPitchDeg` sets the angle (the raised capture he liked is about 53°);
  - `TiltSteps = {1, 2}` limits it to the first minute;
  - `WidthStuds` 3 with `RowNarrowStuds` 1 brings back round 1's arrowheads.
>>>>>>> REPLACE
=== DECISION SUMMARY ===
The patches target `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md`. Every FIND was checked against the current file and occurs exactly once.

**Why the default camera fails** (geometry checked against all six frames):
- The engine's spawn camera sits 12.5 studs behind the head at 15° down. This is PlayerModule's INITIAL_CAMERA_ANGLE, which I confirmed in the current client source. On touch devices the camera is Follow by default, which swings the yaw behind you as you walk.
- From there, every ground point ahead projects inside the avatar's outline:
  - for a default avatar, all chevrons within about 27 studs, which is the whole window;
  - for Aiden's avatar, which is 8.4 studs tall and 4.9 wide and stands on the spawn box, all of it.
- Two more failures from the addendum frames:
  - chevrons near or under the camera render as slabs cut by the screen edge;
  - on short routes, the window-end fades leave only translucent, shapeless chevrons.

**What I chose: four small fixes.** Each answers one observed failure. None needs a new script or anything on the server.
1. **Clear chevrons** (a correctness fix). GuideTrailOnScreen now counts only chevrons on screen and not behind the avatar's projected box. Round 1 let the edge arrow yield to a trail nobody could see.
2. **A one-shot look-down tilt to 50°** on each on-foot tutorial leg (GuideSteps 1, 2, 5, 6 and 7).
   - It only triggers when the avatar hides at least 3 chevrons for 0.4 s with the camera still, and it eases over 0.8 s.
   - It changes the pitch only, never the yaw or zoom, so W still walks where you face.
   - It yields at the first camera input, and it eases back to your own pitch when you sit at the helm, so sailing keeps its view of the sea and the gates.
   - It never runs under reduced motion, in VR, in first person or with a scripted camera.
   - Why 50°: 45° keeps only 2-3 chevrons clear past Aiden's avatar at spawn. 50° keeps 3-4 (6 for a default avatar) and roughly matches the raised capture he already approved (about 53°).
   - Game feel: an honest risk is that any automatic camera move can surprise. It is bounded to one gentle move per leg at natural transitions (spawn, standing up from the helm), each paired with a restore, plus a kill switch.
   - I widened the Game Master's "steps 1-2" to all on-foot legs, because the step-8 frame shows the same failure there. `TiltSteps = {1, 2}` is a one-row rollback.
3. **Draw only chevrons you can see whole.** A chevron shows only while its centre is on screen and at least 9 studs from the camera. When the target is behind you, the chevron at your feet points at the camera and the docked edge arrow says turn around.
4. **Opaque 5/3/1 arrowheads.**
   - The arrowheads are WidthStuds 5 plus a new RowNarrowStuds 2, which keeps the outline readable edge-on.
   - The window ends clip whole rows instead of fading, so nothing is ever translucent. FadeStuds, FadeSteps and `fade` retire, and `rowsShown` replaces them.
   - Colours are unchanged: the real frames refute the flat-colour contrast worry.

**Cost:**
- GuideTrail: about 150 lines.
- GuideTrailRules: 4 small pure helpers and new validate rules.
- Balance: Guide.Trail goes from 39 to 48 rows.
- 4 new debug attributes.
- Per frame: at most 16 projections. One temporary render binding exists only during a 0.8 s ease.
- 0 parts, 0 remotes, 0 new scripts, no server change. GuideView and GuideRules are untouched, and GuideView stays at 187 locals.

**Rejected, with reasons in R10:**
- wider chevrons alone (they would need 7-16 studs and still miss the crest);
- a longer window or a later start;
- lateral offset;
- LocalTransparencyModifier (it fights the engine's TransparencyController and fades the kid's own avatar);
- AlwaysOnTop Highlight (an X-ray trail through the hull, and outside the art rules);
- zooming out;
- CameraOffset;
- a held pitch floor;
- hiding the trail whenever the target is behind the camera.

**Folded in:**
- reviewer round 1 #1: the detour rule wording, and the 3 check rows (15 / 52 / 13.9);
- reviewer round 1 #2: the on-screen hold;
- the scripter's departures (a)-(i);
- the "still player" correction (it holds only under reduced motion).
- Known LOWs are recorded without change: RudderBlade clip, other players under world rays, cell-edge samples, nearLadder flip, plus the new 0.5-stud wing overlap. ObstaclePadStuds cannot grow, because the helm stand point sits on the pedestal's padded face.

**Measurable check** (Build Order "M1 trail round 2" and the Trail table). The pass lines assume the default camera and Aiden's test avatar, and are read by an independent Visibility snippet. "Clear" means centre on screen and not inside the avatar's projected bounding box at a greater depth:
- step 1: clear ≥ 3 in 2 of 3 reads, with pitch 50 ± 1.5;
- step 2, camera facing the helm: clear ≥ 2;
- step 2, facing the bow: hidden 0 and offScreen 0;
- step 6: clear ≥ 2;
- the pitch is restored within 2° at every helm sit (steps 3, 7 and 10);
- translucent 0 and offScreen 0 on every read;
- no `tilt@helm` or `trail+edge`.
- Studio must be brought to the front first. The cycle-7 ui-designer and playtester sessions drew 0 frames, and the tilt is render-driven.

**Main risks:**
- The tilt depends on the engine camera continuing from a written CFrame. I confirmed this in the current PlayerModule source, and the Camera yaw snippet re-proves it in play. If that ever changes, the input rule limits the damage to one frame per step.
- Phone Follow mode is unverified in the desktop play-test.
- Tall avatars still lose the first ~14 studs behind their body; the edge arrow and ▼ carry that part.

Sources (engine camera behaviour):
- [PlayerModule BaseCamera.lua (Roblox-Client-Tracker)](https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module/CameraModule/BaseCamera.lua)
- [PlayerModule ClassicCamera.lua](https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module/CameraModule/ClassicCamera.lua)
- [PlayerModule CameraUtils.lua](https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module/CameraModule/CameraUtils.lua)
- [Roblox Core-Scripts BaseCamera.lua](https://github.com/Roblox/Core-Scripts/blob/master/PlayerScripts/StarterPlayerScripts_NewStructure/RobloxPlayerScript/CameraScript/BaseCamera.lua)
- [DevForum: set camera lookVector in the CameraModule](https://devforum.roblox.com/t/is-there-a-way-to-set-camera-lookvector-y-to-0-in-one-frame-in-the-cameramodule/304499)
=== WAITING ON AIDEN ===
- None. The camera tilt is a game-feel choice that sits inside the architect's remit, is reversible by one Balance row, and is staged privately for his review. Not a gate, but for his review: the tutorial now tilts the camera once per on-foot leg to 50° and restores it at the helm, and the arrowheads are 5/3/1 and opaque. The cycle-7 Beam note still stands as an FYI.
PATCHES COMPLETE