=== REVIEW REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments). Review round 2 covers the client core (S3 Phase 1 and fix round 3's client parts) and S2 Phase 2b-1's server and config diffs.
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351). I made no Studio call this round, as instructed. I reviewed the offline tree C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\gate-s2b\src-mirror\ (30 files).
- Its 15 changed files hash (FNV-1a 32) exactly to the Studio hashes that S3, fix round 3 and S2 2b-1 report: c09d7a51, 9b1681f2, 5dc0b800, 5fc26163, 74092ff9, 60fe8b2a, 5998256c, eee858e4, e4b9447f, cfa70900, dcfb7ee2, 0dc2d4b0, 3f27e5d8, 14b9d30d, 421f4246.
- The untouched services still hash to round 1's values: SetService 7b98ac80, ProgressionService 530bea9a, RhythmService 25430b65, MonetizationService 402cfd3c, PlayerData 677e66b3, PlayerSchema 30860893.
Report path: T-Interactive/games/drop/reports/c2/luau-reviewer-2-client-core.md. I did not write it, because this run writes nothing; the Game Master files this text.
Architecture:
- reports/c2/roblox-architect-showtime.md (FD1-FD8)
- reports/c2/experience-designer-build.md (the HANDOFF)
- experience-spec-showtime.md section 4
- base: reports/09 rev 3.1, reports/06 rev 3, architecture.md rev 2
Task:
- S3 Phase 1: ClientState, Sfx, MusicSync, CameraRig, CrowdFx, StageFx, Hud, Notify, DropClient, plus the Balance and Content values.
- Fix round 3's client parts.
- S2 Phase 2b-1: Assets DJ ids, flushSwaps, the VenueBuildStyle check.
Scope: MEDIUM.
- 13 scripts read in full (13,147 lines): ClientState 2378, StageFx 3907, Hud 1825, CrowdFx 1645, AnimSync 566, Notify 533, CameraRig 510, MusicSync 419, DropClient 349, BeatInput 334, Assets 273, Sfx 258, ButtonFeel 154.
- Read in part:
  - Panels: its changed regions with context.
  - Balance and Content: S3's hunks and every key the client reads.
  - StageService:612-651 and Main:650-726 (the 2b-1 blocks).
  - SetService:150-400.
  - HoloShop's tag writes.
  - The ToastStack, Ticker and RivalPanel build chunks.
- 24 integration points checked.
- Out of scope:
  - Showtime and ShowFx: run S4, not written yet.
  - S2 Phases 1-2a: round 1 passed them, and their hashes are unchanged.
  - Runtime behaviour: the S3 Phase 2 and S2 Phase 2b-2 play checks.
Completeness: every in-scope script was read to its last line, and the counts match. Panels:351-589 and :790-1039 were not re-read, because the diff against the Phase 0 mirror shows no change there.
Play session: none. I made no Studio call.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
I checked by hand the things the gates cannot see:
- Remotes, purchases, data: none of the 17 diffs against the Phase 0 mirror adds or removes a remote, handler, purchase-prompt or DataStore line.
- Animation ids: each of the 14 new animation literals (8 DJ ids from 2b-1, 6 Meshy ids) is in content/assets.json "verified" (251 rows). Assets.Animations has 26 keys and none is "".
- The fixes below are checked: I applied every replacement block below to scratch copies of this tree, and each "current code" block occurs exactly once.
  - StyLua 2.5.2 --check and Selene 0.29.0, run with the drop's stylua.toml and selene.toml, are clean on the 12 patched files.
  - --!strict stays on line 1.
  - Machine-readable edit list: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\review2-tools\edits.txt (format "@@@ path startLine endLine", then the replacement lines).
  - Patched copies: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\8ea24262-9490-4cb6-a108-472cc1d1159e\scratchpad\review2-verify\

ISSUES: 12 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 10)

#1 [MEDIUM]: Showtime's ready flag stays on after a Showtime that failed to boot, so every fallback stands down with nothing in its place
Location: StarterPlayer.StarterPlayerScripts.DropClient:59-61 and :224-225; Client.ClientState:1801-1811 (mirror: StarterPlayer/StarterPlayerScripts/DropClient.client.luau:59, :224; StarterPlayer/StarterPlayerScripts/Client/ClientState.luau:1801)
Expected: DropClient's own contract: a module that throws in its require, init or start "is skipped ... and the rest go on". S3's contract: "whenever Showtime is absent, every module plays as it did before Showtime".
Actual:
- The ready flag is one-way, and the S3 contract has Showtime set it from its own init (ClientState:1808-1811).
- DropClient skips a Showtime whose init throws after that call, or whose start throws (DropClient:204-206, 219-221), but nothing clears the flag.
- Every reader then stands down:
  - Notify:359: no BossResultCard; shouts go to ClientState.Shout, which nothing listens to; no GearLanded or VenueBooked toast.
  - Hud:898: no MovingDayCard.
  - CameraRig:346: no Moving Day pull-back.
  - StageFx:2505 and :2589: VOLT gets no intro and no reaction, and the panel holds a frozen VOLT until the count-in.
  - StageFx:3295: no VenueDoors or CrowdChant.
