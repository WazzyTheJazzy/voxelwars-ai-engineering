--!strict
-- CameraRig: the locked world camera (architecture.md A:504-513; revision 3 E6; revision 3.1 RB11;
-- Showtime in reports/c2/roblox-architect-showtime.md FD1, FD3 and FD7, run S3).
-- Every frame it sets workspace.CurrentCamera to Scriptable at your booth's CameraPoint (found by tag
-- CameraPoint and its BoothIndex; Arena.WideShot is BoothIndex 0 and frames a player with no booth)
-- with FieldOfView Balance.Camera.Fov. Both are read every frame, never cached, so world-builder's
-- CameraPoint tune and the Fov in Balance apply as they are.
-- Moves (each skipped under Reduced Motion, which cuts or cross-fades instead):
-- - Intro: on your booth, from the CameraPoint pushed back Camera.IntroBackStuds to it over
--   Camera.IntroSeconds (Motion.EaseCam); Reduced Motion cuts straight in.
-- - Punch on your drop's downbeat (cameraKick on): FOV - Camera.PunchFovDelta in Camera.PunchInSeconds,
--   back in Camera.PunchOutSeconds. Shake (cameraKick on): Camera.ShakeStuds over Camera.ShakeSeconds,
--   on your downbeat with Pyro Cannons and whenever StageFx calls shake().
-- - Headline: eases (Motion.EaseCam) to WideShot at Camera.WideFov for Camera.WideShotBeats, then
--   back; skipped while a panel is open, in a boss row, or away from the booth shot (so never during
--   a Showtime shot).
-- - Moving Day (your booth's SwapBeat): pulls back Camera.IntroBackStuds and pushes in over
--   Camera.MovingDaySeconds, only while Showtime is not running (its Venue Unlock replaces it).
-- - Lineup: setLineup(true) holds the wide shot (SettingsPanel's LineupButton), false returns.
-- - Showtime shots (mode Showtime; Showtime is the only caller): playShot eases to a Content.Shots
--   pose (eye and look x measured from your booth's centre x) over the given seconds; fadeShot cuts
--   to one (or home) under a NightInk cross-fade; releaseShot eases home. A shot is refused with no
--   booth, a panel open or the lineup held, and goes home by itself when your booth is lost, once a
--   playable beat sounds, and at the count-in's window (ClientState.countInStart() less
--   Showtime.HudReturnSeconds, over Showtime.SkipReturnSeconds), so the camera is home for every tap.
--   The story (reports/c4/roblox-architect-story.md, run S6): a shot row whose frame is "world"
--   (Content.Values.ShotWorld) is placed at absolute x and needs no booth (the booth-less Cold Open
--   keeps its shots, from the NoBooth wide shot too); a shot goes home once ClientState.tapDue()
--   holds while a track plays, else at ClientState.windowEnd() (SceneUntil in a story scene, never at
--   the idle menu or with no booth). Test hook ShowGui StoryCameraInPlay counts the frames a shot
--   was still held when a beat had to be tapped (one per held shot; it must stay 0).
-- - In The Zone (ClientState.zone()): the booth shot's FOV creeps in Showtime.ZoneCreepFov over
--   Showtime.ZoneCreepBeats and back out over two beats when it ends; none under Reduced Motion or
--   with cameraKick off. At its full creep the DJ stays inside RB11's framing box (FD3.6).
-- - Reduced Motion: no punch, shake, creep or moves; the headline, the lineup, Moving Day and the
--   Showtime shots become a Camera.RmFadeSeconds cross-fade of TapGui.CameraFade (NightInk, never
--   white) to Camera.RmOverlayTransparency and back, the camera cutting at its middle.
-- The HUD never moves. The mode is published through ClientState.setCameraMode (HoloShop hides its
-- tag off the booth shot, Hud shows YouTag in the wide shot, CrowdFx goes all impostor).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)

type Pose = { cframe: CFrame, fov: number }
type DropEvent = ClientState.DropEvent

local Camera = Balance.Camera
local Motion = Balance.Motion
local Showtime = Balance.Showtime
local Modes = ClientState.CameraModes
local Phases = ClientState.Phases

local FADE_NAME = "CameraFade"
local FADE_MIDPOINT = 0.5 -- a cross-fade darkens over its first half and clears over its second
local MOVE_TURN = 0.5 -- Moving Day pulls back over its first half and pushes in over its second
local CLEAR = 1 -- the overlay's BackgroundTransparency when it shows nothing
local PYRO_GEAR = "sparks" -- your downbeat shakes the camera once you own the Pyro Cannons
local SHOT_X, SHOT_Y, SHOT_Z = 1, 2, 3 -- Content.Shots eye and look: { x offset, world y, world z }
local ZONE_EXIT_BEATS = Showtime.ZoneExitBeats -- FD3.6: leaving the zone winds the creep out
local HOOK_IN_PLAY = Content.Attributes.StoryCameraInPlay

local CameraRig = {}

local _mode: string = Modes.NoBooth
local _modeStart = os.clock()
local _from: Pose? = nil -- the pose a blend starts from
local _fromAt = 0
local _fromSeconds = 0
local _lastPose: Pose? = nil
local _wideUntilBeat = 0
local _lineup = false
local _introDone = false
local _punchAt = -math.huge
local _shakeAt = -math.huge
local _fadeAt = -math.huge
local _fadeTo: string? = nil -- the mode a cross-fade cuts to at its middle
local _fade: Frame? = nil
local _rng = Random.new()
local _shot: string? = nil -- the Content.Shots id held in mode Showtime
local _shotPose: Pose? = nil
local _fadeShot: string? = nil -- the shot a pending cross-fade cut lands on
local _fadeShotPose: Pose? = nil
local _zoneOn = false
local _zoneAt = -math.huge -- os.clock of the last zone change
local _zoneSeconds = 0 -- how long the creep takes to reach its new target
local _zoneFrom = 0 -- the creep (degrees) when the zone last changed
local _shotWorld = false -- the held shot (or the pending cut's) is a world shot: it needs no booth
local _fadeShotWorld = false
local _showGui: ScreenGui? = nil
local _inPlay = 0 -- StoryCameraInPlay
local _inPlayCounted = false -- this held shot was counted already

local function lerpPose(a: Pose, b: Pose, alpha: number): Pose
	return { cframe = a.cframe:Lerp(b.cframe, alpha), fov = a.fov + (b.fov - a.fov) * alpha }
end

local function boothPose(): Pose?
	local index = ClientState.boothIndex()
	local point = if index > 0 then ClientState.cameraPoint(index) else nil
	return if point then { cframe = point.CFrame, fov = Camera.Fov } else nil
end

local function widePose(): Pose?
	local point = ClientState.wideShot()
	return if point then { cframe = point.CFrame, fov = Camera.WideFov } else nil
end

-- A pose moved back along its own view axis (a CFrame looks down -Z).
local function backed(pose: Pose, studs: number): Pose
	return { cframe = pose.cframe * CFrame.new(0, 0, studs), fov = pose.fov }
end

-- A Content.Shots row framed on the world (absolute x, no booth needed).
local function worldShot(shotId: string): boolean
	local row = Content.ShotById[shotId]
	return row ~= nil and row.frame == Content.Values.ShotWorld
end

-- A Content.Shots pose: over your booth (eye and look x from its centre x), or nil without one; a
-- world shot at absolute x.
local function shotPose(shotId: string): Pose?
	local row = Content.ShotById[shotId]
	if row == nil then
		return nil
	end
	local cx: number? = 0
	if row.frame ~= Content.Values.ShotWorld then
		local index = ClientState.boothIndex()
		cx = if index > 0 then ClientState.boothCentreX(index) else nil
	end
	if cx == nil then
		return nil
	end
	local eye = Vector3.new(cx + row.eye[SHOT_X], row.eye[SHOT_Y], row.eye[SHOT_Z])
	local look = Vector3.new(cx + row.look[SHOT_X], row.look[SHOT_Y], row.look[SHOT_Z])
	return { cframe = CFrame.lookAt(eye, look), fov = row.fov }
end

local function setMode(mode: string, blendSeconds: number)
	local now = os.clock()
	_from = _lastPose
	_fromAt = now
	_fromSeconds = blendSeconds
	_mode = mode
	_modeStart = now
	if mode ~= Modes.Showtime then
		_shot = nil
		_shotPose = nil
		_shotWorld = false
	end
	_inPlayCounted = false
	ClientState.setCameraMode(mode)
end

-- The mode's own pose now (before any blend and juice); nil when nothing can be framed yet.
local function modePose(now: number): Pose?
	if _mode == Modes.Booth then
		return boothPose() or widePose()
	elseif _mode == Modes.Intro then
		local pose = boothPose()
		if pose == nil then
			return widePose()
		end
		local alpha = ClientState.ease(Motion.EaseCam, (now - _modeStart) / Camera.IntroSeconds)
		return lerpPose(backed(pose, Camera.IntroBackStuds), pose, alpha)
	elseif _mode == Modes.MovingDay then
		local pose = boothPose()
		if pose == nil then
			return widePose()
		end
		local progress = math.clamp((now - _modeStart) / Camera.MovingDaySeconds, 0, 1)
		local out = if progress < MOVE_TURN
			then progress / MOVE_TURN
			else (1 - progress) / (1 - MOVE_TURN)
		return backed(pose, Camera.IntroBackStuds * ClientState.ease(Motion.EaseCam, out))
	elseif _mode == Modes.Showtime then
		return _shotPose or boothPose() or widePose()
	end
	return widePose() or boothPose()
end

local function punchOffset(now: number): number
	local elapsed = now - _punchAt
	if elapsed < 0 then
		return 0
	end
	if elapsed < Camera.PunchInSeconds then
		return -Camera.PunchFovDelta
			* ClientState.ease(Motion.Beat, elapsed / Camera.PunchInSeconds)
	end
	elapsed -= Camera.PunchInSeconds
	if elapsed < Camera.PunchOutSeconds then
		return -Camera.PunchFovDelta
			* (1 - ClientState.ease(Motion.Settle, elapsed / Camera.PunchOutSeconds))
	end
	return 0
end

local function shakeOffset(now: number): CFrame
	local progress = (now - _shakeAt) / Camera.ShakeSeconds
	if progress < 0 or progress >= 1 then
		return CFrame.identity
	end
	return CFrame.new(_rng:NextUnitVector() * Camera.ShakeStuds * (1 - progress))
end

local function juiceAllowed(): boolean
	return ClientState.toggle(ClientState.SettingKeys.CameraKick)
		and not ClientState.reducedMotion()
end

-- The zone's creep (degrees) now: toward Showtime.ZoneCreepFov over ZoneCreepBeats while the zone is
-- on, back to 0 over ZONE_EXIT_BEATS when it ends.
local function zoneCreep(now: number): number
	local target = if _zoneOn then Showtime.ZoneCreepFov else 0
	if _zoneSeconds <= 0 then
		return target
	end
	local alpha = math.clamp((now - _zoneAt) / _zoneSeconds, 0, 1)
	return _zoneFrom + (target - _zoneFrom) * ClientState.ease(Motion.EaseCam, alpha)
end

local function onZone(on: boolean)
	local now = os.clock()
	_zoneFrom = zoneCreep(now)
	_zoneOn = on
	_zoneAt = now
	_zoneSeconds = (if on then Showtime.ZoneCreepBeats else ZONE_EXIT_BEATS) * ClientState.period()
end

-- Reduced Motion: cut to mode (or stay, with nil) under a NightInk cross-fade. Without the
-- CameraFade overlay the cut is immediate, and a cut to a Showtime shot still takes its shot.
local function fadeCut(mode: string?)
	if _fade == nil then
		if mode then
			setMode(mode, 0)
			if mode == Modes.Showtime then
				_shot = _fadeShot
				_shotPose = _fadeShotPose
				_shotWorld = _fadeShotWorld
			end
		end
		_fadeShot = nil
		_fadeShotPose = nil
		_fadeShotWorld = false
		return
	end
	_fadeAt = os.clock()
	_fadeTo = mode
end

local function stepFade(now: number)
	local fade = _fade
	if fade == nil then
		return
	end
	local progress = (now - _fadeAt) / Camera.RmFadeSeconds
	if progress < 0 or progress >= 1 then
		if fade.BackgroundTransparency ~= CLEAR then
			fade.BackgroundTransparency = CLEAR
		end
		return
	end
	local target = _fadeTo
	if target and progress >= FADE_MIDPOINT then
		_fadeTo = nil
		setMode(target, 0)
		if target == Modes.Showtime then
			_shot = _fadeShot
			_shotPose = _fadeShotPose
			_shotWorld = _fadeShotWorld
		end
		_fadeShot = nil
		_fadeShotPose = nil
		_fadeShotWorld = false
	end
	local depth = if progress < FADE_MIDPOINT
		then progress / FADE_MIDPOINT
		else (1 - progress) / (1 - FADE_MIDPOINT)
	fade.BackgroundTransparency = CLEAR + (Camera.RmOverlayTransparency - CLEAR) * depth
end

-- Moves to mode: an EaseCam blend, or a cross-fade cut under Reduced Motion.
local function moveTo(mode: string)
	if ClientState.reducedMotion() then
		fadeCut(mode)
	else
		setMode(mode, Motion.EaseCam.seconds)
	end
end

local function homeMode(): string
	return if ClientState.boothIndex() > 0 then Modes.Booth else Modes.NoBooth
end

-- Showtime may frame a shot now: no panel open, the lineup not held, nothing else moving (the
-- intro's ease-in gives way: a story scene opens the moment its booth is assigned), and a booth
-- unless it is a world shot (which may also leave the NoBooth wide shot).
local function shotAllowed(world: boolean): boolean
	if ClientState.panel() ~= nil or _lineup then
		return false
	end
	if not world and ClientState.boothIndex() <= 0 then
		return false
	end
	return _mode == Modes.Booth
		or _mode == Modes.Showtime
		or _mode == Modes.Intro
		or (world and _mode == Modes.NoBooth)
end

-- Takes the camera home from a Showtime shot over seconds (a cross-fade under Reduced Motion).
local function goHome(seconds: number)
	if _mode ~= Modes.Showtime and _fadeTo ~= Modes.Showtime then
		return
	end
	if _fadeTo == Modes.Showtime then
		_fadeTo = nil -- a cut still pending toward the shot is dropped (the overlay still clears)
		_fadeShot = nil
		_fadeShotPose = nil
		_fadeShotWorld = false
		if _mode ~= Modes.Showtime then
			return
		end
	end
	if ClientState.reducedMotion() then
		fadeCut(homeMode())
	else
		setMode(homeMode(), seconds)
	end
end

-- The screen belongs to the taps: a held shot goes home once a beat must be tapped (a booth and a
-- playable beat), and at ClientState.windowEnd() otherwise (HudReturnSeconds before the coming
-- count-in; SceneUntil in a story scene; never at the idle menu or with no booth).
local function shotOverdue(): boolean
	if ClientState.playing() then
		return ClientState.tapDue()
	end
	return ClientState.serverNow() >= ClientState.windowEnd()
end

local function onOwnBooth(index: number)
	if index <= 0 then
		setMode(Modes.NoBooth, 0)
		return
	end
	if _introDone or ClientState.reducedMotion() then
		_introDone = true
		setMode(Modes.Booth, 0)
		return
	end
	_introDone = true
	setMode(Modes.Intro, 0)
end

local function onHeadlineStart(event: DropEvent)
	if _mode ~= Modes.Booth or ClientState.panel() ~= nil or ClientState.isBossTrack() then
		return
	end
	_wideUntilBeat = event.startBeat + Camera.WideShotBeats
	moveTo(Modes.Wide)
end

local function onOwnDropStart()
	if _mode ~= Modes.Booth or not juiceAllowed() then
		return
	end
	_punchAt = os.clock()
	if ClientState.gearLevel(PYRO_GEAR) >= 1 then
		_shakeAt = os.clock()
	end
end

local function onDrop(event: DropEvent)
	if event.phase ~= Phases.Start or event.late then
		return
	end
	if event.headline then
		onHeadlineStart(event)
	elseif event.own then
		onOwnDropStart()
	end
end

-- Moving Day's pull-back: the fallback while Showtime is not running (its Venue Unlock frames the
-- new venue instead).
local function onSwap(boothIndex: number)
	if
		ClientState.showtimeReady()
		or boothIndex ~= ClientState.boothIndex()
		or (_mode ~= Modes.Booth and _mode ~= Modes.Intro)
	then
		return
	end
	if ClientState.reducedMotion() then
		fadeCut(nil)
	else
		setMode(Modes.MovingDay, 0)
	end
end

-- The camera's mode now (ClientState.cameraMode() carries the same).
function CameraRig.mode(): string
	return _mode
end

-- A pyro shake (StageFx on a PyroBurst); nothing under Reduced Motion or with cameraKick off.
function CameraRig.shake()
	if juiceAllowed() then
		_shakeAt = os.clock()
	end
end

-- A drop punch on demand; CameraRig already punches on your downbeat by itself.
function CameraRig.punch()
	if juiceAllowed() and _mode == Modes.Booth then
		_punchAt = os.clock()
	end
end

-- Holds the wide shot while held is true (SettingsPanel's LineupButton), returns when false. Under
-- Reduced Motion a move is a cross-fade that cuts at its middle (Camera.RmFadeSeconds / 2 later), so
-- a quick tap on HOLD can release before the cut: a cut still pending toward the other side is
-- dropped, or the camera would cut to the lineup after the release and stay there. Holding it during
-- a Showtime shot ends the shot.
function CameraRig.setLineup(held: boolean)
	if held == _lineup then
		return
	end
	_lineup = held
	local target = if held then Modes.Lineup else homeMode()
	if _fadeTo ~= nil and _fadeTo ~= target then
		_fadeTo = nil -- the overlay still dips and clears, with no cut
		_fadeShot = nil
		_fadeShotPose = nil
		_fadeShotWorld = false
	end
	if held then
		if _mode ~= Modes.NoBooth and _mode ~= Modes.Lineup and _fadeTo == nil then
			moveTo(Modes.Lineup)
		end
	elseif _mode == Modes.Lineup then
		moveTo(target)
	end
end

-- Showtime: eases (Motion.EaseCam) from wherever the camera is to the Content.Shots shot over your
-- booth in seconds (Motion.EaseCam's own by default); under Reduced Motion it cuts there under a
-- cross-fade instead (fadeShot). False when refused: no such shot, no booth, a panel open, the
-- lineup held, or another move (the intro, a wide shot, Moving Day) running.
function CameraRig.playShot(shotId: string, seconds: number?): boolean
	if ClientState.reducedMotion() then
		return CameraRig.fadeShot(shotId)
	end
	local pose = shotPose(shotId)
	local world = worldShot(shotId)
	if pose == nil or not shotAllowed(world) then
		return false
	end
	setMode(Modes.Showtime, seconds or Motion.EaseCam.seconds)
	_shot = shotId
	_shotPose = pose
	_shotWorld = world
	return true
end

-- Showtime (and Reduced Motion's camera flights): cuts to the shot (nil: home) at the middle of a
-- Camera.RmFadeSeconds NightInk cross-fade to Camera.RmOverlayTransparency, never white. Another
-- fadeShot during a fade retargets its cut. False when refused (as playShot), or for nil with no
-- shot held.
function CameraRig.fadeShot(shotId: string?): boolean
	if shotId == nil then
		if _mode ~= Modes.Showtime and _fadeTo ~= Modes.Showtime then
			return false
		end
		_fadeShot = nil
		_fadeShotPose = nil
		_fadeShotWorld = false
		fadeCut(homeMode())
		return true
	end
	local pose = shotPose(shotId)
	if pose == nil or not shotAllowed(worldShot(shotId)) then
		return false
	end
	_fadeShot = shotId
	_fadeShotPose = pose
	_fadeShotWorld = worldShot(shotId)
	fadeCut(Modes.Showtime)
	return true
end

-- Showtime: home from the held shot over seconds (Motion.EaseCam's by default; a skip passes
-- Showtime.SkipReturnSeconds), a cross-fade cut under Reduced Motion. Nothing held: nothing happens.
function CameraRig.releaseShot(seconds: number?)
	goHome(seconds or Motion.EaseCam.seconds)
end

-- The Content.Shots id held now (nil when the camera is not on a Showtime shot).
function CameraRig.shot(): string?
	return if _mode == Modes.Showtime then _shot else nil
end

function CameraRig.init(context: ClientState.Context)
	_fade = ClientState.find(context.tapGui, FADE_NAME, "Frame")
	_showGui = context.showGui
	ClientState.Drop:Connect(onDrop)
	ClientState.Swap:Connect(onSwap)
	ClientState.OwnBooth:Connect(onOwnBooth)
	ClientState.Zone:Connect(onZone)
	ClientState.Track:Connect(function()
		if _mode == Modes.Wide then
			moveTo(homeMode()) -- a wide shot never outlives its track
		end
	end)
	onOwnBooth(ClientState.boothIndex())
end

-- Every frame, after ClientState and before the presenters that project through the camera.
function CameraRig.onRender(_dt: number)
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	local now = os.clock()
	stepFade(now)
	local elapsed = now - _modeStart
	local moveDone = (_mode == Modes.Intro and elapsed >= Camera.IntroSeconds)
		or (_mode == Modes.MovingDay and elapsed >= Camera.MovingDaySeconds)
	if moveDone then
		setMode(Modes.Booth, 0)
	elseif _mode == Modes.Wide and ClientState.beatNow() >= _wideUntilBeat and _fadeTo == nil then
		moveTo(homeMode())
	elseif _mode == Modes.Showtime and _fadeTo == nil then
		if not _shotWorld and ClientState.boothIndex() <= 0 then
			setMode(Modes.NoBooth, 0) -- the booth is gone: nothing to frame the shot on
		else
			if not _inPlayCounted and ClientState.tapDue() then
				-- a shot still held while a beat must be tapped (the hook proves it never happens)
				_inPlayCounted = true
				_inPlay += 1
				local showGui = _showGui
				if showGui then
					ClientState.hookAttribute(showGui, HOOK_IN_PLAY, _inPlay)
				end
			end
			if shotOverdue() then
				goHome(Showtime.SkipReturnSeconds)
			end
		end
	end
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

return CameraRig
