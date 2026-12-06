=== REVIEW REPORT ===
Cycle: 7
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-007/luau-reviewer-r3.md
Architecture: gamemaster/architecture.md (round-2 patches R1-R65 from reports/cycle-007/roblox-architect-r2.md, read in full first; TiltSteps = {1, 2}, Aiden 2026-09-26)
Task: review round 3: the round-2 default-camera fix (clear chevrons, the near-camera draw rule, opaque 5/3/1 rows, the one-shot look-down tilt) in Balance, GuideTrailRules and GuideTrail.
Scope: MEDIUM — 3 changed scripts (2719 lines).
- GuideTrail was read in full, all 1573 lines.
- GuideTrailRules (827 lines) and Balance (319 lines) were checked by exact diff against my round-2 copy (GuideTrailRules) and the cycle-6 git copy (Balance), and every hunk was read.
- 6 integration points were checked:
  - GuideView's update and render call sites and the snapshot `step` field;
  - HelmService's HelmSeat class (a Seat, so the camera subject stays your Humanoid at the helm);
  - no other script touches the camera (grep: only GuideView binds a render step, and none sets CameraType, CameraSubject, Focus or Camera.CFrame);
  - the Balance keys against KEY_TYPES;
  - TiltSteps {1, 2} against the Config row;
  - GuideView and GuideRules are byte-identical.