- S4's init will need() its ShowGui hooks, and ClientState.need errors by design on a missing piece. ui-designer polishes ShowGui in step 7, so a renamed hook is a realistic way to get there.
Impact: one bad hook name removes the boss result, every shout, two toasts, the Moving Day card and VOLT's reactions for every player. The only symptom is one "Showtime.init failed" warning.
Fix: luau-scripter — DropClient sets the ready flag after the start loop, only when Showtime started.
- Amend the S4 contract: Showtime never calls setShowtimeReady.
- Nothing needs the flag earlier: every showtimeReady() read (Notify:359, Hud:898, CameraRig:346, StageFx:2505, :2589, :3295) happens at event time, never in an init or a start.
Current code (DropClient:59-61):
```lua
-- Showtime's modules: when one is absent it is skipped quietly (every other module then plays its
-- moments as before Showtime; ClientState.showtimeReady() stays false).
local OPTIONAL: { [string]: boolean } = { ShowFx = true, Showtime = true }
```
Replacement code:
```lua
-- Showtime's modules: when one is absent it is skipped quietly (every other module then plays its
-- moments as before Showtime; ClientState.showtimeReady() stays false).
local SHOWTIME = "Showtime"
local OPTIONAL: { [string]: boolean } = { ShowFx = true, [SHOWTIME] = true }
```
Current code (DropClient:224-225):
```lua
script:SetAttribute(HOOK_STARTED, #started)
script:SetAttribute(HOOK_SKIPPED, table.concat(skipped, ","))
```
Replacement code:
```lua
script:SetAttribute(HOOK_STARTED, #started)
script:SetAttribute(HOOK_SKIPPED, table.concat(skipped, ","))

-- Showtime takes over the moments the other modules leave to it (Moving Day, BossResultCard, the
-- shouts, the GearLanded and VenueBooked toasts, VOLT's intro and reaction, VenueDoors) only once
-- it really runs: its require, init and start all succeeded. Readiness is set here and nowhere
-- else, so a Showtime that fails anywhere in its boot leaves the game playing as before Showtime.
local clientState: any = nil
local showtimeRuns = false
for _, entry in started do
	if entry.name == "ClientState" then
		clientState = entry.module
	elseif entry.name == SHOWTIME then
		showtimeRuns = true
	end
end
if clientState and showtimeRuns then
	clientState.setShowtimeReady()
end
```
Current code (ClientState:1801-1811):
```lua
-- The moment director runs (Showtime's init calls setShowtimeReady): Notify, CameraRig, StageFx,
-- Hud and CrowdFx leave their moments to it. False with no Showtime module, and every module then
-- plays as it did before Showtime (the fallbacks: Moving Day, BossResultCard, ShoutBanner, toasts).
function ClientState.showtimeReady(): boolean
	return _showtimeReady
end

-- Showtime only, once, from its init.
function ClientState.setShowtimeReady()
	_showtimeReady = true
end
```
Replacement code:
```lua
-- The moment director runs (DropClient sets it once Showtime's require, init and start succeeded):
-- Notify, CameraRig, StageFx, Hud and CrowdFx leave their moments to it. False with no Showtime
-- module, or one that failed to boot, and every module then plays as it did before Showtime (the
-- fallbacks: Moving Day, BossResultCard, ShoutBanner, toasts).
function ClientState.showtimeReady(): boolean
	return _showtimeReady
end

-- DropClient only, once, after Showtime's start returned. Showtime itself never calls it.
function ClientState.setShowtimeReady()
	_showtimeReady = true
end
```

#2 [MEDIUM]: The roll-call cheer never ends: after a booth's first venue move, its crowd cheers through every later Gap and the first beats of every song
Location: Client.CrowdFx:147-149, :207, :364, :1261-1272, :1487-1491; Client.StageFx:3311-3319 (mirror: .../Client/CrowdFx.luau:1261, .../Client/StageFx.luau:3311)
Expected: FD3.1 and S3's own claim (P8): the roll call cheers once, on beats 0.. of the song after the swap.
Actual:
- The cheer never ends:
  - CrowdFx keeps one end beat per booth, _cheerUntil (207). It compares that beat with the heard beat of whatever clock runs now (364) and never clears it: there is no reset on Track (1487-1491).
  - With the swap now landing at a track's end, S3 stores 0 + pieces x step (1270-1271).
  - Every later track's beats run from about -6..-20 in its Gap up to 0. So `rolling` is true through every later Gap and on beats 0..pieces x step of every later song: the near fans play Crowd_Cheer and the rest put their hands up (374, 389-391).
  - Phase 0 had the same leak with a larger window (the swap beat + pieces). S3 changed the window's shape, not its lifetime.
- The moved-clock case: CrowdFx:1270 and StageFx:3316 both test "past the old track's end" with beat >= lengthBeats().
  - ClientState.applyTrack fires a still-pending Swap after _clockStart has moved (2083-2091). That happens whenever the Gap arrives before the swap beat is heard, i.e. the audio offset exceeds the replication delay. The beat is then negative.
  - CrowdFx's window then ends inside the Gap, so there is no cheer at beat 0.
  - StageFx's nextBeat goes negative: the roll call fires one piece per Beat from beat 0 and loses the Reduced Motion pace (Fx.RmRollCallBeats 2).
