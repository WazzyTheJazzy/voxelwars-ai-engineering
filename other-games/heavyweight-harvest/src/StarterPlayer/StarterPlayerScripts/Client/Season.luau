--!strict
-- Season: the player's own Prize Pumpkin on the client (architecture-v2-drop4 A1, A2, A5, A7,
-- Scripts Detail; experience handoff 2-4 and 9). SeasonService decides everything; this module
-- shows it and sends intent only.
-- - The own bed is ClientState.prizeBed() (tag PrizeBed, BedIndex = PatchIndex). ActionBubble's
--   mode "Prize" takes its focus here while the season is open: the distance to the bed's
--   TendAnchor, the point the bubble stands beside (the giant's top, else over the soil), the
--   TendButton's words (Plant; Tend with "+N lbs"; Tended today with "Next tend in 2h 40m", or
--   "n of 4 today" for TEND_COUNT_SECONDS after an extra tend) and whether a tap tends now (the
--   server's PrizeReady and its reach, Season.ReachStuds). Only the own TendPrompt is ever enabled.
-- - tend() fires Remotes.Season_Tend with no payload; the face picker (SeasonGui.FacePicker, S1)
--   fires Remotes.Season_Face with a button's fixed FaceIndex, never text. The picker is a panel
--   ("Faces"); it closes with its CloseButton, when another panel opens, when the player leaves the
--   bubble's range of the bed and when the Halloween dressing ends, one close at a time (a repeat
--   while it leaves changes nothing, #77). Its ring follows PrizeFace, with the Jack sound, a bump
--   and JackGlow on the giant when it moves.
-- - Ui_Notify row 29 PrizeTended: the beat at the giant at once (plant: Plant, Ripe and DirtPuff;
--   a day's first tend: Water, GrowStep at the moment level, WaterSplash, TendBurst and "+N lbs";
--   an extra tend: Water, WaterSplash and "+N lbs"; a medal tier crossed: Record, Claps and
--   Confetti) and MomentGui.PrizeBanner under the moment lock, never over the ContestCard (their
--   shared slot): Planted 3 s, the day's Tend 2 s, or the Medal banner 3 s in its place. After the
--   planting banner, once a session, Roblox's experience-notification opt-in prompt (S5; never
--   required, only where CanPromptOptInAsync allows it, never in Studio). With each tend the
--   camera turns to the giant when it is more than Trail.FaceMinDegrees off the camera's look
--   (Trail.faceToward, the banner moment's own turn; decision 29, #70). The WaterSplash bursts at
--   the giant's rim toward the bed's TendAnchor, so it shows on any size of giant (report 155 #20),
--   moved across, to the camera's side first, until the avatar does not hide it (report 164 #1).
-- - Row 30 SeasonResult: Notify's calm notice gets the words and the medal picture from result(),
--   and as it shows, the Prize sound and the coins flying to the purse (held for them meanwhile).
-- - The season intro (A1), once a session: with the season open, onboarding done, PumpkinsSold at
--   Season.IntroMinPumpkinsSold, a patch, the Prize not planted, no moment or panel, the host free
--   and past her line gap (FairLife.lastLineAt; report 168 #1: else her greet's line is dropped)
--   and Season.IntroIdleSeconds idle, the host greets at the player's gate (HostSeasonIntro) when
--   the player stands within INTRO_RADIUS_STUDS of the ArrivalPoint. GoalPicker owns the Prize goal
--   and its trail. When the clock crosses the opening while the player is here, the host says
--   HostSeasonOpen at the stage.
-- Test hook: MomentGui.PrizeBanner BannerKind ("Planted", "Tend", "Medal", "").
-- Drop 5.1 (buglist #72; report 239 4.9): standing on the own bed's soil holds the bubble's focus
-- as well as the TendAnchor's range at the bed's near edge, so the bed's far half offers it too,
-- and walkToBed() sends a press that is out of Season_Tend's reach there walking to the
-- TendAnchor (only from on the soil: the BedFence is open only toward the anchor); the server's
-- reach and rules are unchanged. Buglist #61: the planting banner's finale date is "D MMM".

local ExperienceNotificationService = game:GetService("ExperienceNotificationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Sfx = require(script.Parent.Sfx)
local Trail = require(script.Parent.Trail)

type PrizeMedal = Content.PrizeMedal

-- ActionBubble's Prize mode: whether a tap tends now, the TendButton's words and the FaceButton's
-- picture (a Config.Portraits key).
export type FocusView = { ready: boolean, label: string, status: string, faceKey: string }

-- A banner waiting for the moment lock: its kind (the hook), picture key, words, hold and motion.
type Banner = {
	kind: string,
	picture: string,
	title: string,
	detail: string,
	hold: number,
	settle: boolean, -- the medal banner settles in; the others pop
	after: (() -> ())?,
}

local Remotes = ClientState.Remotes
local Attr = Content.Attributes
local Tuning = Balance.Season
local Motion = Balance.Motion
local Section = ClientState.Section
local States = SeasonCalendar.States

local PANEL_FACES = "Faces" -- the face picker's panel name
local MOMENT_BANNER = "PrizeBanner" -- the banner's moment lock
local DRESSING_HALLOWEEN = "halloween" -- the Dressing attribute in Halloween week
local FACE_INDEX_ATTRIBUTE = "FaceIndex" -- each face button's fixed Content.LanternFaces index
local FACE_UNPICKED_ITEM = "Event_LanternNight" -- decision 16 Q1: the plain Jack face, as worn
local PRIZE_ITEM = "Prize"
local INTRO_LINE = "HostSeasonIntro"
local OPENING_LINE = "HostSeasonOpen"
local INTRO_RADIUS_STUDS = 40 -- A1: the host greets the intro at the gate within this of it
local PLOT_TOP_STUDS = 2 -- an unplanted bed: the bubble stands this far over the soil (PatchView's)
local BANNER_KIND = table.freeze({ Planted = "Planted", Tend = "Tend", Medal = "Medal" })
local PLANT_HOLD_SECONDS = 3 -- handoff 3: Planted and Medal hold 3 s, a day's Tend 2 s
local TEND_HOLD_SECONDS = 2
local MEDAL_HOLD_SECONDS = 3
local BANNER_POP_FROM = 0.7 -- pop in from this PopScale; the medal settles in from MEDAL_FROM
local MEDAL_FROM = 0.85
local LEAVE_TO = 0.85 -- banners and the picker leave to this PopScale
local PICKER_POP_FROM = 0.7
local SOUND_GAP_SECONDS = 0.4 -- handoff 3: Plant, then Ripe 0.4 s later (and Water, then GrowStep)
local GROW_STEP_VOLUME = 3 -- handoff 3: GrowStep at the moment level ("full volume")
local TEND_BURST = 24 -- handoff 8.3: TendBurst's particles at the giant's top
local FLOAT_SECONDS = 1.2 -- "+N lbs" rises from the giant (PatchView's float)
-- Report 164 #1: the own tend's WaterSplash this far across the TendAnchor's bearing (on the
-- camera's side first), a step further while the player's own character hides it from the camera,
-- at most MAX; the camera's line aims this high over the soil, into the splash
local SPLASH_SIDE_STUDS = 2
local SPLASH_STEP_STUDS = 1
local SPLASH_MAX_SIDE_STUDS = 6
local SPLASH_SIGHT_STUDS = 0.6
local TEND_COUNT_SECONDS = 3 -- handoff 2: "n of 4 today" after an extra tend
local FACE_BUMP_PEAK = 1.08 -- handoff 4: the picked face's bump
local BANNER_QUEUE_MAX = 2 -- tends are seconds apart at least; an older waiting banner gives way
local PURSE_HOLDER = "Season" -- the purse holds its count while the result's coins fly
local RESULT_COIN_SPRITES = 6
-- handoff 12: the banner's date (Drop 5.1, buglist #61: "D MMM" without the weekday, which clipped
-- the 667x375 banner in es, fr and pt; with it 0 of report 117's 741 cases clip) ...
local FINALE_DATE_FORMAT = "D MMM"
local FINALE_TIME_FORMAT = "ddd D MMM, h:mm A" -- ... and the finale's

local Season = {}

local _seasonOpen = false -- SeasonState is "Open" (tends are taken)
local _seasonState: string? = nil -- the SeasonState last seen (nil before the first read)
local _picker: GuiObject? = nil -- SeasonGui.FacePicker
local _pickerPop: UIScale? = nil
local _pickerToken = 0
local _pickerClosing = false -- a close is under way until its hide runs (#77)
local _faceButtons: { [number]: GuiButton } = {} -- by Content.LanternFaces index
local _banner: GuiObject? = nil -- MomentGui.PrizeBanner
local _bannerPop: UIScale? = nil
local _bannerPortrait: ImageLabel? = nil
local _bannerTitle: TextLabel? = nil
local _bannerDetail: TextLabel? = nil
local _contestCard: GuiObject? = nil -- MomentGui.ContestCard, which shares the banner's slot
local _bannerQueue: { Banner } = {}
local _bannerShowing = false
local _bannerToken = 0
local _promptBed: ClientState.PrizeBedRefs? = nil -- the bed whose TendPrompt this client set
local _countUntil = 0 -- TendCount shows until this os.clock() ...
local _countTends = 0 -- ... with this many tends today
local _shownMedal = -1 -- the medal tier the player has seen (-1 until the first publish)
local _shownFace = -1 -- the PrizeFace drawn on the picker (-1 until the first publish)
local _lastPick = -math.huge
local _introDone = false
local _optInAsked = false

-- Helpers -----------------------------------------------------------------------------------------

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function prizeBody(): BasePart?
	return ClientState.find(ClientState.prizeModel(), "Body", "BasePart")
end

-- Where the tend's WaterSplash bursts (report 155 #20): on the soil at the body's rim, on the side
-- of the bed's TendAnchor, where the player tends, so it shows on any size of giant (at the foot
-- it burst inside the body, unseen on a giant over about 7 studs). Report 164 #1: the player at the
-- anchor stands on that bearing and hid it from the camera behind, so it goes SPLASH_SIDE_STUDS
-- across the bearing: first to the side the camera sits on, which a turn to the giant
-- (Trail.faceToward) keeps (from straight behind, the player's right, facing the giant), else
-- to the other side, then SPLASH_STEP_STUDS further at a time while the camera's line to it
-- meets the player's own character, up to SPLASH_MAX_SIDE_STUDS. Across more than the radius it
-- sits on the soil beside the giant's side; it never goes inside the body.
local function splashPoint(body: BasePart): Vector3
	local foot = body.Position - Vector3.new(0, body.Size.Y / 2, 0)
	local bed = ClientState.prizeBed()
	if bed == nil then
		return foot
	end
	local anchor = bed.anchor.Position
	local toward = Vector3.new(anchor.X - foot.X, 0, anchor.Z - foot.Z)
	if toward.Magnitude == 0 then
		return foot
	end
	local radius = math.max(body.Size.X, body.Size.Z) / 2
	local out = toward.Unit
	local right = Vector3.new(out.Z, 0, -out.X) -- the player's right, facing the giant
	local function onRim(offset: number): Vector3
		local along = math.sqrt(math.max(radius * radius - offset * offset, 0))
		return foot + out * along + right * offset
	end
	local root = ClientState.root()
	local character = if root then root.Parent else nil
	if root == nil or character == nil then
		return onRim(SPLASH_SIDE_STUDS)
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local firstSide = if (eye - root.Position):Dot(right) < 0 then -1 else 1
	local sight = RaycastParams.new()
	sight.FilterType = Enum.RaycastFilterType.Include
	sight.FilterDescendantsInstances = { character }
	local across = SPLASH_SIDE_STUDS
	while across <= SPLASH_MAX_SIDE_STUDS do
		for _, side in { firstSide, -firstSide } do
			local point = onRim(side * across)
			local aim = point + Vector3.new(0, SPLASH_SIGHT_STUDS, 0)
			if workspace:Raycast(eye, aim - eye, sight) == nil then
				return point
			end
		end
		across += SPLASH_STEP_STUDS
	end
	return onRim(firstSide * SPLASH_MAX_SIDE_STUDS)
end

-- The character's distance to the own bed's TendAnchor (math.huge without a bed or a character).
local function bedDistance(): number
	local bed = ClientState.prizeBed()
	local root = ClientState.root()
	if bed == nil or root == nil then
		return math.huge
	end
	return (root.Position - bed.anchor.Position).Magnitude
end

-- Drop 5.1 (#72): the character's flat distance to the own bed's soil footprint (in the soil's own
-- frame; 0 over it), math.huge without a soil or a character. Every frame: no table is built.
local function soilDistance(): number
	local bed = ClientState.prizeBed()
	local soil = if bed then bed.soil else nil
	local root = ClientState.root()
	if soil == nil or root == nil then
		return math.huge
	end
	local offset = soil.CFrame:PointToObjectSpace(root.Position)
	local dx = math.max(math.abs(offset.X) - soil.Size.X / 2, 0)
	local dz = math.max(math.abs(offset.Z) - soil.Size.Z / 2, 0)
	return math.sqrt(dx * dx + dz * dz)
end

-- The finale of the season shown (its row), as a local date by format; "" without one.
local function finaleText(format: string): string
	local row = ClientState.season().row
	return if row then ClientState.localTime(row.finaleAt, format) else ""
end

-- The medal after tier, or nil past the last.
local function nextMedal(tier: number): PrizeMedal?
	return Content.PrizeMedals[tier + 1]
end

-- The face the Prize wears or would wear in Halloween week: its lantern face, else the plain Jack
-- face the world shows (Game Master decision 16 Q1).
local function faceKey(face: number): string
	local row = Content.LanternFaces[face]
	return ClientState.itemKey(if row then row.portrait else FACE_UNPICKED_ITEM)
end

-- The ActionBubble focus (mode "Prize") ----------------------------------------------------------

-- How far the own bed's TendAnchor is while the bubble may offer it (the season open, the profile
-- ready, a bed); math.huge otherwise. Every frame: no table is built. Drop 5.1 (#72, report 239
-- 4.9): standing on the bed's own soil counts as at the bed (0), so its far half offers it too;
-- off the soil only the TendAnchor's distance counts, as before, since the BedFence (2.5 studs
-- from the ground, open only at its gate by the TendAnchor) stands between the far and side
-- approaches and the anchor.
function Season.focusDistance(): number
	if not _seasonOpen or not ClientState.canAct() then
		return math.huge
	end
	return if soilDistance() <= 0 then 0 else bedDistance()
end

-- The point the bubble stands beside: the giant's top, else over the bed's soil (or its anchor).
function Season.focusPoint(): Vector3?
	local body = prizeBody()
	if body then
		return body.Position + Vector3.new(0, body.Size.Y / 2, 0)
	end
	local bed = ClientState.prizeBed()
	if bed == nil then
		return nil
	end
	local soil = bed.soil
	local base = if soil
		then soil.Position + Vector3.new(0, soil.Size.Y / 2, 0)
		else bed.anchor.Position
	return base + Vector3.new(0, PLOT_TOP_STUDS, 0)
end

-- Season_Tend's rule as far as the client knows it: the server's PrizeReady (the season open, the
-- own bed, a writable profile, a tend left today with the gap kept) and its reach from the
-- TendAnchor (Season.ReachStuds).
function Season.canTend(): boolean
	return ClientState.prize().ready and bedDistance() <= Tuning.ReachStuds
end

-- Drop 5.1 (#72): a press made further than reach from the TendAnchor while standing on the bed's
-- soil (its far half, where the bubble now holds) walks the character to it (Humanoid:MoveTo: a
-- thumbstick or a key takes over at once); true when it walked. Only from on the soil: the bed is
-- open toward its TendAnchor and the giant does not collide, so that straight line is clear, while
-- from outside the BedFence it would push into the fence. Intent only, as a tap on a slot walks.
local function walkWithin(reach: number): boolean
	local bed = ClientState.prizeBed()
	local humanoid = ClientState.humanoid()
	if bed == nil or humanoid == nil or bedDistance() <= reach or soilDistance() > 0 then
		return false
	end
	humanoid:MoveTo(bed.anchor.Position)
	return true
end

-- The TendButton's or E's press out of Season_Tend's reach (Season.ReachStuds) walks to the bed.
function Season.walkToBed(): boolean
	return walkWithin(Tuning.ReachStuds)
end

-- The FaceButton shows in Halloween week once the Prize is planted.
function Season.faceOffered(): boolean
	return ClientState.season().dressing == DRESSING_HALLOWEEN and ClientState.prize().tendDays > 0
end

-- The TendButton's words now (handoff 2): Plant; Tend with what this tend adds (dayGain(k) for the
-- day's first, extraTendGain(k) for an extra); else Tended today with the wait, never seconds.
function Season.focusView(): FocusView
	local prize = ClientState.prize()
	local label, status = "", ""
	if prize.tendDays <= 0 then
		label = ClientState.copy("ButtonPrizePlant")
	elseif prize.ready then
		label = ClientState.copy("ButtonTend")
		local gain = if prize.tendsToday == 0
			then SeasonCalendar.dayGain(prize.tendDays + 1)
			else SeasonCalendar.extraTendGain(prize.tendDays)
		status = ClientState.copy("FloatLbs", { lbs = gain })
	else
		label = ClientState.copy("ButtonTended")
		if os.clock() < _countUntil then
			status = ClientState.copy("TendCount", { n = _countTends, total = Tuning.TendsPerDay })
		elseif prize.nextTendAt > 0 then
			local wait = ClientState.formatWait(prize.nextTendAt - ClientState.seasonNow())
			status = ClientState.copy("TendNext", { time = wait })
		end
	end
	return {
		ready = Season.canTend(),
		label = label,
		status = status,
		faceKey = faceKey(prize.face),
	}
end

-- The own bed's TendPrompt (E on it is the TendButton).
function Season.prompt(): ProximityPrompt?
	local bed = ClientState.prizeBed()
	return if bed then bed.prompt else nil
end

-- Only the own bed's TendPrompt is ever on, and only while the bubble's focus is the bed; a bed
-- given up (a new PatchIndex) is switched off.
function Season.setPrompt(on: boolean)
	local bed = ClientState.prizeBed()
	local previous = _promptBed
	local given = if previous and previous ~= bed then previous.prompt else nil
	if given then
		given.Enabled = false
	end
	_promptBed = bed
	local prompt = if bed then bed.prompt else nil
	if prompt and prompt.Enabled ~= on then
		prompt.Enabled = on
	end
end

-- Tend my Prize Pumpkin: intent only. SeasonService decides whether it plants, tends or does nothing
-- (season open, own bed in reach, a tend left today, the 3 h gap), on server time.
function Season.tend()
	Remotes.Season_Tend:FireServer()
end

-- The face picker (S1) ----------------------------------------------------------------------------

-- A face picker button's fixed index into Content.LanternFaces (1..6), never text.
local function pickFace(faceIndex: number)
	Remotes.Season_Face:FireServer(faceIndex)
end

-- Season_Face's rule as far as the client knows it: Halloween week, the Prize planted, the own bed
-- within Season.ReachStuds, a face other than the current one, one pick per its cooldown.
local function onFaceTap(button: GuiButton)
	local index =
		ClientState.whole(button:GetAttribute(FACE_INDEX_ATTRIBUTE), 1, #Content.LanternFaces)
	local now = os.clock()
	if index == nil or not Season.faceOffered() or bedDistance() > Tuning.ReachStuds then
		return
	end
	if
		index == ClientState.prize().face
		or now - _lastPick < Balance.RemoteCooldowns.Season_Face
	then
		return
	end
	_lastPick = now
	pickFace(index)
end

-- The ring sits on the face the server holds (PrizeFace; none at 0).
local function renderRings(face: number)
	for index, button in _faceButtons do
		local ring = ClientState.find(button, "PickedRing", "GuiObject")
		if ring then
			ring.Visible = index == face
		end
	end
end

-- One close at a time (#77): while its hide is pending (Motion.LeaveSeconds) a repeat changes
-- nothing, so onRender's call on every frame out of range, a second CloseButton press, another
-- panel or the dressing's end give one UiClose and one hide; openFaces cancels a pending close.
local function closeFaces()
	local picker = _picker
	if picker == nil or not picker.Visible or _pickerClosing then
		return
	end
	_pickerClosing = true
	_pickerToken += 1
	local token = _pickerToken
	ClientState.closePanel(PANEL_FACES)
	Sfx.play("UiClose")
	local pop = _pickerPop
	if pop then
		Fx.tween(pop, "leave", { Scale = LEAVE_TO })
	end
	-- hidden on a timer, not on the tween's end, so it closes even where tweens stall
	task.delay(Motion.LeaveSeconds, function()
		if _pickerToken == token then
			_pickerClosing = false
			picker.Visible = false
			if pop then
				pop.Scale = 1
			end
		end
	end)
end

-- The FaceButton or F: the picker opens as a panel (the satchel and the stall close), its ring on
-- the current face; opened while it was closing, it stays (the pending hide is cancelled). Drop
-- 5.1 (#72): out of the picker's range from the TendAnchor (the bed's far half) the press walks
-- to the bed instead, so the picker never opens only to close at once (onRender).
function Season.openFaces()
	local picker = _picker
	if picker == nil or not Season.faceOffered() then
		return
	elseif walkWithin(Balance.Ui.PromptDistanceStuds) then
		return
	end
	_pickerToken += 1
	_pickerClosing = false
	ClientState.openPanel(PANEL_FACES)
	renderRings(ClientState.prize().face)
	if not picker.Visible then
		picker.Visible = true
		Fx.popIn(_pickerPop, PICKER_POP_FROM)
		Sfx.play("UiOpen")
	elseif _pickerPop then
		Fx.tween(_pickerPop, "settle", { Scale = 1 }) -- reopened while it was closing
	end
end

-- The server's PrizeFace moved: the ring follows, and a new face lands with the Jack sound, a bump
-- and JackGlow on the giant's face.
local function onFace(face: number)
	local previous = _shownFace
	_shownFace = face
	renderRings(face)
	if previous < 0 or face == previous or face < 1 then
		return
	end
	Sfx.play("Jack")
	Fx.bump(ClientState.find(_faceButtons[face], "PressScale", "UIScale"), FACE_BUMP_PEAK)
	local model = ClientState.prizeModel()
	local facePart: BasePart? = ClientState.find(model, "Face", "BasePart")
	if facePart then
		Fx.burst("JackGlow", facePart.Position, nil)
	end
end

-- The banner ------------------------------------------------------------------------------------

local tryBanner: () -> ()

-- The banner's slot is free: no moment holds the lock, no result card shows, no banner runs.
local function bannerFree(): boolean
	local card = _contestCard
	return not _bannerShowing and not ClientState.busy() and not (card ~= nil and card.Visible)
end

-- A banner under the moment lock (handoff 3): it pops in (the medal settles in), holds, leaves, and
-- frees the lock; the next one waits for the lock as usual.
local function showBanner(banner: Banner)
	local frame = _banner
	if frame == nil then
		return
	end
	_bannerShowing = true
	_bannerToken += 1
	local token = _bannerToken
	ClientState.beginMoment(MOMENT_BANNER)
	ClientState.setPicture(_bannerPortrait, banner.picture)
	setText(_bannerTitle, banner.title)
	setText(_bannerDetail, banner.detail)
	ClientState.setHook(frame, Attr.BannerKind, banner.kind)
	frame.Visible = true
	local pop = _bannerPop
	if banner.settle and pop then
		pop.Scale = MEDAL_FROM
		Fx.tween(pop, "settle", { Scale = 1 })
	else
		Fx.popIn(pop, BANNER_POP_FROM)
	end
	task.delay(banner.hold, function()
		if _bannerToken ~= token then
			return
		end
		if pop then
			Fx.tween(pop, "leave", { Scale = LEAVE_TO })
		end
		task.delay(Motion.LeaveSeconds, function()
			if _bannerToken ~= token then
				return
			end
			frame.Visible = false
			if pop then
				pop.Scale = 1
			end
			ClientState.setHook(frame, Attr.BannerKind, "")
			_bannerShowing = false
			ClientState.endMoment(MOMENT_BANNER)
			local after = banner.after
			if after then
				after()
			end
			tryBanner()
		end)
	end)
end

function tryBanner()
	local banner = _bannerQueue[1]
	if banner == nil or not bannerFree() then
		return
	end
	table.remove(_bannerQueue, 1)
	showBanner(banner)
end

local function queueBanner(banner: Banner)
	table.insert(_bannerQueue, banner)
	while #_bannerQueue > BANNER_QUEUE_MAX do
		table.remove(_bannerQueue, 1)
	end
	tryBanner()
end

-- S5, once a session after the planting banner: Roblox's opt-in prompt for experience
-- notifications, only where CanPromptOptInAsync allows it; never required, nothing waits on it.
-- Never in Studio: there its modal covers the whole screen and a play-test's virtual mouse cannot
-- close it, so it would hold every later click of the session.
local function askOptIn()
	if _optInAsked then
		return
	end
	_optInAsked = true
	if RunService:IsStudio() then
		return
	end
	task.spawn(function()
		local ok, can =
			pcall(ExperienceNotificationService.CanPromptOptInAsync, ExperienceNotificationService)
		if ok and can == true then
			pcall(ExperienceNotificationService.PromptOptIn, ExperienceNotificationService)
		end
	end)
end

-- Ui_Notify rows 29 and 30 ----------------------------------------------------------------------

-- Decision 29 (#70): the Trail reaches the bed's TendAnchor across its soil, so a tend from that
-- side faces away from the giant. The camera turns to it (to the bed's soil centre, where it grows,
-- if the model is not here yet) when it is more than Trail.FaceMinDegrees off the camera's look;
-- the turn is the banner moment's own, so the banner's lock does not stop it.
local function faceGiant(body: BasePart?)
	local bed = ClientState.prizeBed()
	local soil = if bed then bed.soil else nil
	local at = if body then body.Position elseif soil then soil.Position else nil
	if at then
		Trail.faceToward(at, MOMENT_BANNER)
	end
end

-- Row 29 PrizeTended (a tend-days, b the lbs the tend added, c the total, d the tends today), sent
-- once the server committed the tend: the camera turns to the giant if needed, the beat at the
-- giant now, the banner when the lock frees.
function Season.prizeTended(tendDays: number, added: number, total: number, tendsToday: number)
	local body = prizeBody()
	local top = if body then body.Position + Vector3.new(0, body.Size.Y / 2, 0) else nil
	local foot = if body then body.Position - Vector3.new(0, body.Size.Y / 2, 0) else nil
	local splash = if body then splashPoint(body) else nil
	faceGiant(body)
	local tier = SeasonCalendar.medalFor(total)
	local medalUp = _shownMedal >= 0 and tier > _shownMedal
	_shownMedal = math.max(_shownMedal, tier)
	local planting = tendDays == 1 and tendsToday == 1
	local banner: Banner? = nil
	if planting then
		Sfx.play("Plant")
		task.delay(SOUND_GAP_SECONDS, Sfx.play, "Ripe")
		if foot then
			Fx.burst("DirtPuff", foot, nil)
		end
		banner = {
			kind = BANNER_KIND.Planted,
			picture = ClientState.itemKey(PRIZE_ITEM),
			title = ClientState.copy("PrizeBannerPlanted"),
			detail = ClientState.copy(
				"PrizeBannerPlantedDetail",
				{ date = finaleText(FINALE_DATE_FORMAT) }
			),
			hold = PLANT_HOLD_SECONDS,
			settle = false,
			after = askOptIn,
		}
	elseif tendsToday == 1 then
		Sfx.play("Water")
		task.delay(SOUND_GAP_SECONDS, Sfx.play, "GrowStep", { volume = GROW_STEP_VOLUME })
		if splash and top then
			Fx.burst("WaterSplash", splash, nil)
			Fx.burst("TendBurst", top, TEND_BURST)
		end
		local following = nextMedal(tier)
		banner = {
			kind = BANNER_KIND.Tend,
			picture = ClientState.itemKey(PRIZE_ITEM),
			title = ClientState.copy("PrizeBannerTend", { n = tendDays, lbs = total }),
			detail = if following
				then ClientState.copy(
					"MedalNext",
					{ medal = following.displayName, lbs = following.lbs }
				)
				else ClientState.copy("DonePrizeTend", { lbs = added }),
			hold = TEND_HOLD_SECONDS,
			settle = false,
		}
	else
		Sfx.play("Water")
		if splash then
			Fx.burst("WaterSplash", splash, nil)
		end
		_countUntil = os.clock() + TEND_COUNT_SECONDS
		_countTends = tendsToday
	end
	if body and not planting then
		local height = body.Size.Y / 2 + Balance.Visual.TagGapStuds
		Fx.float(body, ClientState.copy("FloatLbs", { lbs = added }), FLOAT_SECONDS, height)
	end
	local medal = Content.PrizeMedals[tier]
	if medalUp and medal then
		Sfx.play("Record")
		Sfx.play("Claps")
		if top then
			Fx.burst("Confetti", top, nil)
		end
		local following = nextMedal(tier)
		banner = {
			kind = BANNER_KIND.Medal,
			picture = ClientState.itemKey(medal.portrait),
			title = ClientState.copy("PrizeBannerMedal", { medal = medal.displayName }),
			detail = if following
				then ClientState.copy(
					"MedalNext",
					{ medal = following.displayName, lbs = following.lbs }
				)
				else ClientState.copy(
					"SeasonFinale",
					{ date = finaleText(FINALE_TIME_FORMAT) }
				),
			hold = MEDAL_HOLD_SECONDS,
			settle = true,
		}
	end
	if banner then
		queueBanner(banner)
	end
end

-- Row 30 SeasonResult (a the medal tier, 0 = entry; b the final lbs; c the coins): the notice's
-- words and medal picture, and its beat as it shows: the Prize sound and the coins flying from its
-- picture to the purse, which holds its count for them from now (it lets go by itself after
-- Contest.PurseHoldMaxSeconds).
function Season.result(
	tier: number,
	lbs: number,
	coins: number
): (string, string, (GuiObject?) -> ())
	local whole = ClientState.whole(tier, 0, #Content.PrizeMedals) or 0
	local medal = SeasonCalendar.medalRow(whole)
	local words = if whole >= 1
		then ClientState.copy(
			"ResultDetail",
			{ lbs = lbs, medal = medal.displayName, coins = coins }
		)
		else ClientState.copy("ResultEntry", { lbs = lbs, coins = coins })
	Hud.holdPurse(PURSE_HOLDER)
	local function onShow(from: GuiObject?)
		Sfx.play("Prize")
		if from == nil or coins <= 0 then
			Hud.releasePurse(PURSE_HOLDER)
			return
		end
		Fx.fly(
			Fx.guiPoint(from),
			Hud.purseIcon(),
			nil,
			RESULT_COIN_SPRITES,
			Balance.WeighIn.CoinFlySeconds,
			function()
				Hud.releasePurse(PURSE_HOLDER)
			end
		)
	end
	return words, ClientState.itemImage(medal.portrait), onShow
end

-- The season intro and the opening --------------------------------------------------------------

-- A1's rule: once a session while the Prize is unplanted. Report 168 #1: the greet says the line
-- through FairLife.say, which drops a line inside Npc.LineGapSeconds of the host's last one, so
-- after a weigh-in's HostBest the host waved at the gate in silence and the intro was spent. It
-- waits out that gap from the host's or the keeper's last line (FairLife.lastLineAt), so the
-- greet always speaks.
local function introDue(): boolean
	if _introDone or not _seasonOpen or not ClientState.canAct() then
		return false
	end
	if
		ClientState.step() < Balance.Tutorial.DoneStep
		or ClientState.sold() < Tuning.IntroMinPumpkinsSold
		or not ClientState.prizePublished()
		or ClientState.prize().tendDays > 0
	then
		return false
	end
	if ClientState.busy() or ClientState.openPanelName() ~= nil or FairLife.greeting() then
		return false
	end
	if os.clock() - FairLife.lastLineAt() < Balance.Npc.LineGapSeconds then
		return false
	end
	return ClientState.idleSeconds() >= Tuning.IntroIdleSeconds
end

local function checkIntro()
	if not introDue() then
		return
	end
	_introDone = true
	local patch = ClientState.patch()
	local arrival = patch.arrival
	if arrival and ClientState.flatDistance(arrival.Position) <= INTRO_RADIUS_STUDS then
		FairLife.greetAt(patch.hostMark, INTRO_LINE)
	end
end

-- Section Season: the open state, the opening's line when the clock crosses openAt here, and the
-- picker closing when the Halloween dressing ends.
local function onSeason()
	local season = ClientState.season()
	local previous = _seasonState
	_seasonState = season.state
	_seasonOpen = season.state == States.Open
	if previous == States.Before and season.state == States.Open then
		FairLife.stageLine(OPENING_LINE)
	end
	if season.dressing ~= DRESSING_HALLOWEEN then
		closeFaces()
	end
end

-- Section Prize: the first publish sets what the player has seen (no beat for it); later the
-- picker's ring follows PrizeFace.
local function onPrize()
	if not ClientState.prizePublished() then
		return
	end
	local prize = ClientState.prize()
	if _shownMedal < 0 then
		_shownMedal = prize.medal
	end
	if _shownFace < 0 then
		_shownFace = prize.face
		renderRings(prize.face)
	elseif prize.face ~= _shownFace then
		onFace(prize.face)
	end
end

-- Loops and init --------------------------------------------------------------------------------

-- Every frame while the picker shows: it closes once the player leaves the bubble's range of the
-- bed.
function Season.onRender()
	local picker = _picker
	-- Drop 5.1: the picker keeps its range from the TendAnchor (the bed's far half walks first)
	local away = not _seasonOpen
		or not ClientState.canAct()
		or bedDistance() > Balance.Ui.PromptDistanceStuds
	if picker and picker.Visible and away then
		closeFaces()
	end
end

-- Once per server second: the intro, a banner that waited for the lock.
function Season.onSecond()
	checkIntro()
	tryBanner()
end

function Season.init()
	local guis = ClientState.guis()
	local picker = ClientState.find(guis.SeasonGui, "FacePicker", "GuiObject")
	_picker = picker
	if picker then
		picker.Visible = false
		_pickerPop = ClientState.find(picker, "PopScale", "UIScale")
		setText(ClientState.find(picker, "Title", "TextLabel"), ClientState.copy("FaceTitle"))
		local close = ClientState.find(picker, "CloseButton", "GuiButton")
		if close then
			close.Activated:Connect(closeFaces)
		end
		local faces = ClientState.find(picker, "Faces", "GuiObject")
		for index, face in Content.LanternFaces do
			local found = ClientState.find(faces, "Face" .. index, "GuiButton")
			if found then
				local button: GuiButton = found
				_faceButtons[index] = button
				ClientState.setPicture(
					ClientState.find(button, "Portrait", "ImageLabel"),
					ClientState.itemKey(face.portrait)
				)
				button.Activated:Connect(function()
					onFaceTap(button)
				end)
			end
		end
		renderRings(0)
	end
	local moment = guis.MomentGui
	local banner = ClientState.find(moment, MOMENT_BANNER, "GuiObject")
	_banner = banner
	_contestCard = ClientState.find(moment, "ContestCard", "GuiObject")
	if banner then
		banner.Visible = false
		_bannerPop = ClientState.find(banner, "PopScale", "UIScale")
		_bannerPortrait = ClientState.find(banner, "Portrait", "ImageLabel")
		_bannerTitle = ClientState.find(banner, "TitleLabel", "TextLabel")
		_bannerDetail = ClientState.find(banner, "DetailLabel", "TextLabel")
		ClientState.setHook(banner, Attr.BannerKind, "")
	end
	ClientState.on(Section.Season, onSeason)
	ClientState.on(Section.Prize, onPrize)
	ClientState.on(Section.Moment, tryBanner)
	ClientState.on(Section.Panel, function()
		local open = ClientState.openPanelName()
		if open ~= nil and open ~= PANEL_FACES then
			closeFaces()
		end
	end)
	onSeason()
end

return Season
