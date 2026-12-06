=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 1, recheck
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (Edit; place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-notes1-recheck.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md
Task: re-review the fix to issue #1 of luau-reviewer-polish-notes1.md, including the scripter's departure from my replacement code.
Scope: FOCUSED — MatchCamera read in full (334 lines), the Config rows by diff, ChestCutscene's stop path as already read; C82 in TrainingHarness and TrainingProbe read for masking only.
Completeness: the whole game-code diff against be6e4bb read; nothing unread in scope.
Play session: not checked. No Studio call made, so I did not read this Studio's Popper myself. Mirror stamped 2026-11-04T15:02:52Z, uncommitted.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The only game files in the diff are MatchCamera and Config, so no handler or remote changed and blind spot #21 does not apply here.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#2 [LOW]: A camera still moving back out can be read as the chosen zoom
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.MatchCamera:102-112   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MatchCamera.luau:102)
Expected: only a settled camera is read.   Actual: the engine pulls the camera in at once but lets it back out over a moment. The ray only looks to the camera's current distance plus 1, so it reads clear while the camera is on its way out, and that partial distance is stored.
Impact: a later clean read normally replaces it within 0.25 s. It lasts when something passes behind him again first, such as a row of posts while he runs, because that skips the next reads. If the queue fires right then, he comes back at, say, 7 instead of 10 until he scrolls. It is small and needs that timing, so it does not block. C82 cannot show it, because its legs stand still.
Fix: luau-scripter — at the next touch of MatchCamera, add the row and the local, and replace readHubZoom. C82's settle waits already give it two still reads.
Current code:
```lua
local function readHubZoom()
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType ~= Enum.CameraType.Custom or os.clock() < settledAt then
		return
	end
	local focus = camera.Focus.Position
	local offset = camera.CFrame.Position - focus
	if offset.Magnitude > 0 and not somethingBehind(focus, offset) then
		hubZoom = math.clamp(offset.Magnitude, hubMin, hubMax)
	end
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- In Config.Anim.Polish.MatchCamera, after ZoomSampleSeconds:
				ZoomStillStuds = 0.05, -- two reads this close mean the camera has stopped moving

-- In Controllers/MatchCamera, with the other locals:
local lastRead = -1 -- the distance at the last read, to tell a camera at rest from one on its way

-- Controllers/MatchCamera, replacing readHubZoom:
local function readHubZoom()
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType ~= Enum.CameraType.Custom or os.clock() < settledAt then
		return
	end
	local focus = camera.Focus.Position
	local offset = camera.CFrame.Position - focus
	local zoom = offset.Magnitude
	local still = math.abs(zoom - lastRead) <= CAMERA.ZoomStillStuds
	lastRead = zoom
	if still and zoom > 0 and not somethingBehind(focus, offset) then
		hubZoom = math.clamp(zoom, hubMin, hubMax)
	end
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: not applicable, no paid random or trading touched.
- Free text between players: none added.
- Client-supplied amount/reward/position/outcome: none; this fix sends nothing to the server.

VERIFIED CORRECT:
- The disagreement: the scripter is right on both points, and this is better than what I wrote.
  - The ray: mine would call glass and a truss "behind" when the engine's camera passes through them. Their rule matches what I know of Popper's canOcclude: total transparency under 0.25, collidable, not a truss, all players' characters ignored. Bots count in both, so a bot behind him is treated the same way.
  - The single read: I called keeping an old zoom "the safe way to be wrong", but that zoom was from the last match or the default. A player who chose 10 at a wall would have got 12.5. Reading all the time in the hub fixes that.
- Issue #1 is closed: the wall reading no longer sticks. The control reads 2.15 and the fix reads 10.00 in the same session, and a real wheel run outside the check agrees.
- Your six questions:
  1. The loop: one thread per client, started once at the end of Init behind `initialized`, so there is nothing to restart or leak. It does nothing outside Hub. With Polish off, MatchCamera is never required, so it never starts. I found nothing in it that can throw; if it ever did, the only loss is a stale hubZoom. Cost is fine on a low-end device: Interact's update already builds a RaycastParams and casts a longer ray every frame, about 15 times as often. Six casts need six see-through parts on one short line.
  2. settledAt and the token: limits cannot stay at Min = Max in the hub. The token only changes when the view leaves Hub, and those branches write their own limits. hubZoom is not written during the settle. The one path to a wrong hubZoom is #2 above; question 4 has a brief one that corrects itself.
  3. Chest cutscene: safe. The read skips anything but Custom. ChestCutscene.Stop restores type, CFrame and Focus in one thread with no yield, so no sample sees a mix. The restored pair has the pre-cut distance, and if that was pulled in, the same wall still reads as behind.
  4. Reset or hub spawn: across a swap in the hub the distance does not change. Leaving a match with a character slower than 1 s to arrive, the camera sits frozen at 0.5 or 12, and a sample can store that. The engine's own target is untouched, so the camera still goes to the right zoom and the next samples correct hubZoom within about 0.5 s of arrival. It only matters if another match starts in that gap, which real play cannot do. The same goes for the default camera read at join.
  5. _OldHubRead: not reachable outside Studio. `on and Config.IsStudio` is false live, its one caller is TrainingProbe, which is required under IS_STUDIO and asserts it, and readHubZoomOldWay runs only behind that flag.
  6. T17: strike it. The read at leaving is gone and no read happens during the settle, so a quick restart reuses the last good zoom. T19's hub half is closed; its third-person half stays.
- C82 cannot mask a failure on what it covers. Each leg requires the camera's own zoom back at the asked value, and the camera got that value at the push, so a later sample cannot heal it into a pass. The control turns the sampler off and fails as it should. The glass, ghost and truss legs require the engine and the read to agree, and the wall leg requires a real pull-in. Its gaps are #2 and the corner case the builder lists, both moving or edge cases rather than false passes.
- Publish safety: unchanged. The new Config rows are plain data read only in MatchCamera, which Polish off never loads. Theme, Net and server scripts are not in the diff.
- Not confirmed:
  - No code ran in this review.
  - The engine's corner tests are not modelled. A pulled-in read from one lasts only until the next clear sample.
  - Popper is copied from Studio's version. If a live client's copy differs, the cost is a skipped read or one short read.
  - A real second client and a phone's pinch zoom remain unproven, as the builder says.

WAITING ON AIDEN:
- None

FIX ORDER: #2 at the next touch of MatchCamera, not blocking. Strike T17 and narrow T19.

VERDICT: PASS