Impact:
- Every player's first booking (Garage → Club, in the first minutes) puts that booth's crowd in cheer mode in every Gap and at the start of every song for the rest of the session.
- Every client sees it.
Fix: luau-scripter — keep the cheer as a window on one track clock, and drop windows of older clocks on Track.
- A cheer cued past the old track's end waits for the next clock.
- Treat beat < 0 as "past the end" in both modules.
Current code (CrowdFx:147-149):
```lua
-- A Showtime mood asked for a booth (or every booth): its row, until which heard beat (nil: until
-- cleared) on which track clock, and the beat it began.
type ShowMood = { row: CrowdMood, untilBeat: number?, startBeat: number, track: number }
```
Replacement code:
```lua
-- A Showtime mood asked for a booth (or every booth): its row, until which heard beat (nil: until
-- cleared) on which track clock, and the beat it began.
type ShowMood = { row: CrowdMood, untilBeat: number?, startBeat: number, track: number }

-- A roll call's cheer: heard beats from..untilBeat on one track clock (a TrackStartTime). One cued
-- on the old track's closing beats has no clock yet: the next track's Track signal gives it one.
type Cheer = { from: number, untilBeat: number, track: number? }
```
Current code (CrowdFx:207):
```lua
local _cheerUntil: { [number]: number } = {} -- booth -> beat when its roll call ends
```
Replacement code:
```lua
local _cheers: { [number]: Cheer } = {} -- booth -> its roll call's cheer
```
Current code (CrowdFx:364):
```lua
	local rolling = (_cheerUntil[booth] or -math.huge) > beat
```
Replacement code:
```lua
	local cheer = _cheers[booth]
	local rolling = cheer ~= nil
		and cheer.track == ClientState.trackStart()
		and beat >= cheer.from
		and beat < cheer.untilBeat
```
Current code (CrowdFx:1261-1272):
```lua
-- Moving Day: the booth's near fans cheer through the roll call (one gear per beat, or per
-- Fx.RmRollCallBeats under Reduced Motion). A swap that lands on the old track's closing beats rolls
-- from beat 0 of the next track, as StageFx's roll call does.
local function onSwap(booth: number)
	local model = ClientState.booth(booth)
	local gear = if model then model:FindFirstChild("Gear") else nil
	local pieces = if gear then #gear:GetChildren() else 0
	local step = if ClientState.reducedMotion() then Balance.Fx.RmRollCallBeats else 1
	local beat = ClientState.beatNow()
	local first = if beat >= ClientState.lengthBeats() then 0 else math.floor(beat) + 1
	_cheerUntil[booth] = first + pieces * step
end
```
Replacement code:
```lua
-- Moving Day: the booth's near fans cheer through the roll call (one gear per beat, or per
-- Fx.RmRollCallBeats under Reduced Motion), on one track clock only. A swap past the old track's
-- end (heard on its closing beats, or in the coming track's Gap when the clock moved first) cheers
-- on beats 0.. of the coming track, as StageFx's roll call does.
local function onSwap(booth: number)
	local model = ClientState.booth(booth)
	local gear = if model then model:FindFirstChild("Gear") else nil
	local pieces = if gear then #gear:GetChildren() else 0
	local step = if ClientState.reducedMotion() then Balance.Fx.RmRollCallBeats else 1
	local beat = ClientState.beatNow()
	if beat >= ClientState.lengthBeats() then
		_cheers[booth] = { from = 0, untilBeat = pieces * step, track = nil } -- the next clock's
		return
	end
	local first = if beat < 0 then 0 else math.floor(beat) + 1
	_cheers[booth] =
		{ from = first, untilBeat = first + pieces * step, track = ClientState.trackStart() }
end
```
Current code (CrowdFx:1487-1491):
```lua
	ClientState.Track:Connect(function()
		_bossWin = false
		table.clear(_hushUntil)
		table.clear(_cueCache)
	end)
```
Replacement code:
```lua
	ClientState.Track:Connect(function()
		_bossWin = false
		table.clear(_hushUntil)
		table.clear(_cueCache)
		-- A cheer waiting for a clock takes this one; a cheer on an older clock is over for good.
		local track = ClientState.trackStart()
		for booth, cheer in _cheers do
			if cheer.track == nil then
				cheer.track = track
			elseif cheer.track ~= track then
				_cheers[booth] = nil
			end
		end
	end)
```
(The ordering holds: applyTrack fires a pending Swap before Track, so a moved-clock cheer already carries the new clock when Track arrives and is kept.)
Current code (StageFx:3311-3319):
```lua
	local rm = ClientState.reducedMotion()
	local beat = ClientState.beatNow()
	booth.rollCall = {
		queue = queue,
		index = 1,
		nextBeat = if beat >= ClientState.lengthBeats() then 0 else math.floor(beat) + 1,
		step = if rm then Fx.RmRollCallBeats else 1,
		factor = if rm then Fx.RmBurstFactor else 1,
	}
```
Replacement code:
```lua
	local rm = ClientState.reducedMotion()
	local beat = ClientState.beatNow()
	-- Past the old track's end (its closing beats, or the coming track's Gap when the clock moved
	-- before the swap beat was heard) the roll call starts on beat 0 of the coming track.
	local afterEnd = beat < 0 or beat >= ClientState.lengthBeats()
	booth.rollCall = {
		queue = queue,
		index = 1,
		nextBeat = if afterEnd then 0 else math.floor(beat) + 1,
		step = if rm then Fx.RmRollCallBeats else 1,
		factor = if rm then Fx.RmBurstFactor else 1,
	}
```

#3 [LOW]: The zone creep snaps 2° when the camera leaves or returns to the booth shot
Location: Client.CameraRig:492-508 (mirror: .../Client/CameraRig.luau:492)
Expected: FD3.6 and spec section 2: the creep is a framing that winds in and out smoothly.
Actual:
- The creep is subtracted after the blend, and only in mode Booth (505-507). _lastPose (501), where every next blend starts, never includes it.
- A headline wide shot, the lineup or a Showtime shot that starts In The Zone jumps the FOV by +2° in one frame.
- The blend back to Booth ends 2° wide, then snaps in.
Impact: a 4% zoom pop at both ends of those moves; cosmetic.
Fix: luau-scripter — apply the creep to the booth pose before the blend, so _lastPose holds what is on screen.
Current code (CameraRig:492-508):
```lua
	local pose = modePose(now)
	if pose == nil then
		return -- nothing to frame yet (the world has not streamed in)
	end
	local from = _from
	if from and _fromSeconds > 0 and now - _fromAt < _fromSeconds then
		pose =
			lerpPose(from, pose, ClientState.ease(Motion.EaseCam, (now - _fromAt) / _fromSeconds))
	end
	_lastPose = pose
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	local creep = if _mode == Modes.Booth and juiceAllowed() then zoneCreep(now) else 0
	camera.CFrame = pose.cframe * shakeOffset(now)
	camera.FieldOfView = pose.fov + punchOffset(now) - creep
end
```
Replacement code:
```lua
	local pose = modePose(now)
	if pose == nil then
		return -- nothing to frame yet (the world has not streamed in)
	end
	-- The zone's creep is part of the booth shot's pose, so a blend into or out of it (the headline
	-- wide shot, a Showtime shot, the lineup) starts from the field of view on screen.
	if _mode == Modes.Booth and juiceAllowed() then
		local creep = zoneCreep(now)
		if creep ~= 0 then
			pose = { cframe = pose.cframe, fov = pose.fov - creep }
		end
	end
	local from = _from
	if from and _fromSeconds > 0 and now - _fromAt < _fromSeconds then
		pose =
			lerpPose(from, pose, ClientState.ease(Motion.EaseCam, (now - _fromAt) / _fromSeconds))
	end
	_lastPose = pose
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	camera.CFrame = pose.cframe * shakeOffset(now)
	camera.FieldOfView = pose.fov + punchOffset(now)
end
```

