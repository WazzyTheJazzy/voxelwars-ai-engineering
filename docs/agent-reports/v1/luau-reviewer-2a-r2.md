<!-- Filed by the Game Master verbatim from luau-reviewer's returned message (its harness forbids writing report files). 2026-11-11. -->

=== REVIEW REPORT ===
Cycle: VoxelWars Release 2, slice 2a, re-review after fix round 1
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-2a-r2.md (not written: my harness forbids report files; returned for the Game Master to file)
Architecture: T-Interactive/games/voxelwars/architecture-wardrobe.md
Task: FOCUSED re-review of fix round 1 (fcbabd72..337a7026): WardrobeRules.FollowCamera, WardrobeStage stepCamera/stepTurn/Sparkle, Wardrobe cut and renderFeed (`literal`), WardrobeHarness (FOLLOW_SAMPLES, the Shots lap sweep and its control), and one Theme comment. Also confirm nothing else moved.
Scope: FOCUSED.
- Read all five changed files' hunks with their surrounding functions:
  - WardrobeRules 393-410 and 236-260;
  - WardrobeStage 660-700, 743-771 and 1248-1291;
  - Wardrobe 846-875, 1374-1430 and 1494-1583 (finish, closeNow, closeWithWipe);
  - WardrobeHarness 132-145 and 332-436;
  - Theme 826-832.
- Re-ran the Follow camera's math off-Studio at 360 lap angles on Phone844, Phone772 and Phone667 expanded. The script is a 1:1 port of SolveShot, FollowCamera and Project, and it reproduces the scripter's FOV 52 and 165/360.
- 6 integration points checked: Project, FollowBox, clampToBox, aimCamera/CamFrom, Theme.Motion.EaseCam (0.6 s), and the stage's WallFront.
- Out of scope: everything outside the diff.
Completeness: every changed function was read to its end. The numstat is exactly Theme +1/-1, WardrobeRules +8/-1, WardrobeHarness +29/-3, Wardrobe +15/-2, WardrobeStage +9/-3, plus the manifest. The mirror did not change between 5240ee77 and fcbabd72.
Studio hashes match the 337a7026 manifest and the scripter's table:

| Script | bytes / djb2 |
|---|---|
| Theme | 70830 / 2879674340 |
| WardrobeRules | 22293 / 1046747069 |
| WardrobeHarness | 44926 / 111141170 |
| Wardrobe | 54744 / 3579998245 |
| WardrobeStage | 39774 / 1449083812 |
| MetaUI (unchanged) | 69386 / 3183157612 |
| CosmeticService (unchanged) | 16943 / 2494150656 |
| StatsService (unchanged) | 40407 / 1721791440 |
| Wear (unchanged) | 12272 / 2254300709 |
| WardrobeProbe (unchanged) | 47627 / 1429584352 |

The place has 143 scripts.
Play session: none. get_studio_state showed Edit only, and every read was in Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (master at 337a7026). Plus the 2 unmerged remote-audit findings, which are unchanged.
- R1 ServerScriptService/Server/Services/ClassKitService.luau:257 — FIX (deferred to K2) → issue #2. It stays below HIGH for the round-1 reasons: pre-existing, fully validated, the Gem path off until K3.
- R1 ServerStorage/VoxelTest/TrainingHarness.luau:4564 — FALSE POSITIVE. It is a Studio-only, log-only counter: MetaHarness.luau:4154 loads it, and only under Config.IsStudio (Main.server.luau:208). It is not blocking, so no GATE-CLEAN.

ROUND 1 FIXES:
- Round-1 #1 (Follow camera kept in the cage): applied exactly as I wrote it, and the code is correct. My prescription was incomplete, though. Keeping the rotation and clamping only the position drops the clone out of the strip (new #1 below).
- Round-1 #2 (cut() re-checks Mode and death): VERIFIED. An early closeNow leaves no half-built state:
  - closeNow: sequence += 1, then finish(reason) runs in full, because roomState is "Opening", not "Closed".
  - Input and connections: unbindInput unbinds the four names, which is a no-op when nothing is bound; disconnectAll finds none, because bindInput and watchRoom run only later in cut.
  - Stage: WardrobeStage.Leave returns at `if not s` (Enter has not run).
  - GUI: clearRoomGui finds no cards; resetOffer writes "" to the offer attributes.
  - Layout: WardrobeLayout.Leave finds `kept[panel]` nil, so it restores nothing, only clears Layout/Sheet, and hides the three containers and LockerPanel, which were hidden anyway.
  - Hooks: SetStageAway(false) runs, then EndRoom pairs the BeginRoom that TryOpen ran (openPanel nil, touch restored, onModal, sync3D(nil), renderHud).
  - Cover: WardrobeStage.Uncover(true) destroys the wipe GUI. We are inside the cover's onCovered, and drive() disconnected its Heartbeat before calling done().
  - runAfter: afterClose is nil (TryOpen cleared it), and the reasons "match"/"died" open nothing. hudHidden was never set.