- Out of scope: the other 17 scripts (djb2 equal to round 2), and ServerStorage.AgentHelpers (the Game Master's play-test helpers, installed for step 6 and removed in step 8 before staging).
Completeness: every in-scope script read to its last line (or its every changed hunk), and the counts match.
- Studio djb2/bytes/lines: Balance 3608842131/13265/319, GuideTrailRules 476960666/27708/827, GuideTrail 172388415/53258/1573. They equal the task and the hash-checked mirror.
- GuideView 160380790, GuideRules 2142716345, and the other 15 match round 2.
- script_read spot checks in place: GuideTrail 586-630 and 705-736.
Play session: none (Edit only). Edit read only; nothing was required or created.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate ids to judge. remote-audit 0 (handlers 2, callers 2), exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0; blocking 0. 20 scripts mirrored (2026-09-26T18:43:25Z).
- #1's replacement blocks were applied to a scratch copy of GuideTrail and checked with the vendored StyLua (--check: exit 0) and Selene (0 errors, 0 warnings).

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: A slow pitch drag passes for a still camera, so the tilt can start mid-drag and then override the drag for up to 0.8 s
Location: StarterGui.ShipHud.GuideTrail:590-613 (tiltStep) and 708-735 (tiltTrigger), plus the TiltState type (:284, :290), the _tilt initializer (:342-343) and beginTiltEase (:627) (mirror: gamemaster/src-mirror/StarterGui/ShipHud/GuideTrail.luau:590)
Expected: architecture R10/R35 and UI Brief: the tilt starts only "with the camera still", "yields at the first camera input" and "stops for good the moment you move the camera".
Actual: both input tests compare only one frame with the previous one, against TiltInputDeg = 0.75°.
- The trigger's `steady` compares this frame's pitch with last frame's. The ease's cancel compares this frame's pitch with the pitch it wrote last frame.
- Each frame the engine camera starts from the written CFrame (BaseCamera.GetCameraLookVector) and adds your input. So any pitch input under 0.75° per frame is invisible: under 45°/s at 60 fps, or 22°/s at the 31 fps measured in Studio. The next eased write erases it.
- At Roblox's mouse pitch rate (0.0015π rad ≈ 0.27° per pixel) that is a drag of 1-2 px per frame. A gentle touch pan or a lightly pushed thumbstick is the same.
Impact:
- A child who reacts to the camera starting to move by slowly dragging it back up is overridden for the rest of the 0.8 s ease. At the end, the camera sits at 50° and their input is gone.
- A slow drag in progress also counts as "still", so the tilt can start in the middle of it.
- It happens once or twice per session (TiltSteps {1, 2}), but it is exactly the "fights the player" behaviour the design rules out.
- Fast drags are caught today, and the helm restore's TiltKeepDeg check already measures against the last written pitch, not frame to frame, so that part is fine.
Fix: luau-scripter — apply the five edits below. Architect: reword trigger check 5 and the ease's stop rule in Scripts Detail (Camera tilt), to "within TiltInputDeg of the pitch the watch started at" and "your pitch input summed since the ease began passes TiltInputDeg".
- The trigger measures stillness from the pitch at the start of the watch, so a slow drag keeps restarting the watch.
- The ease sums your per-frame pitch input since it began, so a slow drag adds up and stops it.
- Engine recompute noise is about 1e-5° per frame, or about 5e-4° over a 0.8 s ease, far below 0.75°. A still camera still tilts exactly as now.
- No allocation, and no new camera write.
Current code (1, TiltState type, lines 284-285 and 290):
```lua
	seenValid: boolean, -- lastSeenPitch is last frame's
	lastSeenPitch: number,
```
```lua
	lastWritten: number, -- the pitch the ease wrote last
```
Replacement:
```lua
	seenValid: boolean, -- lastSeenPitch holds the pitch the trigger's watch started at
	lastSeenPitch: number,
```
```lua
	lastWritten: number, -- the pitch the ease wrote last
	drift: number, -- your pitch input summed over the running ease
```
Current code (2, _tilt initializer, lines 342-343):
```lua
	lastWritten = 0,
	restoring = false,
```
Replacement:
```lua
	lastWritten = 0,
	drift = 0,
	restoring = false,
```
Current code (3, tiltStep, lines 588-613):
```lua
-- One eased frame; the binding calls it in pcall. It stops (Done) when the camera changed, stopped
-- following your avatar, went first person, or saw a pitch it did not write (your input).
local function tiltStep()
	local tilt = _tilt
	local camera = workspace.CurrentCamera
	if
		camera == nil
		or camera ~= tilt.camera
		or not cameraFollowsAvatar(camera)
		or not cameraZoomedOut(camera)
		or math.abs(GuideTrailRules.pitchDeg(camera.CFrame.LookVector) - tilt.lastWritten)
			> Trail.TiltInputDeg
	then
		stopTiltEase()
		setTiltState(TILT_DONE)
		return
	end
	local t = (os.clock() - tilt.startedAt) / Trail.TiltSeconds
	local pitch = tilt.easeFrom + (tilt.easeTo - tilt.easeFrom) * GuideTrailRules.tiltEase(t)
	writePitch(camera, pitch)
	tilt.lastWritten = pitch
	if t >= 1 then
		stopTiltEase()
		setTiltState(if tilt.restoring then TILT_DONE else TILT_TILTED)
	end
end
```
Replacement:
```lua
-- One eased frame; the binding calls it in pcall. It stops (Done) when the camera changed, stopped
-- following your avatar or went first person, or when your own pitch input since the ease began,
-- summed frame by frame, passes TiltInputDeg: a slow drag adds up and stops it like a fast one.
local function tiltStep()
	local tilt = _tilt
	local camera = workspace.CurrentCamera
	if
		camera == nil
		or camera ~= tilt.camera
		or not cameraFollowsAvatar(camera)
		or not cameraZoomedOut(camera)
	then
		stopTiltEase()
		setTiltState(TILT_DONE)
		return
	end
	tilt.drift += GuideTrailRules.pitchDeg(camera.CFrame.LookVector) - tilt.lastWritten
	if math.abs(tilt.drift) > Trail.TiltInputDeg then
		stopTiltEase()
		setTiltState(TILT_DONE)
		return
	end
	local t = (os.clock() - tilt.startedAt) / Trail.TiltSeconds
	local pitch = tilt.easeFrom + (tilt.easeTo - tilt.easeFrom) * GuideTrailRules.tiltEase(t)
	writePitch(camera, pitch)
	tilt.lastWritten = pitch
	if t >= 1 then
		stopTiltEase()
		setTiltState(if tilt.restoring then TILT_DONE else TILT_TILTED)
	end
end
```
Current code (4, beginTiltEase, line 627):
```lua
	tilt.easeFrom, tilt.easeTo, tilt.lastWritten = from, to, from
```
Replacement:
```lua
	tilt.easeFrom, tilt.easeTo, tilt.lastWritten = from, to, from
	tilt.drift = 0
```
Current code (5, tiltTrigger, lines 705-735):
```lua
-- The trigger, every render frame while eligible: the avatar hides at least TiltHiddenChevrons
-- on-screen chevrons for TiltDelaySeconds in a row, with the camera still, following your avatar,
-- not first person, not under reduced motion or in VR, and not already looking down that far.
local function tiltTrigger(camera: Camera, now: number, reducedMotion: boolean, hidden: number)
	local tilt = _tilt
	if not tilt.eligible or tilt.bound then
		forgetTiltWatch()
		return
	end
	local pitch = GuideTrailRules.pitchDeg(camera.CFrame.LookVector)
	local steady = tilt.seenValid and math.abs(pitch - tilt.lastSeenPitch) <= Trail.TiltInputDeg
	tilt.lastSeenPitch, tilt.seenValid = pitch, true
	if
		reducedMotion
		or tilt.vr
		or not steady
		or hidden < Trail.TiltHiddenChevrons
		or pitch >= Trail.TiltPitchDeg - Trail.TiltInputDeg
		or not cameraFollowsAvatar(camera)
		or not cameraZoomedOut(camera)
	then
		tilt.hiddenSince = NOT_WATCHING
		return
	end
	if tilt.hiddenSince == NOT_WATCHING then
		tilt.hiddenSince = now
	end
	if now - tilt.hiddenSince >= Trail.TiltDelaySeconds then
		beginTiltEase(camera, pitch, Trail.TiltPitchDeg, false)
	end
end
```
Replacement:
```lua
-- The trigger, every render frame while eligible: the avatar hides at least TiltHiddenChevrons
-- on-screen chevrons for TiltDelaySeconds in a row, with the camera still, following your avatar,
-- not first person, not under reduced motion or in VR, and not already looking down that far.
-- Still means within TiltInputDeg of the pitch the watch started at, so a slow drag (under
-- TiltInputDeg a frame) keeps restarting the watch instead of passing for a still camera.
local function tiltTrigger(camera: Camera, now: number, reducedMotion: boolean, hidden: number)
	local tilt = _tilt
	if not tilt.eligible or tilt.bound then
		forgetTiltWatch()
		return
	end
	local pitch = GuideTrailRules.pitchDeg(camera.CFrame.LookVector)
	if
		reducedMotion
		or tilt.vr
		or hidden < Trail.TiltHiddenChevrons
		or pitch >= Trail.TiltPitchDeg - Trail.TiltInputDeg
		or not cameraFollowsAvatar(camera)
		or not cameraZoomedOut(camera)
	then
		forgetTiltWatch()
		return
	end
	if
		tilt.hiddenSince == NOT_WATCHING
		or not tilt.seenValid
		or math.abs(pitch - tilt.lastSeenPitch) > Trail.TiltInputDeg
	then
		tilt.hiddenSince, tilt.lastSeenPitch, tilt.seenValid = now, pitch, true
		return
	end
	if now - tilt.hiddenSince >= Trail.TiltDelaySeconds then
		beginTiltEase(camera, pitch, Trail.TiltPitchDeg, false)
	end
end
```
Verification for the scripter:
- The in-play spawn check must still read Idle → Tilting → Tilted within 3 s at 50 ± 1.5 with no camera input.
- In Edit, the harness with an unparented camera should show three things:
  - adding +0.3° a frame to the camera pitch between eased frames stops the ease (Done) within 3 frames;
  - the same drag during the 0.4 s watch never lets the tilt start;
  - with no drag, drift stays under 0.01° over the whole ease.

#2 [LOW]: Stale Balance comment on ObstaclePadStuds
Location: ReplicatedStorage.Shared.Config.Balance:276 (mirror: gamemaster/src-mirror/ReplicatedStorage/Shared/Config/Balance.luau:276)
Expected: the round-2 Config row (R38): the clearance a ship route keeps from an obstacle; it cannot grow; a 5-wide wing tip can pass up to 0.5 into a padded face.   Actual: `ObstaclePadStuds = 2, -- half the chevron width plus 0.5`, which was true for 3-wide chevrons and is now wrong (half of 5 is 2.5).
Impact: none in play; it misleads the next reader who tunes WidthStuds.
Fix: luau-scripter, at the next touch of Balance: replace that line with `ObstaclePadStuds = 2, -- route clearance from an obstacle; cannot grow (helm stand point); 5-wide wings may pass 0.5`.

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished" and "ProcessReceipt": 0 matches in round 2; no server script or remote changed since).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable, no paid random items or trading.
- Free text between players: no game TextBox; the changes are parts, attributes and the local camera.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed (2 client fires, 2 handlers). The camera tilt is local presentation.
- Content and accessibility (Minimal):
  - Rows are opaque Neon in the same palette.
  - The tilt respects ReducedMotionEnabled: no tilt at all, and a restore owed from before the toggle is one write.
  - It never runs in VR, in first person, with a scripted camera or at the helm.
  - It never changes the yaw, the zoom or the field of view, and the kill switch is TiltEnabled.

VERIFIED CORRECT:
- Security: GuideTrail fires nothing and writes no server-visible state.
  - Instance.new happens only in ensurePool, at the tick.
  - SetAttribute touches only GuideLayer.
  - Camera writes (grep): exactly one, `camera.CFrame = CFrame.lookAt(focus - look * distance, focus)` in writePitch. Nothing writes CameraType, CameraSubject, Focus, FieldOfView, the zoom, CameraMode, LocalTransparencyModifier or CameraOffset.
  - writePitch is called only from the ease (tiltStep, in the `HoldFastGuideTilt` binding at Camera+2) and from the spec'd reduced-motion restore at the helm tick (R35).
  - No other script in the place touches the camera.
- The binding (focus 3):
  - Bound in exactly one place (beginTiltEase, guarded by `tilt.bound`).
  - Unbound through stopTiltEase on every path:
    - end (t ≥ 1);
    - guard or cancel (camera replaced, CameraType not Custom, subject not your Humanoid, first person, input);
    - error (onTiltStep's pcall; the tilt goes Off for the session, which destroy keeps);
    - a helm sit mid-tilt;
    - destroy (the Off cue, and GuideView's drop-on-error).
  - A respawn or camera reset mid-ease is caught: the engine's 15° spawn pitch reads as input, the new subject is not the cached Humanoid, or the camera is not the bound one.
  - hide() never stops an ease (spec), and every ease ends within TiltSeconds.
- The guards (focus 2):
  - Eligibility at the tick:
    - TiltEnabled, not Off, no ease bound;
    - the trail is Shown (this tick's state; updateTrail runs before tiltTick);
    - not the swim route;
    - step is in TiltSteps and is not tiltedStep, set when a tilt starts, so there is no re-trigger in the same step, even after a cancel.
  - Not at the helm: AtHelm refreshes the guide at once, which sets eligible false and runs the restore.
  - The trigger adds: reduced motion, VR (read in start), CameraType Custom with CameraSubject your cached Humanoid, zoom ≥ TiltMinZoomStuds from Focus, pitch under TiltPitchDeg − TiltInputDeg, and hidden ≥ TiltHiddenChevrons for TiltDelaySeconds.
  - The restore runs only at the helm, only from Tilted, and only while within TiltKeepDeg of the last written pitch. A re-aimed camera is left alone (Done). HelmSeat is a Seat, so the subject stays your Humanoid.
- Pitch math (focus 7):
  - withPitch keeps the look's yaw (flat.Unit), and writePitch keeps the distance to Focus. The zoom and the occlusion pull-in stay the engine's, and roll goes to 0 through lookAt's world up.
  - Pitch is capped by validate (TiltPitchDeg < 75, under the engine's 80° clamp). The trigger fires only below 49.25°, so no write goes past vertical.
  - pitchDeg clamps asin's argument, so there is no NaN. withPitch returns a vertical look unchanged, which is unreachable under the engine clamp.
  - Distance is at least TiltMinZoomStuds in the ease. TiltSeconds > 0 (validate), so t never divides by zero.
- Per frame (focus 4):
  - updateVisibility makes at most 16 WorldToScreenPoint calls: 8 box corners placed by this frame's root CFrame, plus at most 8 Mid rows in the window.
  - It creates no Instance, table or string (Vector3 values only).
  - `measurable` guards the layer divides.
  - A corner nearer than Guide.NearClipStuds means no box: first person, where every on-screen chevron counts as clear.
  - GetBoundingBox runs only at the tick: readAvatarBox from updateTrail, and readBox for the ship shape.
- GuideTrailOnScreen (focus 5):
  - It is the clear count ≥ OnScreenMinChevrons, using GuideRules.isOnScreen with `_st.onScreen` as the leave-margin flag, and the one-MarchSeconds hold (`lastOnScreenAt`, reset by hide and destroy). This is round 1 #2's as-built rule.
  - One writer, setOnScreen: render, hide, destroy, and the early return. start seeds it.
  - GuideTrailClear and GuideTrailHidden are written on change by setClearHidden.
- Transparency (focus 6): the only writes are GONE at creation and setPartTransparency with SHOWN (0) or GONE (1). Rows show only while the window flag (Mid always; Tip and Base from rowsShown) and the chevron's screen flag (visible and at least NearCameraStuds deep) both hold, so no value is ever strictly between 0 and 1.
- GuideTrailRules:
  - Routes, detours, window, slots, band and settle are byte-identical (diff).
  - rowsShown, tiltEase (clamped smoothstep), pitchDeg and withPitch are pure and allocate no table.
  - validate adds RowNarrowStuds, NearCameraStuds and the Tilt rows to KEY_TYPES; drops FadeStuds and FadeSteps; and adds the NON_NEGATIVE, TiltSteps 1..8, TiltPitchDeg < 75, TiltKeepDeg ≥ TiltInputDeg, TiltHiddenChevrons ≤ Chevrons and tip-cell rules. The scripter's six negative cases each produce one line.
- Balance: Guide.Trail has 48 keys (39 − FadeStuds − FadeSteps + 11). WidthStuds is 5 and TiltSteps {1, 2}, matching the updated Config row. deepFreeze covers TiltSteps. Guide stays at 47.
- GuideView (focus 8): byte-identical (160380790), so still 187 top-level locals. `_trail.onScreen` now carries the clear answer.
- Scripter decisions (a)-(f): accepted.
  - (a) A helm sit mid-ease stops the tilt where it is (Tilted), then the restore rule runs. This keeps tilt@helm clean.
  - (b) destroy keeps Off.
  - (c) The early returns restart the watch.
  - (d) The Humanoid is re-found when the root or its parent changes.
  - (e) validate gives one line per failing key or entry.
  - (f) TiltSteps {1, 2} (Aiden).
  - Architect: fold them into the spec, together with #1's wording.
- Accepted by spec, noted for the architect:
  - The trigger's stillness is pitch only, so a pure yaw orbit or zoom does not block a tilt. The ease never touches the yaw, so there is no yaw fight.
  - A player who cancels the step-1 tilt can still get one at step 2 (R64: "one more tilt at most, at the next leg").
  - In first person at the helm, an eased restore stops at once (Done, no write), while the reduced-motion restore writes once. Both are harmless.
- Not confirmed (static; for roblox-playtester and computer-player, with Studio in front and RenderStepped above 0):
  - the step-1 and step-2 pass lines;
  - the helm restore (Restoring → Done within 1.5 s, pitch within 2 of `from`);
  - the cancel on camera input (after #1, a slow drag too);
  - reduced motion, first person, and a respawn mid-ease;
  - `translucent=0` and `offScreen=0` on every Visibility read;
  - phone Follow-camera behaviour, which needs the device emulator.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (GuideTrail, five edits; then re-run the spawn tilt check), then #2 at the next Balance touch. Architect: #1's rule wording and scripter decisions (a)-(f) into Scripts Detail.

VERDICT: NEEDS FIXES