#4 [LOW]: Without a CameraFade overlay, fadeShot puts the camera in mode Showtime but never frames the shot
Location: Client.CameraRig:207-217 (mirror: .../Client/CameraRig.luau:207)
Expected: a Reduced Motion fadeShot frames its shot (S3 contract).
Actual:
- fadeShot parks the pose in _fadeShot and _fadeShotPose (439-441) for stepFade to take at the fade's middle (235-240).
- With no TapGui.CameraFade, fadeCut switches mode at once (209-213) and never takes the pose. Mode Showtime with a nil _shotPose frames the booth (153), CameraRig.shot() returns nil, and a stale _fadeShot is left for the next fade.
Impact: only on a client without TapGui.CameraFade. A Reduced Motion moment then shows no shot while reporting mode Showtime.
Fix: luau-scripter — take the pending shot in the no-overlay branch too.
Current code (CameraRig:207-217):
```lua
-- Reduced Motion: cut to mode (or stay, with nil) under a NightInk cross-fade.
local function fadeCut(mode: string?)
	if _fade == nil then
		if mode then
			setMode(mode, 0)
		end
		return
	end
	_fadeAt = os.clock()
	_fadeTo = mode
end
```
Replacement code:
```lua
-- Reduced Motion: cut to mode (or stay, with nil) under a NightInk cross-fade. Without the
-- CameraFade overlay the cut is immediate, and a cut to a Showtime shot still takes its shot.
local function fadeCut(mode: string?)
	if _fade == nil then
		if mode then
			setMode(mode, 0)
			if mode == Modes.Showtime then
				_shot = _fadeShot
				_shotPose = _fadeShotPose
			end
		end
		_fadeShot = nil
		_fadeShotPose = nil
		return
	end
	_fadeAt = os.clock()
	_fadeTo = mode
end
```

#5 [LOW]: Fix round 3 #2 (Panels scroll keep): a close or panel switch during the 0.35 s pop-in saves the clamped scroll position
Location: Client.Panels:644-648 (mirror: .../Client/Panels.luau:644)
Expected: a list comes back exactly where it was, whatever the timing.
Actual:
- While _restoring[frame] is true, the engine still clamps CanvasPosition to the scaled range, and restoreScroll pushes it back on every Scale step.
- hidePanel saves list.CanvasPosition (646) without checking that flag. So a close (G again) or a switch to another panel (openPanel → hidePanel(current, false), 687-689) during the pop-in saves the clamped value: in fix round 3's own measurement, 1166 instead of 1372 at Scale 0.85.
Impact: the list reopens a little short; cosmetic. The rest of the added block is correct (see VERIFIED CORRECT).
Fix: luau-scripter — keep the saved position while a pop-in is restoring it.
Current code (Panels:644-648):
```lua
	local list = listOf(frame)
	if list and frame.Visible then
		_scrolls[frame] = list.CanvasPosition -- before the shrink clamps it; openPanel puts it back
	end
	_restoring[frame] = nil
```
Replacement code:
```lua
	local list = listOf(frame)
	-- Mid pop-in the engine still clamps the List to the scaled range and the kept position is the
	-- truth (the pop-in is restoring it); otherwise read it before the shrink clamps it.
	if list and frame.Visible and not _restoring[frame] then
		_scrolls[frame] = list.CanvasPosition
	end
	_restoring[frame] = nil
```

#6 [LOW]: A Reduced Motion unbox sweep pops on part-way up when the governor delays its light
Location: Client.StageFx:2906-2911, with stepSweep at 2923-2941 (mirror: .../Client/StageFx.luau:2906)
Expected: FD3.4 under Reduced Motion: the spot only fades on and off at the piece's centre.
Actual:
- stepSweep runs the Reduced Motion brightness every frame from sweep.at, which is set at the call (2903). The light itself only comes on when flashSoon runs (2906).
- After another bright change on that booth in the last 1/Fx.MaxFlashHz (0.33 s), that ON waits. The sine is then already up to sin(0.33π), so the spot jumps from off to about 2.6 in one frame.
- Outside Reduced Motion the same wait makes the sweep start part-way across the piece.
Impact: under Reduced Motion, a snap where the spec asks for a fade. It is still a single governed brightness jump, so the limit of 3 per second holds.
Fix: luau-scripter — start the sweep's clock when its light is allowed on.
Current code (StageFx:2906-2911):
```lua
	flashSoon(boothKey(boothIndex), function()
		if booth.sweep == sweep then
			light.Brightness = if rm then 0 else Showtime.UnboxSpotBrightness
			setWant(light, true)
		end
	end)
```
Replacement code:
```lua
	flashSoon(boothKey(boothIndex), function()
		if booth.sweep == sweep then
			-- The sweep runs from the frame its light may come on: a governor wait never starts the
			-- Reduced Motion fade part-way up, or the sweep part-way across the piece.
			sweep.at = os.clock()
			light.Brightness = if rm then 0 else Showtime.UnboxSpotBrightness
			setWant(light, true)
		end
	end)
```

#7 [LOW]: Sfx.playThen never plays its second sound if the first key gets an SfxShape stopAfter
Location: Client.Sfx:181-191 (mirror: .../Client/Sfx.luau:181)
Expected: CrowdAww then Applause (Notify:378), whatever shape CrowdAww has.
Actual: playThen waits for Sound.Ended. S3's new stopAfter (Sfx:167-170) ends a play with Stop(), which fires Stopped, not Ended. CrowdAww has only a volume today (Balance:443). A later trim of CrowdAww would silently drop the Applause after every boss loss.
Impact: latent; nothing breaks today.
Fix: luau-scripter — play the second sound on whichever of Ended or Stopped fires first.
Current code (Sfx:181-191):
```lua
-- first, then second when first ends (at once when first is silent): CrowdAww then Applause.
function Sfx.playThen(first: string, second: string)
	local sound = Sfx.play(first)
	if sound == nil then
		Sfx.play(second)
		return
	end
	sound.Ended:Once(function()
		Sfx.play(second)
	end)
end
```
Replacement code:
```lua
-- first, then second when first ends (at once when first is silent): CrowdAww then Applause. A
-- first key with an Audio.SfxShape stopAfter ends through Stop(), which fires Stopped, not Ended.
function Sfx.playThen(first: string, second: string)
	local sound = Sfx.play(first)
	if sound == nil then
		Sfx.play(second)
		return
	end
	local followed = false
	local function follow()
		if not followed then
			followed = true
			Sfx.play(second)
		end
	end
	sound.Ended:Once(follow)
	sound.Stopped:Once(follow)
end
```