- Round-1 #3 (bounded lists): VERIFIED. TickTimes keeps at most 2 * TicksPerSecondMax (8) entries; Debug's busiest-second count still exceeds 4 whenever the pacing would. Sparkle walks s.Temp backwards and drops finished bursts; Leave still destroys what is left.
- Round-1 #5 (`literal`): VERIFIED. `string.gsub(token, "%p", "%%%0")`, wrapped in parentheses, gives a pattern that matches only itself ("%{killer%}"; %-escaping non-magic punctuation is legal). The replacement is a function, so `%` in a DisplayName is safe.
- Theme:830: a comment only (+1/-1), PASS.
- The sweep's control: it does fail first (12 unclamped cameras outside the cage, on 4 cases × the 3 sampled angles 135°, 180° and 225°), so the sweep reaches the angles where the cage binds. But round 1's real assertion (inCage after clampToBox) cannot fail by construction, so the pair proved only that the clamp is reached. The new #1 adds a real assertion that can fail, with a control that does.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: The clamped Follow camera keeps its rotation, so at the front of the lap the clone sinks out of the expanded strip
Location: ReplicatedStorage.Shared.WardrobeRules:400-405 (FollowCamera), StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage:751-761 (stepCamera), ServerStorage.VoxelTest.WardrobeHarness:144, 336, 375-397 and 423-433 (mirror: ReplicatedStorage/Shared/WardrobeRules.luau:400)
Expected: the Follow shot shows the lapping clone's upper body in the 106 px strip at every lap angle, with the camera inside the room.
Actual: only Z binds the clamp. X stays in -14.4..-2.4 and Y stays at 11.8. Sliding the camera +5.2 studs in Z with the shot's rotation kept moves the subject in the image. At 844×390 the strip is y 66..172:

| Lap angle | Box centre (strip centre 395, 119) | Box y (strip 66..172) | Inside |
|---|---|---|---|
| 0° to 90° | (395, 119) | 72..168 | 100% |
| 120° | | 83..190 | 90% |
| 150° | | 96..217 | 67% |
| 180° | (328, 163) | 102..228 | 58% |

