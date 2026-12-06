=== REVIEW REPORT ===
Cycle: VoxelWars one-shot, polish round, notes 1
Studio: f2b7f7d3-892c-40f6-8a9b-95b3c389e97f (Edit; place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-polish-notes1.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-polish.md and C:\Users\aiden\.claude\plans\floofy-wobbling-hamming.md
Task: review the fix round for Aiden's five Gate A play notes: forced first person, Training's view button, hold-to-place, sword grip and the gate's move.
Scope: MEDIUM — MatchCamera read in full (270 lines) and Interact read in full (395 lines); ClientMain, ViewModel, TrainingPanel, Config and CutsceneProbe read by diff; integration points checked in MatchService, LobbyService, MetaUI, Hud, ItemShop, MatchHud and ChestCutscene; TrainingHarness and TrainingProbe searched for live reach and masking only.
Completeness: every in-scope game file read to its last line or through its whole diff. The tree was committed as be6e4bb while I worked, so I read 051b6dc..be6e4bb. Its mirror stamp is still 2026-11-04T14:22:40Z and the tree is clean.
Play session: not checked. I made no Studio call.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The gate is blind to Net.Get handlers (#21), so I checked the claim by hand and it holds: no server script, Net or Theme is in the diff. MatchCamera only listens to the existing Hud_Title on the client.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 0)

#1 [MEDIUM]: The hub zoom is read from a camera the engine has pulled in, so a wall behind the player becomes their zoom
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.MatchCamera:66-72 and :75-79   (mirror: StarterPlayer/StarterPlayerScripts/Controllers/MatchCamera.luau:66)
Expected: Aiden's "my screen zoom" stays his own; the header says "at the zoom the player had before the match".   Actual: rememberHub measures camera to Focus after the engine's occlusion step, which moves the camera in front of anything solid behind the player. The player's chosen zoom is then gone, because LockFirstPerson forces 0.5 and backToHub pushes the reading back as the new zoom.
Impact: he waits in the hub with a stall, wall or bot behind him. The queue fires and rememberHub reads, say, 3. After the match the hub camera sits at 3 and stays there until he scrolls. With a wall right behind him it can read close to 1, which is first person in the hub, hand included. This is much easier to reach than T17, and it is the kind of zoom surprise his note was about. T19's reading of 3.13 came from this same formula, so the behaviour is confirmed, though I did not run this exact path. C75 cannot catch it: it compares the hub zoom afterwards with its start zoom, read by this same formula, so a pulled-in start passes.
To verify: stand with a wall about 2 studs behind, start a match, leave, read Debug().hubZoom. The control is the old function, which should read about 2.
Fix: luau-scripter — add the rows and replace the two functions below. This also closes T17 (see question 5). If a reading is doubtful, the last good one stands.
Current code:
```lua
local function rememberHub()
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Custom then
		local zoom = (camera.CFrame.Position - camera.Focus.Position).Magnitude
		hubZoom = math.clamp(zoom, hubMin, hubMax)
	end
end

-- Classic keeps the old zoom until a limit moves it, so Min pushes it out, and the hub's limits come back after.
local function backToHub()
	zoomToken += 1
	local mine = zoomToken
	player.CameraMode = Enum.CameraMode.Classic
```
Replacement code (complete function or block, paste as-is):
```lua
-- In Config.Anim.Polish.MatchCamera, after ZoomPushFrames:
				ZoomSettleSeconds = 1, -- after a push, how long the camera may still be on its way to the restored zoom
				PopSlack = 1, -- studs past the camera that count as something behind it

-- In Controllers/MatchCamera, with the other locals:
local settledAt = 0 -- before this, a restored zoom may not have arrived

-- Controllers/MatchCamera, replacing rememberHub and the top of backToHub:
-- What the player chose, as near as it can be read. The engine pulls the camera in front of anything behind the
-- player, and a restored zoom takes a moment to arrive. Either way the distance is not their choice, so the last
-- good reading stands.
local function rememberHub()
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType ~= Enum.CameraType.Custom or os.clock() < settledAt then
		return
	end
	local focus = camera.Focus.Position
	local offset = camera.CFrame.Position - focus
	local zoom = offset.Magnitude
	if zoom > 0 then
		local character = player.Character
		local ignore: { Instance } = if character then { character } else {}
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		params.RespectCanCollide = true
		if workspace:Raycast(focus, offset.Unit * (zoom + CAMERA.PopSlack), params) then
			return
		end
	end
	hubZoom = math.clamp(zoom, hubMin, hubMax)
end

-- Classic keeps the old zoom until a limit moves it, so Min pushes it out, and the hub's limits come back after.
local function backToHub()
	zoomToken += 1
	local mine = zoomToken
	settledAt = os.clock() + CAMERA.ZoomSettleSeconds
	player.CameraMode = Enum.CameraMode.Classic
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, untouched by this round.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: not applicable, no paid random or trading touched.
- Free text between players: none added; no TextBox in the new code.
- Client-supplied amount/reward/position/outcome: none. The only new send is the release click, on the existing Block_Action with a block key and a face normal, and the server re-checks it as before.

VERIFIED CORRECT:
- Your six questions:
  1. Left in LockFirstPerson with a hidden arrow, or Over with Min = Max, in the hub: I found no route.
     - Mode goes nil in LeaveMatch and again in SendToLobby. Every exit goes through them: [L], Eliminate's delay, Close after End, an early Close, a failed build, and Training's stuck-arena path. Respawn leaves Mode set, and First holds with `alive` tracking the new character. A kick or crash removes the client.
     - wanted() tests nil first, so matchOver, thirdPerson and clipView cannot override the hub. backToHub restores the limits after 2 frames, guarded by the token.
     - matchOver can only be set by VICTORY!, DRAW or GAME OVER, and those three come only from Match.End. It clears on nil, and new matches are seconds apart, so a stale true cannot carry over.
  2. Arrow and mouse: aiming needs First and alive and no modal, and all four menus report through applyModal.
     - The shop, the Training panel and the legacy menu each have a Modal close. MetaUI panels refuse to open in a match.
     - The load cannot miss a state. Init ends with apply(), which reads Mode, and the spawn then calls applyModal(), which reads all four flags. Until then the old `MouseIconEnabled = true` branch runs.
     - Dead shows an arrow over a locked mouse, which is cosmetic and nothing needs it.
     - One gap I am not filing: the legacy Leave button cannot be clicked in first person, but it exists only if MatchHud fails to bind, and that fallback is not a real state in this place.
  3. Writers: the header holds. In game code, CameraMode, both zoom limits and MouseIconEnabled are written only by MatchCamera, plus ClientMain's branch before it loads. CutsceneProbe also writes them, Studio only. ChestCutscene writes CameraType, CFrame, Focus, FOV and CameraSubject, never these. rememberHub already skips it while Scriptable, and a match start aborts it on the character swap.
  4. Hold-to-place: no stale value places a block or blocks placing past a re-press.
     - SetEnabled(false) and a menu mid-hold: rmbDown goes false, so the release is not a click, and a new press is needed.
     - A press on UI or while disabled sets nothing.
     - Death mid-hold: the server refuses while dead. On the new life a stale pressLook can only spend the hold, never place elsewhere.
     - Item change mid-hold: placeBlock re-reads the item, as the old code did.
     - A press in First that ends in Over: the server refuses once the match has ended.
     - A stuck rmbDown after losing window focus was always possible; the turn limit now stops it sooner.
  5. T17 (the builder's #1, rememberHub reads 12): barely reachable in real play. It needs a new match within about a second of leaving, before the zoom spring settles. A queue has 4-10 s countdowns and needs a menu, so the only way is joining a countdown that is about to end, and the gate is over 3.5 s away. The result is a wrong hub zoom until he scrolls. Issue #1's settledAt closes it, so it can be struck off with that fix.
  6. Debug hooks: none is reachable by a player in a published build. With Polish off, ClientMain never requires MatchCamera or ViewModel, DebugAim only reads, and no remote or bindable leads to any of them. With Polish on, their only callers are in TrainingProbe, which is required under IS_STUDIO and asserts it. The clip viewer tab is still IS_STUDIO only. A client running its own code could call them, but it could also set CameraMode directly, so forced first person is a client-side rule by nature, with no server effect.
- Off path, Theme.Polish false: identical.
  - Interact: PLACE_GUARD is false, so placeSpent and pressFree never change and both new tests short-circuit. placeBlock does what the old block did, and aimRay takes the old line.
  - ClientMain: matchCamera stays nil, so applyModal runs the old write.
  - Config: new rows are plain data read only behind Polish.
  - Theme, Net and every server script are not in the diff.
- Load order: Stance, ViewModel and MatchCamera each run in their own thread with no order between them. TrainingPanel's require waits on MatchCamera if it is still loading, and its calls are safe before Init.
- ViewModel: `VM.ItemOffset[def.Tool]` with a nil Tool reads nil safely. Block keeps its old rest through its Turn row, and Gun is unchanged. Whether the sword looks right is Aiden's call.
- Gate: only two Config rows moved, and TrainingService reads the range from the built part. The Training_Enter comment still holds, since the gate is now further from the spawn.
- Test code: I found nothing that masks a real failure. The probes write no MatchCamera state except _LetGo in controls. pressPrompt's turn matches what a player must do for a prompt to be live, and C62's change only makes its "off" step real.
- Not confirmed:
  - No code ran in this review.
  - Issue #1's ray is untested, and it can keep an older zoom when a wall sits just beyond the camera. That is the safe way to be wrong.
  - Still only for Aiden or a real device: real mouse drags, phone, feel, and a second client, as the builder lists.

WAITING ON AIDEN:
- None

FIX ORDER: #1, then a FOCUSED re-review with C75 and the wall case run. Strike T17 with it. T19 stays filed for the third-person views, but its note should now point here for the hub.

VERDICT: NEEDS FIXES