#8 [LOW]: The S2 #7 rule keeps only one frame between a joiner's profile and its crowd rises
Location: Client.CrowdFx:221, :960-1010, :1348-1349; Shared.Config.Balance:593-594 (mirror: .../Client/CrowdFx.luau:960)
Expected: the crowd rises that come with a join or an owner change never run in.
Actual:
- An owner counts as settled at the end of the first frame that shows the player's Fans attribute (997-1009). Rises in any later frame run in (965-979).
- ProgressionService.publish writes Fans (:275) before setFans shows the cards (:315), in the same server frame. If that join burst reaches the client over two frames (a large replication, or one lost packet), the joiner's fans run in from the pit sides.
Impact: occasionally a joining booth's pit runs in instead of standing; cosmetic. P5 in Studio cannot show it, because Studio has no network delay.
Fix: luau-scripter — count rises as gameplay only Showtime.RunInSettleSeconds (1 s) after the owner settled.
Current code (Balance:593-594):
```lua
		RunInStuds = 13,
		RunInBeats = 2,
```
Replacement code:
```lua
		RunInStuds = 13,
		RunInBeats = 2,
		-- A booth's newly shown fans run in only once its owner's profile (the Fans attribute) has
		-- been there this long: the rises of a join or an owner change can land a frame later.
		RunInSettleSeconds = 1,
```
Current code (CrowdFx:221):
```lua
local _settled: { [number]: number } = {} -- booth -> the owner whose profile was there before
```
Replacement code:
```lua
local _settled: { [number]: number } = {} -- booth -> the owner whose profile was there before
local _settledAt: { [number]: number } = {} -- booth -> os.clock that owner counted as settled
```
Current code (CrowdFx:960-1010):
```lua
-- The arrivals of this frame: a booth's newly shown fans and rows run in or wait when its owner's
-- profile was already there (a gameplay rise), and simply stand there at a join or an owner change
-- (run S2's issue #7) or on a booth that is not animated. A fan already running keeps its path
-- through a tier change at a bar line: the run lives on the slot, not on its clone.
local function settleArrivals()
	for booth, list in _arrivals do
		if #list > 0 then
			local owner = ClientState.boothOwner(booth)
			local live = owner > 0 and _settled[booth] == owner and animatedBooth(booth)
			for _, slot in list do
				if slot.visible and live and slot.runAt == NOT_RUNNING then
					if _held[booth] then
						waitSlot(slot)
					else
						startRun(slot, RUN_SIDES)
					end
				end
			end
			table.clear(list)
		end
	end
	for booth, list in _rowArrivals do
		if #list > 0 then
			local owner = ClientState.boothOwner(booth)
			local live = owner > 0 and _settled[booth] == owner and animatedBooth(booth)
			for _, row in list do
				if row.visible and live then
					if _held[booth] then
						waitRow(row)
					else
						startRise(row)
					end
				end
			end
			table.clear(list)
		end
	end
	-- A booth's owner counts as settled once the profile's Fans attribute is there (the next
	-- frame's rises are gameplay; this frame's came with the profile).
	for booth = 1, Balance.Stage.BoothCount do
		local owner = ClientState.boothOwner(booth)
		if owner <= 0 then
			_settled[booth] = nil
		elseif _settled[booth] ~= owner then
			local player = Players:GetPlayerByUserId(owner)
			if player and player:GetAttribute(Attr.Fans) ~= nil then
				_settled[booth] = owner
			end
		end
	end
end
```
Replacement code:
```lua
-- A booth's rises count as gameplay once its owner's profile (the Fans attribute) has been there
-- for Showtime.RunInSettleSeconds: a join's or an owner change's own rises land before that.
local function settledOwner(booth: number, owner: number): boolean
	return owner > 0
		and _settled[booth] == owner
		and os.clock() - (_settledAt[booth] or math.huge) >= Showtime.RunInSettleSeconds
end

-- The arrivals of this frame: a booth's newly shown fans and rows run in or wait when its owner's
-- profile was already there (a gameplay rise), and simply stand there at a join or an owner change
-- (run S2's issue #7) or on a booth that is not animated. A fan already running keeps its path
-- through a tier change at a bar line: the run lives on the slot, not on its clone.
local function settleArrivals()
	for booth, list in _arrivals do
		if #list > 0 then
			local owner = ClientState.boothOwner(booth)
			local live = settledOwner(booth, owner) and animatedBooth(booth)
			for _, slot in list do
				if slot.visible and live and slot.runAt == NOT_RUNNING then
					if _held[booth] then
						waitSlot(slot)
					else
						startRun(slot, RUN_SIDES)
					end
				end
			end
			table.clear(list)
		end
	end
	for booth, list in _rowArrivals do
		if #list > 0 then
			local owner = ClientState.boothOwner(booth)
			local live = settledOwner(booth, owner) and animatedBooth(booth)
			for _, row in list do
				if row.visible and live then
					if _held[booth] then
						waitRow(row)
					else
						startRise(row)
					end
				end
			end
			table.clear(list)
		end
	end
	-- A booth's owner counts as settled once the profile's Fans attribute is there; its rises are
	-- gameplay Showtime.RunInSettleSeconds after that (settledOwner).
	for booth = 1, Balance.Stage.BoothCount do
		local owner = ClientState.boothOwner(booth)
		if owner <= 0 then
			_settled[booth] = nil
			_settledAt[booth] = nil
		elseif _settled[booth] ~= owner then
			local player = Players:GetPlayerByUserId(owner)
			if player and player:GetAttribute(Attr.Fans) ~= nil then
				_settled[booth] = owner
				_settledAt[booth] = os.clock()
			end
		end
	end
end
```
Current code (CrowdFx:1348-1349, inside runIn):
```lua
	local owner = ClientState.boothOwner(booth)
	if owner > 0 and _settled[booth] == owner then
```
Replacement code:
```lua
	local owner = ClientState.boothOwner(booth)
	if settledOwner(booth, owner) then
```

#9 [LOW]: VOLT's long entrance (4.2 s) leaves about 0.16 s for network delay in the 6 s boss Gap
Location: ReplicatedStorage.Shared.Config.Content:1033-1043 (VoltEntrance longSeconds 4.2), with Balance:171 (Set.BossGapSeconds 6)
Expected: FD1: the long version plays when the window holds it. FD7's 3.6 s left about 0.76 s of slack.
Actual:
- The window closes at countInStart - HudReturnSeconds. At the boss row's 145.13 BPM that is 6 - 3 x 60/145.13 - 0.4 = 4.36 s after the server's Gap start, plus the player's audio offset.
- The client learns of the Gap one replication delay later. So a first-time player gets the short version whenever:
  - one-way delay plus a frame exceeds about 0.16 s, or
  - their calibration offset is below about -0.16 s.