From about 105° to 255° (about 40% of the lap) the chest drops behind the sheet and the head sits on the strip's bottom edge. Phone772 is identical. The clamp never puts the camera inside the clone or the podium, or in front of the subject: at least 14.8 studs from the Upper box centre, 4.4 studs above the head top (Y 7.4), and depth to the target always > 0.
There is also a pre-existing ease defect in stepCamera: the follow is added after the lerp, but aimCamera captures CamFrom from a camera that already carries the follow. A zoom or sheet change mid-lap therefore eases from a doubled offset.
Impact: on phones, Drop Trail chip, sheet expanded, the clone is badly framed for about 1 s of each 2.4 s lap. This replaces round 1's wall with a cropped clone. It is Studio-only until Release 2.
Fix: luau-scripter — FollowCamera keeps the clamped position, then turns the camera with no roll so the box centre stays on the free rect's centre, and widens the FOV by the distance the cage took (capped at FovMax).
- Unclamped, it returns the solved shot moved, exactly: my port shows 0.0000° yaw and pitch deviation at lap angle 0.
- Clamped, the box centre lands on the strip centre at every angle. Worst inside: 99% at 844 and 772, 96% at 667 (FOV capped at 60, yaw up to +9.6°, pitch down to -37.5°).
- stepCamera eases toward the moving follow target, which also removes the doubled offset.
- The harness asserts the centre (±1 px), the FOV range and the cage. Its new control, round 1's clamp-only camera, puts the centre about 39-44 px off at 135°, 180° and 225°.
- Corners are deliberately not asserted: with FOV capped at 60 the Upper box's bounding corners overflow the 844 strip by up to 3 px at 180°.
Current code (WardrobeRules.luau:19):
```lua
	  FollowCamera(cf, angle)          the Follow shot's camera at a lap angle, kept inside Room.CameraBox
```
Replacement code:
```lua
	  FollowCamera(cf, fov, angle, viewport, free)  the Follow shot's camera and FOV at a lap angle: inside
	                                   Room.CameraBox, the Follow box centred on the free rect
```
Current code (WardrobeRules.luau:400-405):
```lua
-- The expanded strip's Follow camera at a lap angle: the shot solved at lap angle 0, moved with the clone, then kept
-- inside Room.CameraBox. The lap carries it up to 2 * Lap.Radius toward the front wall, past the cage's Z.
function WardrobeRules.FollowCamera(cf: CFrame, angle: number): CFrame
	return clampToBox(cf + (WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0)))
end
```
Replacement code (paste as-is):
```lua
-- The expanded strip's Follow camera at a lap angle: the shot solved at lap angle 0 (cf, fov), moved with the clone and
-- kept inside Room.CameraBox (the lap carries it up to 2 * Lap.Radius toward the front wall, past the cage's Z). Where
-- the cage stops it, it turns with no roll so the Follow box's centre stays on the free rect's centre, and its FOV widens
-- (to FovMax) by the distance the cage took, so the clone keeps its place and size. Unclamped, it is cf moved, exactly.
function WardrobeRules.FollowCamera(
	cf: CFrame,
	fov: number,
	angle: number,
	viewport: Vector2,
	free: Rect
): (CFrame, number)
	local offset = WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0)
	local raw = cf.Position + offset
	local position = clampToBox(cf + offset).Position
	local target = WardrobeRules.FollowBox(angle).Center
	local toTarget = target - position
	local kept = toTarget.Magnitude
	if kept < SOLVE.MinDistance then
		return cf + offset, fov
	end
	local camera = ROOM.Camera
	local half = math.tan(math.rad(fov) / 2) * (target - raw).Magnitude / kept
	local widened = math.clamp(2 * math.deg(math.atan(half)), camera.FovMin, camera.FovMax)
	local f = focalPx(widened, viewport)
	-- The free rect's centre as a camera-space ray (Project's convention: x right, y up, depth forward).
	local u = (free.X + free.W / 2 - viewport.X / 2) / f
	local v = -(free.Y + free.H / 2 - viewport.Y / 2) / f
	-- The no-roll yaw and pitch whose ray (dir + right * u + up * v) points at the target, in closed form.
	local heading = math.atan2(toTarget.X, toTarget.Z)
	local elevation = math.atan2(toTarget.Y, Vector2.new(toTarget.X, toTarget.Z).Magnitude)
	local s = math.sqrt(1 + v * v)
	local alpha = math.asin(math.clamp(math.sin(elevation) * math.sqrt(s * s + u * u) / s, -1, 1))
	local pitch = alpha - math.atan(v)
	local yaw = heading + math.atan2(u, s * math.cos(alpha))
	local look =
		Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
	return CFrame.lookAt(position, position + look), widened
end
```
Current code (WardrobeStage.luau:751-761):
```lua
	local alpha = if s.CamSeconds > 0 then (now - s.CamStart) / s.CamSeconds else 1
	local a = eased(Theme.Motion.EaseCam, alpha)
	local cf = s.CamFrom:Lerp(s.CamTo, a)
	local fov = s.CamFromFov + (s.CamToFov - s.CamFromFov) * a
	local free = s.Free
	if s.Lap and free and free.Detail and not reduced() then
		local _, row = WardrobeRules.ShotFor(s.Chip)
		if row.Detail == "Follow" then
			cf = WardrobeRules.FollowCamera(cf, s.LapAngle) -- moves with the lap, never past the cage
		end
	end
```
Replacement code (paste as-is):
```lua
	local alpha = if s.CamSeconds > 0 then (now - s.CamStart) / s.CamSeconds else 1
	local a = eased(Theme.Motion.EaseCam, alpha)
	local toCf, toFov = s.CamTo, s.CamToFov
	local free = s.Free
	if s.Lap and free and free.Detail and not reduced() then
		local _, row = WardrobeRules.ShotFor(s.Chip)
		if row.Detail == "Follow" then
			-- The ease runs toward the moving follow camera (CamFrom is what was on screen), so nothing doubles or snaps.
			toCf, toFov =
				WardrobeRules.FollowCamera(s.CamTo, s.CamToFov, s.LapAngle, viewportOf(camera), free)
		end
	end
	local cf = s.CamFrom:Lerp(toCf, a)
	local fov = s.CamFromFov + (toFov - s.CamFromFov) * a
```
Current code (WardrobeHarness.luau:144):
```lua
local FOLLOW_SAMPLES = 8 -- lap angles at which the Shots mark checks the Follow camera
```
Replacement code:
```lua
local FOLLOW_SAMPLES = 8 -- lap angles at which the Shots mark checks the Follow camera
local FOLLOW_CENTRE_PX = 1 -- the Follow box's centre stays this close to the free rect's centre
```
Current code (WardrobeHarness.luau:336):
```lua
	local followChecks, followUnclamped = 0, 0 -- the sweep, and its control: the lap offset with no clamp
```
Replacement code:
```lua
	-- The Follow sweep, and its controls: the lap offset with no clamp leaves the cage, and the clamp with the shot's
	-- own rotation (round 1's camera) drops the clone off the free rect's centre.
	local followChecks, followUnclamped, followOffCentre = 0, 0, 0
```
Current code (WardrobeHarness.luau:375-397):
```lua
						if free.Detail and row.Detail == "Follow" then
							for k = 0, FOLLOW_SAMPLES - 1 do
								local angle = 2 * math.pi * k / FOLLOW_SAMPLES
								local followed = WardrobeRules.FollowCamera(cf, angle)
								followChecks += 1
								if not inCage(followed.Position) then
									table.insert(
										fails,
										string.format(
											"%s follow at %.2f rad outside the cage",
											where,
											angle
										)
									)
								end
								local unclamped = cf
									+ (WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0))
								if not inCage(unclamped.Position) then
									followUnclamped += 1
								end
							end
						end
```
Replacement code (paste as-is):
```lua
						if free.Detail and row.Detail == "Follow" then
							local cage = ROOM.Room.CameraBox
							local centre = Vector2.new(free.X + free.W / 2, free.Y + free.H / 2)
							for k = 0, FOLLOW_SAMPLES - 1 do
								local angle = 2 * math.pi * k / FOLLOW_SAMPLES
								local target = WardrobeRules.FollowBox(angle).Center
								local followed, followFov =
									WardrobeRules.FollowCamera(cf, fov, angle, fixture.Viewport, free)
								followChecks += 1
								local label = string.format("%s follow at %.2f rad", where, angle)
								if not inCage(followed.Position) then
									table.insert(fails, label .. " outside the cage")
								end
								local at = WardrobeRules.Project(followed, followFov, fixture.Viewport, target)
								local off = (at - centre).Magnitude
								if off > FOLLOW_CENTRE_PX then
									table.insert(fails, string.format("%s %.0f px off centre", label, off))
								end
								if followFov < camera.FovMin - EPSILON or followFov > camera.FovMax + EPSILON then
									table.insert(fails, string.format("%s fov %.1f", label, followFov))
								end
								local unclamped = cf
									+ (WardrobeRules.LapPoint(angle) - WardrobeRules.LapPoint(0))
								if not inCage(unclamped.Position) then
									followUnclamped += 1
								end
								local clampOnly = unclamped.Rotation
									+ unclamped.Position:Max(cage.Min):Min(cage.Max)
								local drift = WardrobeRules.Project(clampOnly, fov, fixture.Viewport, target)
								if (drift - centre).Magnitude > FOLLOW_CENTRE_PX then
									followOffCentre += 1
								end
							end
						end
```
Current code (WardrobeHarness.luau:423-433):
```lua
	return mark(
		#fails == 0 and cases > 0,
		controlOutside > 0 and followUnclamped > 0,
		"%d cases, %d follow angles, %d fail%s | control %d corners outside, %d unclamped follow cameras outside the cage",
		cases,
		followChecks,
		#fails,
		if #fails > 0 then ": " .. failList(fails) else "",
		controlOutside,
		followUnclamped
	)
```
Replacement code (paste as-is):
```lua
	return mark(
		#fails == 0 and cases > 0,
		controlOutside > 0 and followUnclamped > 0 and followOffCentre > 0,
		"%d cases, %d follow angles, %d fail%s | control %d corners outside, %d unclamped follow cameras outside the cage, %d clamped-only follow cameras off centre",
		cases,
		followChecks,
		#fails,
		if #fails > 0 then ": " .. failList(fails) else "",
		controlOutside,
		followUnclamped,
		followOffCentre
	)
```
Expected PureMarks Shots evidence after the fix: "105 cases, 32 follow angles, 0 fail | control 8 corners outside, 12 unclamped follow cameras outside the cage, 12 clamped-only follow cameras off centre".
Frames session must check: on a phone at 844×390 with the sheet expanded on Drop Trail, take two stills, one with the clone behind the podium (lap angle about 0) and one at the front (about pi). Both must show the clone's upper body centred in the strip, with no wall, and no prop (corner rack, chair, side beams) between the camera and the clone.