Impact: on mobile networks many first-time players see the short entrance; nothing breaks.
Fix: Game Master — decide before run S4. Option 1: S4 picks the version against the server's Gap start (TrackStartTime - Set.BossGapSeconds) and applies Showtime.MinTimeScale to that first pick. Option 2: the one-line gap change below (+0.5 s per boss set).
Current code (Balance:171):
```lua
		BossGapSeconds = 6,
```
Replacement code (option 2 only):
```lua
		BossGapSeconds = 6.5, -- room for VOLT's 4.2 s long entrance, the count-in and latency
```

#10 [LOW]: S3 #2: three Showtime tunables are module constants, and ZONE_EXIT_BEATS is duplicated
Location: Client.Hud:176-180, Client.CameraRig:56, Shared.Config.Balance:473 and :590
Expected: every tunable lives in Config.Balance. The two modules must also share one value: FD3.6's two-beat wind-down applies to both the trail and the camera creep.
Actual: GHOST_TRANSPARENCY 0.5, GHOST_THICKNESS 2 (spec 4.2) and ZONE_EXIT_BEATS 2 are named constants, and ZONE_EXIT_BEATS is defined in both Hud and CameraRig.
Impact: none at runtime. A tune needs two script edits that must stay equal.
Fix: luau-scripter — add Balance rows Ui.GhostRingTransparency, Ui.GhostRingThickness and Showtime.ZoneExitBeats, and have both modules read them. That is my answer to S3 #2.
Current code (Balance:473):
```lua
		ApproachFadeInFraction = 0.3,
```
Replacement code:
```lua
		ApproachFadeInFraction = 0.3,
		-- The count-in's ghost approach rings (experience-spec-showtime.md 4.2): their ChromeShade
		-- stroke's transparency and thickness (px).
		GhostRingTransparency = 0.5,
		GhostRingThickness = 2,
```
Current code (Balance:590):
```lua
		ZoneTrailRings = 3,
```
Replacement code:
```lua
		ZoneTrailRings = 3,
		ZoneExitBeats = 2, -- leaving the zone winds the creep and the trail down over these beats
```
Current code (Hud:176-180):
```lua
-- The ghost count-in rings (experience-spec-showtime.md 4.2): hollow ChromeShade strokes, 2 px, at
-- half transparency, closing exactly like the real ring.
local GHOST_TRANSPARENCY = 0.5
local GHOST_THICKNESS = 2
local ZONE_EXIT_BEATS = 2 -- FD3.6: leaving the zone winds the trail down over two beats
```
Replacement code:
```lua
-- The ghost count-in rings (experience-spec-showtime.md 4.2): hollow ChromeShade strokes at
-- Ui.GhostRingTransparency and Ui.GhostRingThickness px, closing exactly like the real ring.
local GHOST_TRANSPARENCY = Ui.GhostRingTransparency
local GHOST_THICKNESS = Ui.GhostRingThickness
local ZONE_EXIT_BEATS = Balance.Showtime.ZoneExitBeats -- FD3.6: the trail winds down over these
```
Current code (CameraRig:56):
```lua
local ZONE_EXIT_BEATS = 2 -- FD3.6: leaving the zone winds the creep out over two beats
```
Replacement code:
```lua
local ZONE_EXIT_BEATS = Showtime.ZoneExitBeats -- FD3.6: leaving the zone winds the creep out
```

#11 [LOW]: S2 #11's stale DJ-id comments are still there, and StageFx has one more
Location:
- Shared.Config.Content:876 and :885
- Client.AnimSync:21
- Client.StageFx:44
Expected: comments that match Assets (all 26 animation ids are filled).
Actual: four comments still say DJ_GrooveRm or the DJ ids are "".
Impact: none (comments only).
Fix: luau-scripter — replace these four comment lines, one for one:
- Content:876
  - from: `		-- weight. Its id is "" until it is authored and published, so AnimSync falls back.`
  - to: `		-- weight.`
- Content:885
  - from: `	-- Showtime's DJ moves (reports/c2 FD4): R15 clips authored in code, ids "" until published.`
  - to: `	-- Showtime's DJ moves (reports/c2 FD4): R15 clips authored in code by run S1, published.`
- AnimSync:21
  - from: `-- - A key whose id is "" (DJ_GrooveRm today) or whose LoadAnimation fails returns nil, and the`
  - to: `-- - A key whose id is "" or whose LoadAnimation fails returns nil, and the`
- StageFx:44
  - from: `--   only while DJ_Groove cannot play (DJ_GrooveRm is "" today).`
  - to: `--   only while DJ_Groove (DJ_GrooveRm under Reduced Motion) cannot play.`