#2 [LOW]: ClassKit_Buy handler with no client caller (R1, carried from K1)
Location: ServerScriptService.Server.Services.ClassKitService:257 (mirror: ServerScriptService/Server/Services/ClassKitService.luau:257)
Expected: every handler has a caller.   Actual: none until K2.
Impact: none live: the handler validates everything, and the Gem path is off until K3.
Fix: luau-scripter (K2) — wire WardrobeOffer.PriceRow.GemButton to `Net.Get("ClassKit_Buy"):FireServer(pack.Key)` (architecture-wardrobe.md section 8). If K2 drops the Gem path, delete the handler.

#3 [LOW]: WardrobeProbe's feedText still treats the feed tokens as patterns
Location: StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe:649-658 (mirror: .../Controllers/WardrobeProbe.luau:649)
Expected: the probe computes the expected feed line the way the room does.   Actual: raw-pattern gsub. The output is identical for "{killer}" and "{victim}".
Impact: none today. A future token containing `-`, `.` or `%` would make the Studio check disagree with a correct room: a false fail, never a player bug.
Answer to the Game Master: it need not change in this round. Change it on the next WardrobeProbe touch.
Fix: luau-scripter (next touch) — wrap both patterns as `(string.gsub(token, "%p", "%%%0"))`, the same escape Wardrobe.literal uses.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:82. The round adds no purchase path.
- ProcessReceipt count: 1, at ReceiptService:82. Nothing in this round touches it.
- PolicyService: not applicable; no paid random items or trading changed. The chest lines in WardrobeRules.lockedCase are untouched by this round.
- Free text between players: none. The feed line is still a Cosmetics row's Text plus DisplayName and "Practice Dummy", now replaced literally. No TextBox was added.
- Client-supplied amount/reward/position/outcome: none. No remote changed; Locker_Equip is unchanged.

VERIFIED CORRECT:
- Security: no remote, handler or FireServer added or changed (diff). The cut() re-check closes before any input, connection or stage exists. Studio-only controls are untouched.
- Data: no data code touched; StatsService is 40407 / 1721791440 in Studio.
- Memory and lifecycle:
  - cut()'s early closeNow ends in finish() with nothing half-built (see Round-1 #2 above).
  - TickTimes is capped at 8 entries; s.Temp drops finished bursts.
  - The new #1 changes no connection or lifetime: FollowCamera is pure, and stepCamera adds only locals.
- Cross-system:
  - FollowCamera's callers are exactly stepCamera and the harness sweep (a grep of the whole mirror). Both change together in #1.
  - FollowBox, Project, clampToBox, focalPx, SOLVE and ROOM are all in scope above FollowCamera.
  - viewportOf is defined at WardrobeStage:175, before stepCamera.
  - The sweep's locals `cf`, `fov`, `free`, `row`, `where`, `fixture`, `camera` and `EPSILON` are all in scope at WardrobeHarness:358-375.
- Conventions: --!strict kept, task.* only, no magic numbers outside named rows or test constants. FOLLOW_CENTRE_PX is a test tolerance, like PARITY_EPSILON.
- Not confirmed:
  - The new #1 framing on screen, and prop occlusion near the front corners (frames session, the two stills above).
  - Round-1 items still pending: walkthrough steps 4-10 and 12 by real input; the regression set under RoomOff; C133 Frames (Light, Test 7, glyphs, Look).

WAITING ON AIDEN:
- None new. The two standing studio_ui asks remain as filed: the place save once 2a passes, and the display-awake frames session.

FIX ORDER: #1 in one round, in this order: first the WardrobeRules.FollowCamera signature (the two callers break until they change), then WardrobeStage.stepCamera, then the WardrobeHarness constant, locals, sweep and mark return. Then mirror, mirror-gate, WardrobeHarness.PureMarks() in Edit (Shots evidence as above), and a FOCUSED re-review of those three functions. #2 goes to K2; #3 on the next WardrobeProbe touch.

VERDICT: NEEDS FIXES

---
GAME MASTER DECISION (2026-11-11): rework. #1 to luau-scripter in one round with the reviewer's replacement code (re-aim with no roll plus FOV widening, ease toward the moving target, centre/FOV/cage assertions with the clamp-only control). The scripter must also confirm that the solved shot's own rotation has no roll, since the closed form assumes it. #3 goes in the same round, since the next WardrobeProbe touch costs one surgical edit. #2 stays with K2.