#12 [LOW]: Reviewer-1 #6 is still open: the crowd bed follows the booking, not the room on stage (carried, S3 #4)
Location: Client.MusicSync:50, :79, :137-161, :397 (mirror: .../Client/MusicSync.luau:137)
Expected: the room's sound changes together with its look, at the swap.
Actual: applyBed scales by ClientState.venueRow().crowdBedMult (155), and runs on Section.Venue (397). Both change at the booking, up to a song before the swap.
Impact: the Garage bed jumps to the Club level in the middle of a song; cosmetic.
Fix: luau-scripter, once the Game Master routes it — take crowdBedMult from your booth's Backdrop VenueId, and re-apply the bed whenever that Backdrop is replaced.
Current code (MusicSync:50):
```lua
local BED_KEY = "CrowdBed" -- the Audio.Sfx key holding the crowd bed's id
```
Replacement code:
```lua
local BED_KEY = "CrowdBed" -- the Audio.Sfx key holding the crowd bed's id
local BACKDROP_NAME = "Backdrop" -- your booth's room (StageService swaps it at a track's end)
```
Current code (MusicSync:79):
```lua
local _hushes: { [string]: Ramp } = {}
```
Replacement code:
```lua
local _hushes: { [string]: Ramp } = {}
local _stageWatch: RBXScriptConnection? = nil -- your booth's Backdrop swaps re-apply the bed
```
Current code (MusicSync:137-161):
```lua
-- The crowd bed: looped while its Audio.Sfx id is real, at your venue's level.
local function applyBed()
	local bed = _bed
	if bed == nil then
		return
	end
	local contentId = Sfx.contentId(BED_KEY)
	if contentId == nil then
		if bed.IsPlaying then
			bed:Stop()
		end
		return
	end
	if bed.SoundId ~= contentId then
		bed.SoundId = contentId
	end
	bed.Looped = true
	bed.Volume = Audio.CrowdBedVolume
		* ClientState.venueRow().crowdBedMult
		* stepVolume(Audio.SfxVolumeSteps, Keys.SfxVolume)
		* Sfx.shapeVolume(BED_KEY)
	if not bed.IsPlaying then
		bed:Play()
	end
end
```
Replacement code:
```lua
-- The room on your stage: your booth's Backdrop VenueId (it changes when the swap lands, at a
-- track's end), else your venue (no booth or backdrop yet). A booking moves VenueIndex up to a song
-- earlier, so the bed follows the room, not the booking (reviewer-1 #6).
local function stageVenue(): Content.Venue
	local booth = ClientState.ownBooth()
	local backdrop = if booth then booth:FindFirstChild(BACKDROP_NAME) else nil
	local venueId = if backdrop then backdrop:GetAttribute(Content.Attributes.VenueId) else nil
	local row = if type(venueId) == "string" then Content.VenueById[venueId] else nil
	return row or ClientState.venueRow()
end

-- The crowd bed: looped while its Audio.Sfx id is real, at the level of the room on your stage.
local function applyBed()
	local bed = _bed
	if bed == nil then
		return
	end
	local contentId = Sfx.contentId(BED_KEY)
	if contentId == nil then
		if bed.IsPlaying then
			bed:Stop()
		end
		return
	end
	if bed.SoundId ~= contentId then
		bed.SoundId = contentId
	end
	bed.Looped = true
	bed.Volume = Audio.CrowdBedVolume
		* stageVenue().crowdBedMult
		* stepVolume(Audio.SfxVolumeSteps, Keys.SfxVolume)
		* Sfx.shapeVolume(BED_KEY)
	if not bed.IsPlaying then
		bed:Play()
	end
end

-- Your booth (again): the bed is re-applied whenever its Backdrop is replaced (the swap lands).
local function watchStage()
	local watch = _stageWatch
	if watch then
		watch:Disconnect()
		_stageWatch = nil
	end
	local booth = ClientState.ownBooth()
	if booth then
		_stageWatch = booth.ChildAdded:Connect(function(child: Instance)
			if child.Name == BACKDROP_NAME then
				applyBed()
			end
		end)
	end
	applyBed()
end
```
Current code (MusicSync:397):
```lua
	ClientState.on(ClientState.Section.Venue, applyBed)
```
Replacement code:
```lua
	ClientState.OwnBooth:Connect(watchStage)
	watchStage()
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:464 (FNV 402cfd3c, unchanged). No client code acts on a finished purchase: Panels:754-756 only prompts, and PromptGamePassPurchaseFinished is handled on the server (MonetizationService:465). No purchase line in any diff.
- ProcessReceipt count: 1, at MonetizationService:464.
- PolicyService: not applicable. Nothing random or tradable is sold (Products:12), and Showtime adds no paid item.
- Free text between players: none. No TextBox in any script or built hook (FD6; the build's verify chunk passed 26 new GuiObjects with no TextBox).
  - Every new on-screen string is a fixed Content.Copy row (ShowGo, ShowCountHint, the Show* rows), all glyphs Emoji 12 or older.
  - Player names appear only in the server's shout DisplayName, which is unchanged.
- Client-supplied amount, reward, position or outcome: none. No remote was added or changed.
  - The client's six sends are BeatInput:107 (tap times) and ClientState:1341, 1409, 1441, 1477, 1539 (indexes or intents).
  - Every Showtime hook is client-local presentation.

VERIFIED CORRECT:
- Security:
  - No handler, remote, purchase or DataStore code changed in any diff.
  - DevShowtime stays Studio-only on the server (round 1).
  - Nothing new on the client sends anything.
- Data:
  - PlayerSchema 30860893 and PlayerData 677e66b3 are unchanged, so SCHEMA_VERSION 1 needs no migration.
  - S2 Phase 2b-1 landed as written:
    - flushSwaps (StageService:619-651) is review-1 #1's replacement byte for byte, including its 5-line comment.
    - checkShowtimeRows (Main:695-704) ends with review-1 #2's block. The comment at Main:658-661 carries the build-style clause.
    - checkShowtimeRows is check 17 of 17 in CHECKS (Main:708-726). Balance.Showtime.VenueBuildStyle is "Print", which passes.
    - The 8 DJ ids in Assets:41 and :45-51 match the 2b-1 report.
- Memory and lifecycle:
  - Every new connection is made once, in init: ShowtimeChanged and Zone in Hud, CameraRig and CrowdFx; Track in Notify; HoloTagButton's Visible signal in Hud. None is added per booth, per character or per moment, and StageFx.bindDj still unbinds first.
  - No new per-frame allocation beyond CFrame math:
    - CrowdFx and StageFx reuse _moveParts and _moveCFrames.
    - Run-ins, the wave, ghost rings, zone trails, the cinematic fade and the sweep allocate nothing per frame.
    - A tier ring is created once per bloom and destroyed after TierRingSeconds (StageFx:1514-1536).
    - backRowHands returns the pooled _hands list.
  - Every hold ends:
    - Light holds and crowd holds release when the next track plays (StageFx:3334-3339, CrowdFx:1492-1498).
    - Show moods end with their track clock (CrowdFx:316-327).
    - Notify's skips clear on Track (487-489).
    - The RivalPanel hold becomes countInStart() at the Gap's first frame (StageFx:3600-3606).
  - VOLT's win turn:
    - Yaw about the bounding-box centre, then a roll about the feet (StageFx:3533-3564).
    - The rig goes back to rigRest when the wobble ends, on hideRival, on any non-win clip and under Reduced Motion. The pose is continuous at both ends: yaw 2π, roll 0 at the wobble's end.
    - Rival_Bow follows when the win shot stops playing, or 0.35 s after a start that never came (stepBow, 3568-3591).
    - No turn under Reduced Motion: turnAt is set only when Reduced Motion is off (3581-3583), and a toggle mid-turn resets it (3538-3541).
- Cross-system:
  - ClientState readers:
    - countInStart reads TrackStartTime and TrackBpm straight from the attributes (1123-1131), so it is right in a Gap's first frame.
    - SetState now fires from onRender after applyTrack (2330-2337). Its two subscribers, CrowdFx and StageFx, read only attributes.
    - wallDockX equals FD6's clamp((cx + 96) / 192, 0.09, 0.91), and RivalPanel's AnchorPoint (0.5, 0) (world/p0-w1-7:119) makes centre docking right.
    - tickerY uses the Ticker's rest Y of 0.96 and LetterboxY 0.9 (ui/c2-4-ticker:64-79).
    - setShowtime fires only on a change and passes a frozen copy.
    - Signal handlers are each pcall-guarded (ClientState:387-395).
  - Notify's placeStack: ToastStack has AnchorPoint (0.5, 1) and offset 0 (ui/p0-s3-6-cards:223-226), so its bottom lands Ui.TagRingGapPx above the Ticker's top.
  - Fallback routing works with Showtime absent: every showtimeReady() read is at event time.
  - HoloTagButton lock (Hud:1353-1375):
    - Active false takes the tag out of BeatInput's blocker test (BeatInput:227).
    - Interactable false stops Activated, which drives both HoloShop's buyGear (HoloShop:529) and ButtonFeel's UiTap (ButtonFeel:102).
    - While the HUD is hidden, its gated pieces are Visible false, so BeatInput's hitTest (182-184) passes taps on to onTap, which publishes the Prediction a skip needs.
    - Accepted behaviour: during the 0.2 s fade-out, a tap on a still-visible HUD button stays with that button, so it does not skip. This only happens in a Gap.
  - Camera:
    - shotOverdue (CameraRig:291-297) sends a held shot home at countInStart - 0.4 or on any playable beat.
    - A shot requested during a playable beat is undone in the same frame before it renders: goHome blends from the last booth pose.
    - Wide shots stay refused in mode Showtime (onHeadlineStart needs mode Booth).
  - Hud:
    - The count-in digits run on the coming track's clock, and GO shows only for the count-in that ran (_countTrack).
    - The ghost rings close on -3..-1 with a 2 px ChromeShade stroke at transparency 0.5 and fade in like the real rings.
    - TAP hides while the digits show.
    - CountHint shows only below Tutorial.DoneStep and never during the fade.
  - MusicSync CountTick:
    - plays on raw beats -3..-1 of every Gap (274-295);
    - is skipped while calibrating and when it would sound later than ResyncDriftSeconds;
    - adds BeatClick only while it is wanted.
  - Sfx stopAfter: a per-pooled-Sound serial means a stale stopAfter never stops a newer play (Sfx:142-147, 159-170). Shape volumes stay at or below 2, enforced by Balance's load assert (726-740).
  - Photosensitivity (Fx.MaxFlashHz 3): every new brightness change goes through flashSoon or flashAllowed:
    - tier ring creation (StageFx:1469);
    - venue light hold, snap and release (1854, 1898, 1828);
    - sweep on and off (2906, 2877);
    - fireAll, through testGear's flashAllowed (1244);
    - impostor decal swaps (CrowdFx:631-633).
    - LightStepSeconds 0.4 is at least 1/3 s.
    - The camera's Reduced Motion overlay is NightInk at 0.5, never white, and there is no white or red full-screen flash.
  - Reduced Motion paths:
    - fadeShot cuts (CameraRig:408-410).
    - Digits fade (Hud:1114-1127), and Trail1 stays still (1284-1285).
    - Run-ins and rises fade (CrowdFx:878, 920-923, 1521-1523).
    - The tier ring fades without growing (StageFx:1527).
    - The sweep is a sine (2933-2937), and VOLT does not turn.
  - Fix round 3, all landed:
    - Font fallback (ClientState:733-797, now also ShowGui).
    - DesktopHint beside the ring, and hidden while the tag shows (Hud:1017-1028, 725).
    - TapHint's stroke fades with its text (673-695).
    - CROWD steps aside during your DROP banner (748-750).
    - Locked or capped ADD buttons are inactive (Panels:336-341).
  - Fix round 3 #2, my judgement: the added scroll-keep block is correct apart from #5:
    - one Scale-changed connection per panel, made once at init (Panels:1089-1096);
    - it restores only while _restoring is set;
    - a newer open or a close cancels it by token (703-708);
    - under Reduced Motion it restores at once (712).
- Conventions:
  - --!strict is line 1 in all 30 files.
  - No wait, spawn, delay or loadstring; every new delay uses task.*.
  - New Showtime values come from Balance.Showtime or the build's look attributes, except #10.
  - Copy lines are Content.Copy rows.
  - Selene and StyLua are clean (the gate).
- Not confirmed:
  - The S3 Phase 2 play checks P0-P19, and S2 Phase 2b-2. For #2, add a check: book a venue, let two more tracks play, and confirm the booth's near fans are back on Crowd_Groove in the second Gap and on beat 1 of the third track.
  - S3 #1 (strict types never analyzer-checked), my judgement:
    - I read every new function for strict-mode errors and found none.
    - The one unusual pattern is a module-table forward reference: CameraRig.fadeShot is used at :409 before its definition at :425. Phase 0 already has the same pattern at ClientState:920 and :1084.
    - Confirm with Studio's Script Analysis once the play sessions end.
  - Engine behaviour this code assumes:
    - Active false plus Interactable false lets taps through to TapZone (the Phase 0 setEnabled pattern).
    - Sound.Stopped fires on Stop(), but Ended does not (#7).
    - BossCleared's Ui_Notify is applied before BossActive false from the same server frame (the hold path, StageFx:2585-2592 with 3600-3606).
  - The visual axis of VOLT's turn on the Meshy rig (P7).
  - Notes for run S4 (no S3 change needed):
    - Showtime must not call setShowtimeReady (after #1).
    - Showtime must always clear its cinematic state with setShowtime(nil), even when a moment errors. A stale cinematic flag would hide the HUD again on a later track's closing beats (Hud:1433-1434).
    - Showtime must guard its own onRender: an error there keeps readiness on.
    - Use ClientState.font for ShowCard's styles, so the font fallback applies.
    - Tolerate a skipped ShowFx.
    - Set skipToast for GlowUnlocked before that message can arrive.
    - Review-1 #4 (when the bow comes) still needs the architect's call.

WAITING ON AIDEN:
- None. The existing studio_ui ask (save the place) already covers this cycle's writes; I add no new gate.

FIX ORDER:
1. #1, before run S4 starts (it changes S4's contract).
2. #2 (independent of #1).
3. Then #3-#8, #10 and #11, in any order. Every block is a unique exact-string edit of the current text, and none overlaps another:
   - CrowdFx: #2 and #8
   - CameraRig: #3, #4 and #10
   - Balance: #8 and #10
4. #9 and #12 wait on the Game Master's call.

VERDICT: NEEDS FIXES
