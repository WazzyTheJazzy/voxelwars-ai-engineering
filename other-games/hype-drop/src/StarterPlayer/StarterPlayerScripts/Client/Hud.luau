--!strict
-- Hud: the play screen (architecture.md A:572-577, the UI Brief A:1049-1139 and Signature Moments
-- A:1140-1177; revision 3 A1 #12 and A4; revision 3.1 RB16; luau-scripter run 5). It owns every
-- child of DropGui.Hud except HoloTagButton (HoloShop) and the five cards Notify fills from
-- Ui_Notify (PayoutCard, BossResultCard, FanMailCard, ToastStack, ShoutBanner), plus PlayerGui.YouTag.
-- Every value comes from ClientState (attributes, the beat clock, the cues, the one goal); its only
-- send is a boost, through ClientState.useBoost.
-- - BeatRing: centred on your DJ's UpperTorso, projected every frame (DeckSpot +
--   Stage.RingHeightOffset until the server has anchored you on your deck); it eases to
--   (Ui.RingWideShotX, Ui.RingWideShotY) while the camera is on the wide shot or the lineup. The
--   pooled approach rings close from Ui.ApproachScale to 1 on every tap beat (gold after a
--   Perfect); the target ring pulses on tap beats (every other beat from Motion.BeatHalveFromBpm,
--   never under Reduced Motion); PatternTicks show the boss pattern while beatHelper is on; TAP
--   shows until Tutorial.TapHintGoodTaps good taps; JudgeLabel pops PERFECT or GOOD (nothing
--   off-beat); ComboLabel shows the combo tier from x2. DropBanner rides above the ring and
--   DesktopHint under it.
-- - Top row: HYPE (DROP turns gold while armed), CROWD, the GoalChip (ClientState's one goal: a
--   GearPreview icon or the drop/venue glyph, a gold stroke when affordable; a tap opens the Gear
--   or Venues panel), Counters, Settings and GEAR (a dot while anything is affordable). Boss rows
--   swap HYPE for the YOU vs rival TugBar and CROWD for the SongBar.
-- - Progressive reveal (A:1097-1103): minute one shows HYPE, the GoalChip and the ring; Counters
--   (Settings with them) at the first Cheers; GEAR once anything was affordable; the left column
--   at TutorialStep 3; CROWD while 2+ DJs are active outside boss rows; the boost bar while a token
--   is owned (a button dims while the server would refuse it, as in a Gap).
-- - Moments: "DROP! x<mult>" through your drop, the HEADLINE DROP banner through the headline, the
--   Moving Day card on your booth's swap beat (only while Showtime is not running: its Venue
--   Unlock replaces it, decision #10), YouTag over your head in the wide shot.
-- - Sounds (run 3's allocation): ComboStep on a combo step up, ComboLost when a shown combo
--   breaks, CrowdHey on every Audio.CrowdHeyEvery-th Perfect (not In The Zone: the crowd's own HEY
--   chant runs then, CrowdFx).
-- - Showtime (reports/c2/roblox-architect-showtime.md FD1, FD3, FD6; experience-spec-showtime.md
--   4.2; run S3):
--   - The cinematic fade: while ClientState.showtime() is cinematic, the top row, the columns, the
--     boost bar, the ring and the hints fade out over Motion.Leave and stay hidden; HoloTagButton
--     (HoloShop's) fades with them and takes no taps (Active and Interactable false). They come back
--     over Motion.Settle when the moment ends, and by themselves Showtime.HudReturnSeconds before
--     the count-in or once a playable beat sounds. The HUD's buttons ignore taps meanwhile.
--   - The count-in: on heard beats -Showtime.CountInBeats..-1 of every Gap BeatRing.CountLabel pops
--     3, 2, 1 (its CountSize and CountPalette attributes; a fade under Reduced Motion), then GO
--     (GoSize, GoPalette) leaves at once on beat 0; TAP hides meanwhile. The pooled approach rings
--     close on those beats as hollow ghost rings (ChromeShade, spec 4.2). CountHint "Tap with the
--     count" shows under the ring on them until TutorialStep reaches Tutorial.DoneStep.
--   - Approach rings fade in over their first Ui.ApproachFadeInFraction of the close (buglist #5).
--   - In The Zone (ClientState.zone()): BeatRing.ZoneTrail's rings trail the approach ring by their
--     LagBeats attributes and wind down over two beats when it ends; Reduced Motion shows Trail1
--     still at ZoneTrail's RmScale.
--   - DesktopHint hides while HoloTagButton shows (buglist #19); SongLabel rounds the BPM.
-- - The story (reports/c4/roblox-architect-story.md, run S6): LoopBar (the CrowdMeter's slot, which
--   a solo story server never shows) shows while ServerMode is Story, a chapter is active
--   (StoryActive > 0), the story clock holds no scene and no boss row plays (the TugBar carries
--   bosses): its gold Fill is 1 - LoopHold (tweened over Story.LoopBarSmoothSeconds), its label LOOP,
--   or FREE! in gold at LoopHold 0. It joins the cinematic fade. The fade hides the HUD only while
--   no beat must be tapped: never on a playable beat at a booth, and never past
--   ClientState.windowEnd() in a Gap or a scene (a booth-less Cold Open keeps it hidden).
-- Lifecycle (DropClient): init binds the tree and subscribes; start reads the player; onRender
-- moves the ring and applies what changed. Its connections live as long as the session.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type Goal = ClientState.Goal
type DropEvent = ClientState.DropEvent
type Prediction = ClientState.Prediction
type GearRow = Content.Gear
type MotionToken = Balance.MotionToken

type Approach = { frame: Frame, scale: UIScale, stroke: UIStroke, thickness: number }

-- A ZoneTrail ring: it shows the approach ring's scale lag beats ago, at its built transparency.
type Trail = { frame: Frame, scale: UIScale, stroke: UIStroke, lag: number, base: number }

-- One transparency the cinematic fade moves (its value as it was when the fade began).
type FadeEntry = { instance: Instance, property: string, base: number }

type Refs = {
	hud: Frame,
	hypeMeter: Frame,
	hypeFill: Frame,
	dropTag: TextLabel,
	crowdMeter: Frame,
	crowdFill: Frame,
	crowdLabel: TextLabel,
	goalChip: TextButton,
	goalStroke: UIStroke,
	goalIcon: ViewportFrame,
	goalGlyph: TextLabel,
	goalTitle: TextLabel,
	goalProgress: TextLabel,
	counters: Frame,
	cheersLabel: TextLabel,
	fansLabel: TextLabel,
	settingsButton: TextButton,
	gearButton: TextButton,
	gearDot: Frame,
	leftColumn: Frame,
	storeButton: TextButton,
	venueButton: TextButton,
	venueStroke: UIStroke,
	styleButton: TextButton,
	boostBar: Frame,
	boosts: { [number]: TextButton },
	desktopHint: TextLabel,
	ring: Frame,
	targetPulse: UIScale,
	approach: { Approach },
	ticks: Frame,
	tickFrames: { Frame },
	tapHint: TextLabel,
	judge: TextLabel,
	combo: Frame,
	comboValue: TextLabel,
	comboWord: TextLabel,
	tug: Frame,
	youFill: Frame,
	voltFill: Frame,
	knot: Frame,
	voltLabel: TextLabel,
	song: Frame,
	songFill: Frame,
	songLabel: TextLabel,
	dropBanner: TextLabel,
	headlineBanner: TextLabel,
	movingDay: Frame,
	movingDayLabel: TextLabel,
	-- Showtime's hooks: optional, so a place without the build's GUI only loses those features.
	countLabel: TextLabel?,
	countScale: UIScale?,
	zoneTrail: Frame?,
	trails: { Trail },
	countHint: TextLabel?,
	countHintStroke: UIStroke?,
	holoTag: GuiButton?, -- HoloShop's: Hud only fades it and stops its taps in a cinematic moment
	gated: { GuiObject }, -- what the cinematic fade hides (Hud's own; Visible false while hidden)
	-- The story's LOOP bar (run S6; optional: a place without it only loses the bar).
	loopBar: Frame?,
	loopFill: Frame?,
	loopLabel: TextLabel?,
}

local Ui = Balance.Ui
local Motion = Balance.Motion
local Attr = Content.Attributes
local Modes = ClientState.CameraModes
local GoalKinds = ClientState.GoalKinds
local Judgements = ClientState.Judgements
local Phases = ClientState.Phases
local Section = ClientState.Section
local Keys = ClientState.SettingKeys

local APPROACH_BEATS = 1 -- a pooled ring closes over the beat before its own; the pool alternates
local FIRST_TIER = 1 -- Content.ComboTiers row 1 (x1) shows no combo label
local CROWD_MIN_PLAYERS = 2 -- the shared CROWD meter shows once another DJ is active
local DECIMAL_SCALE = 10 -- a multiplier shows at most one decimal ("x3.5")
local ROUND_HALF = 0.5
local POP_SCALE = "PopScale"
local STROKE_NAME = "Stroke"
local PREVIEW_NAME = "Preview"
local ICON_CAMERA = "IconCamera"
local YOU_TAG = "YouTag"
local BOOST_ATTRIBUTE = "BoostIndex"
local RING_PREFIX = "Ring"
local TICK_PREFIX = "Tick"
local HEAD_NAME = "Head"
local ROOT_NAME = "HumanoidRootPart"
local TORSO_NAMES = { "UpperTorso", "Torso" } -- R15 first (report 10: the ring centres on it)
local GEAR_PANEL = "GearPanel"
local VENUE_PANEL = "VenuePanel"
local STYLE_PANEL = "StylePanel"
local STORE_PANEL = "StorePanel"
local SETTINGS_PANEL = "SettingsPanel"
-- Showtime's HUD hooks (experience-designer's build) and the look attributes they carry.
local COUNT_SIZE = "CountSize" -- CountLabel: the digits' TextSize and Content.Palette key,
local COUNT_PALETTE = "CountPalette"
local GO_SIZE = "GoSize" -- and GO's
local GO_PALETTE = "GoPalette"
local LAG_BEATS = "LagBeats" -- a ZoneTrail ring's lag behind the approach ring, in beats
local RM_SCALE = "RmScale" -- ZoneTrail: Trail1's still scale under Reduced Motion
local TRAIL_PREFIX = "Trail"
local HOLO_TAG = "HoloTagButton"
-- The ghost count-in rings (experience-spec-showtime.md 4.2): hollow ChromeShade strokes at
-- Ui.GhostRingTransparency and Ui.GhostRingThickness px, closing exactly like the real ring.
local GHOST_TRANSPARENCY = Ui.GhostRingTransparency
local GHOST_THICKNESS = Ui.GhostRingThickness
local ZONE_EXIT_BEATS = Balance.Showtime.ZoneExitBeats -- FD3.6: the trail winds down over these
local FADE_STILL = 0 -- the cinematic fade's direction
local FADE_OUT = 1
local FADE_IN = -1
-- The transparency properties the cinematic fade moves.
local PROP_BACKGROUND = "BackgroundTransparency"
local PROP_TEXT = "TextTransparency"
local PROP_TEXT_STROKE = "TextStrokeTransparency"
local PROP_IMAGE = "ImageTransparency"
local PROP_STROKE = "Transparency"
-- The sections whose attributes change what refresh() shows; it runs once, on the next frame.
local WATCHED = {
	Section.Data,
	Section.Booth,
	Section.Economy,
	Section.Venue,
	Section.Rhythm,
	Section.Gear,
	Section.Stats,
	Section.Tutorial,
	Section.Boosts,
	Section.Style,
	Section.Settings,
	Section.Track,
	Section.Crowd,
	Section.Headline,
	Section.Motion,
	Section.Story,
}

local GOLD = ClientState.color("PerfectGold")
local VIOLET = ClientState.color("Ultraviolet")
local CHROME = ClientState.color("ChromeWhite")
local GHOST = ClientState.color("ChromeShade")
local TEXT = ClientState.color(Ui.TextColor)
local STROKE = ClientState.color(Ui.GlassStroke)

local Hud = {}

local _ui: Refs? = nil
local _player: Player? = nil
local _playerGui: PlayerGui? = nil
local _youTag: BillboardGui? = nil
local _dirty = true -- a watched section changed: refresh() runs on the next frame
local _primed = false -- the first refresh sets the state without sounds or fades
local _countersShown = false -- revealed for good at the first Cheers
local _gearShown = false -- revealed for good once anything was affordable
local _comboTier = FIRST_TIER
local _perfects = 0 -- Perfect taps this session (CrowdHey)
local _goodTaps = 0 -- Perfect and Good taps this session (the TAP hint)
local _tapHint = true
local _tapFade: Tween? = nil -- the TAP hint's fade while it runs
local _tapStroke = 1 -- the TAP hint's own TextStrokeTransparency (read at init)
local _hype = -1
local _goldSlots: { [number]: number } = {} -- pooled ring index -> the beat it turned gold on
local _goldTrack = 0 -- the track clock those beats count in
local _ringX = Ui.RingWideShotX
local _ringY = Ui.RingWideShotY
local _parked = 0 -- 0 on your DJ .. 1 on the wide-shot spot (eased with Motion.EaseCam)
local _hintTrack: number? = nil -- the first track clock seen: DesktopHint shows on it only
local _tickBeat: number? = nil
local _venuePulse = false
local _iconGear = "" -- the GearPreview the GoalChip icon holds
local _dropRunning = false
local _dropToken = 0
local _headlineRunning = false
local _headlineToken = 0
local _cardTokens: { [GuiObject]: number } = {}
local _character: Model? = nil
local _torso: BasePart? = nil
local _root: BasePart? = nil
-- The cinematic fade (a Showtime moment with cinematic true hides the HUD).
local _cinematic = false
local _hudHidden = false -- the fade has finished: ui.gated stays Visible false
local _fadeDirection = FADE_STILL
local _fadeAt = 0
local _fadeFrom = 0 -- the fade amount when this fade began
local _fadeAmount = 0 -- 0 shown .. 1 hidden; the per-frame writers (approach rings, trail) apply it
local _fadeEntries: { FadeEntry } = {} -- Hud's own visible pieces, while a fade runs
local _holoEntries: { FadeEntry } = {} -- HoloTagButton's, from its fade-out until it is back
local _fadeSkip: { [Instance]: boolean } = {} -- subtrees whose transparency a per-frame writer owns
local _holoLocked = false -- the cinematic fade has taken HoloTagButton's taps
local _holoActive = true -- its Active and Interactable before that
local _holoInteractable = true
-- The count-in.
local _countDigit = 0 -- the digit CountLabel shows (0: none)
local _countTrack: number? = nil -- the track clock whose count-in showed (GO plays only for it)
local _countToken = 0
local _countStroke: UIStroke? = nil
local _countSize = 0
local _countColour = CHROME
local _goSize = 0
local _goColour = GOLD
local _hintAlpha = 0 -- CountHint's opacity, 0..1
local _hintText = 0 -- CountHint's own transparencies as built
local _hintBackground = 0
local _hintStroke = 0
-- In The Zone's trail.
local _zoneOn = false
local _zoneOffAt = -math.huge -- os.clock the zone ended
local _zoneExitSeconds = 0
local _rmScale = 1 -- ZoneTrail's RmScale attribute
-- The story's LOOP bar.
local _loopShown = -1 -- the Fill's freed share last written (-1: never)
local _loopLabelColour = TEXT -- LoopLabel's colour as built (LOOP); FREE! shows in gold

-- Helpers -------------------------------------------------------------------------------------------

local function markDirty()
	_dirty = true
end

-- A multiplier for the copy: whole numbers plain, else one decimal ("3", "3.5").
local function multText(mult: number): string
	local tenths = math.floor(mult * DECIMAL_SCALE + ROUND_HALF)
	if tenths % DECIMAL_SCALE == 0 then
		return RhythmMath.formatNumber(tenths / DECIMAL_SCALE)
	end
	return string.format("%.1f", tenths / DECIMAL_SCALE)
end

-- A value kept inside 0..1 so an element half its size wide stays on screen.
local function clampInside(value: number, half: number): number
	if half * 2 >= 1 then
		return value
	end
	return math.clamp(value, half, 1 - half)
end

local function setPosition(object: GuiObject, x: number, y: number)
	local position = UDim2.fromScale(x, y)
	if object.Position ~= position then
		object.Position = position
	end
end

-- An inactive button lets taps through to the tap pad; its text and stroke dim.
local function setEnabled(button: TextButton, enabled: boolean)
	if button.Active ~= enabled then
		button.Active = enabled
	end
	local transparency = if enabled then 0 else Ui.DisabledTransparency
	button.TextTransparency = transparency
	local stroke = button:FindFirstChild(STROKE_NAME)
	if stroke and stroke:IsA("UIStroke") then
		stroke.Transparency = transparency
	end
end

-- The children prefix1, prefix2, ... in order (the pooled rings, the pattern ticks).
local function numbered(parent: Instance, prefix: string): { Instance }
	local found: { Instance } = {}
	local child = parent:FindFirstChild(prefix .. 1)
	while child do
		table.insert(found, child)
		child = parent:FindFirstChild(prefix .. (#found + 1))
	end
	return found
end

-- Tap beats among beats 0..beats - 1 of a pattern ("1" a tap, "0" a rest).
local function tapBeatsBefore(pattern: string, beats: number): number
	if beats <= 0 then
		return 0
	end
	local cycle = #pattern
	if cycle == 0 then
		return beats
	end
	local perCycle = 0
	for k = 0, cycle - 1 do
		if RhythmMath.isTapBeat(pattern, k) then
			perCycle += 1
		end
	end
	local whole = math.floor(beats / cycle)
	local count = whole * perCycle
	for k = whole * cycle, beats - 1 do
		if RhythmMath.isTapBeat(pattern, k) then
			count += 1
		end
	end
	return count
end

-- Cards and banners --------------------------------------------------------------------------------

local function popScale(object: GuiObject): UIScale?
	local scale = object:FindFirstChild(POP_SCALE)
	return if scale and scale:IsA("UIScale") then scale else nil
end

local function popIn(object: GuiObject, token: MotionToken)
	local scale = popScale(object)
	if scale == nil then
		return
	end
	if ClientState.reducedMotion() then
		scale.Scale = 1
		return
	end
	scale.Scale = Ui.PopFromScale
	TweenService:Create(scale, ClientState.tweenInfo(token), { Scale = 1 }):Play()
end

-- Shows a card, banner or label with a pop; a newer show or hide supersedes it.
local function showCard(object: GuiObject): number
	local token = (_cardTokens[object] or 0) + 1
	_cardTokens[object] = token
	object.Visible = true
	popIn(object, Motion.Pop)
	return token
end

-- Hides it after the Motion.Leave shrink (at once under Reduced Motion).
local function hideCard(object: GuiObject)
	local token = (_cardTokens[object] or 0) + 1
	_cardTokens[object] = token
	local scale = popScale(object)
	if scale == nil or ClientState.reducedMotion() or not object.Visible then
		object.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	tween.Completed:Once(function()
		if _cardTokens[object] == token then
			object.Visible = false
			scale.Scale = 1
		end
	end)
	tween:Play()
end

-- Shows it for seconds; a repeat restarts the clock.
local function flashCard(object: GuiObject, seconds: number)
	local token = showCard(object)
	task.delay(seconds, function()
		if _cardTokens[object] == token then
			hideCard(object)
		end
	end)
end

-- The seconds a drop's beats last (its banner's backstop if its End never arrives).
local function dropSeconds(event: DropEvent): number
	return math.max(0, event.endBeat - event.startBeat) * ClientState.period() + Ui.CardSeconds
end

-- The GoalChip icon -----------------------------------------------------------------------------------

local function clearPreview(viewport: ViewportFrame)
	for _, child in viewport:GetChildren() do
		if child.Name == PREVIEW_NAME or child.Name == ICON_CAMERA then
			child:Destroy()
		end
	end
	viewport.CurrentCamera = nil
end

-- Fills a ViewportFrame with a clone of Assets.GearPreview.<gearId>, seen from its front (+Z, rev 3
-- A2) Ui.IconPitchDegrees above; false when that preview is missing (the caller shows a glyph).
local function showPreview(viewport: ViewportFrame, gearId: string): boolean
	clearPreview(viewport)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local previews = if assets then assets:FindFirstChild("GearPreview") else nil
	local template = if previews then previews:FindFirstChild(gearId) else nil
	if template == nil or not template:IsA("Model") then
		return false
	end
	local model = template:Clone()
	model.Name = PREVIEW_NAME
	local box, size = model:GetBoundingBox()
	local distance = size.Magnitude / 2 / math.sin(math.rad(Ui.IconFov) / 2) / Ui.IconFill
	local pitch = math.rad(Ui.IconPitchDegrees)
	local eye = box.Position + Vector3.new(0, math.sin(pitch), math.cos(pitch)) * distance
	local camera = Instance.new("Camera")
	camera.Name = ICON_CAMERA
	camera.FieldOfView = Ui.IconFov
	camera.CFrame = CFrame.lookAt(eye, box.Position)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	model.Parent = viewport
	return true
end

local function showGlyph(ui: Refs, glyph: string)
	ui.goalGlyph.Text = glyph
	ui.goalGlyph.Visible = true
	ui.goalIcon.Visible = false
end

local function showGearIcon(ui: Refs, row: GearRow)
	if _iconGear ~= row.id then
		if not showPreview(ui.goalIcon, row.id) then
			_iconGear = ""
			showGlyph(ui, row.icon)
			return
		end
		_iconGear = row.id
	end
	ui.goalIcon.Visible = true
	ui.goalGlyph.Visible = false
end

-- The GoalChip: ClientState's one goal (A:1104-1109) in player words.
local function renderGoal(goal: Goal)
	local ui = _ui
	if ui == nil then
		return
	end
	local kind = goal.kind
	local gold = false
	ui.goalChip.Visible = kind ~= GoalKinds.None
	if kind == GoalKinds.FirstDrop then
		showGlyph(ui, ClientState.copy("GoalDropGlyph"))
		ui.goalTitle.Text = ClientState.copy("GoalFirstDrop")
		local progress = if goal.hit then "GoalFillHype" else "GoalTapOnBeat"
		ui.goalProgress.Text = ClientState.copy(progress)
	elseif kind == GoalKinds.Gear or kind == GoalKinds.Level then
		local row = Content.Gear[goal.gearIndex]
		if row then
			showGearIcon(ui, row)
			local title = if kind == GoalKinds.Gear then "GoalNext" else "GoalNextLevel"
			local values: ClientState.Values = { name = row.displayName, level = goal.level }
			ui.goalTitle.Text = ClientState.copy(title, values)
			ui.goalProgress.Text =
				ClientState.copy("GoalCheers", { have = goal.have, need = goal.need })
			gold = goal.affordable
		end
	elseif kind == GoalKinds.Venue then
		local venue = Content.Venues[goal.venueIndex]
		if venue then
			showGlyph(ui, ClientState.copy("GoalVenueGlyph"))
			ui.goalTitle.Text = ClientState.copy("GoalNext", { name = venue.displayName })
			ui.goalProgress.Text =
				ClientState.copy("GoalFans", { have = goal.have, need = goal.need })
			gold = goal.affordable
		end
	end
	ui.goalStroke.Color = if gold then GOLD else STROKE
end

local function onGoalChip()
	local kind = ClientState.currentGoal().kind
	if kind == GoalKinds.Gear or kind == GoalKinds.Level then
		ClientState.requestPanel(GEAR_PANEL)
	elseif kind == GoalKinds.Venue then
		ClientState.requestPanel(VENUE_PANEL)
	end
end

-- YouTag -----------------------------------------------------------------------------------------

local function headPart(): BasePart?
	local player = _player
	local character = if player then player.Character else nil
	if character == nil then
		return nil
	end
	local head = character:FindFirstChild(HEAD_NAME)
	if head and head:IsA("BasePart") then
		return head
	end
	local root = character:FindFirstChild(ROOT_NAME)
	return if root and root:IsA("BasePart") then root else nil
end

-- YouTag over your head while the camera is on the wide shot or the lineup (rev 3 A1 #12).
local function applyYouTag()
	local tag = _youTag
	if tag == nil then
		return
	end
	local mode = ClientState.cameraMode()
	local head = if mode == Modes.Wide or mode == Modes.Lineup then headPart() else nil
	tag.Adornee = head
	tag.Enabled = head ~= nil
end

-- Refresh (once per frame after a watched change) ----------------------------------------------

local function refreshHype(ui: Refs)
	local fraction = ClientState.hypeFraction()
	if fraction ~= _hype then
		_hype = fraction
		local size = UDim2.fromScale(fraction, 1)
		if not _primed or ClientState.reducedMotion() then
			ui.hypeFill.Size = size
		else
			TweenService:Create(ui.hypeFill, ClientState.tweenInfo(Motion.Settle), { Size = size })
				:Play()
		end
	end
	ui.dropTag.TextColor3 = if ClientState.dropArmed() then GOLD else TEXT
end

local function refreshCrowd(ui: Refs)
	local target = ClientState.crowdTarget()
	local fill = if target > 0 then math.clamp(ClientState.crowdMeter() / target, 0, 1) else 0
	ui.crowdFill.Size = UDim2.fromScale(fill, 1)
	local djs = ClientState.activePlayers()
	ui.crowdLabel.Text =
		ClientState.copy(if djs == 1 then "CrowdLabelSolo" else "CrowdLabel", { count = djs })
end

-- The LOOP bar (story): shown in an active chapter between scenes outside boss rows, never in free
-- play (client review 4b #8); its gold Fill is the freed share, 1 - LoopHold.
local function refreshLoop(ui: Refs, boss: boolean)
	local bar, fill, label = ui.loopBar, ui.loopFill, ui.loopLabel
	if bar == nil then
		return
	end
	local shown = ClientState.isStory()
		and ClientState.storyActive() > 0
		and not ClientState.inScene()
		and not boss
		and not ClientState.freePlay()
	bar.Visible = shown
	if not shown then
		return
	end
	local hold = ClientState.loopHold()
	local freed = 1 - hold
	if fill and freed ~= _loopShown then
		local size = UDim2.fromScale(freed, 1)
		if _loopShown < 0 or not _primed or ClientState.reducedMotion() then
			fill.Size = size
		else
			local info = ClientState.tweenInfo(Motion.Settle, Balance.Story.LoopBarSmoothSeconds)
			TweenService:Create(fill, info, { Size = size }):Play()
		end
		_loopShown = freed
	end
	if label then
		local free = hold <= 0
		label.Text = ClientState.copy(if free then "LoopFreed" else "LoopLabel")
		label.TextColor3 = if free then GOLD else _loopLabelColour
	end
end

local function refreshCounters(ui: Refs)
	ui.cheersLabel.Text = ClientState.copy("CounterCheers", { n = ClientState.cheers() })
	ui.fansLabel.Text = ClientState.copy("CounterFans", { n = ClientState.fans() })
end

-- VENUES glows gold while the next venue is ready; onBeat swells its stroke.
local function refreshVenueButton(ui: Refs)
	_venuePulse = ClientState.venueReady()
	ui.venueStroke.Color = if _venuePulse then GOLD else STROKE
	if not _venuePulse then
		ui.venueStroke.Thickness = Ui.GlassStrokeThickness
	end
end

local function refreshBoosts(ui: Refs)
	local any = false
	for index, button in ui.boosts do
		local row = Content.Boosts[index]
		local count = ClientState.boostCount(index)
		local owned = row ~= nil and count > 0
		button.Visible = owned
		if owned then
			any = true
			button.Text = ClientState.copy("BoostCount", { icon = row.icon, count = count })
			setEnabled(button, (ClientState.canUseBoost(index)))
		end
	end
	ui.boostBar.Visible = any
end

-- The boss row's fixed words and colours (onRender moves the bars).
local function refreshBoss(ui: Refs)
	local rival = ClientState.rowAt(Content.Rivals, ClientState.trackRival())
	if rival then
		ui.voltLabel.Text = rival.displayName
		ui.voltFill.BackgroundColor3 = ClientState.color(rival.tugHex)
	end
	local glow = Content.GlowById[ClientState.glowSelected()]
	if glow then
		ui.youFill.BackgroundColor3 = ClientState.color(glow.hex)
	end
	local row = ClientState.trackRow()
	if row == nil then
		return
	end
	if ClientState.playing() then
		local bpm = ClientState.snum(Attr.TrackBpm)
		ui.songLabel.Text = ClientState.copy("SongLabel", {
			track = row.displayName,
			bpm = ClientState.displayBpm(if bpm > 0 then bpm else row.bpm),
		})
	else
		ui.songLabel.Text = ClientState.copy("TrackBoss", { track = row.displayName })
	end
end

-- The combo tier from x2: a pop and ComboStep on a step up, ComboLost when it breaks.
local function refreshCombo(ui: Refs)
	local tier = ClientState.comboTier()
	local previous = _comboTier
	_comboTier = tier
	if tier > FIRST_TIER then
		local row = Content.ComboTiers[tier]
		local color = ClientState.color(row.hex)
		ui.comboValue.Text = row.label
		ui.comboValue.TextColor3 = color
		ui.comboWord.TextColor3 = color
		if tier ~= previous then
			showCard(ui.combo)
			if _primed and tier > previous then
				Sfx.playComboStep(tier)
			end
		end
	elseif previous > FIRST_TIER then
		hideCard(ui.combo)
		if _primed then
			Sfx.play("ComboLost")
		end
	end
end

local function setTapHint(ui: Refs, on: boolean)
	if on == _tapHint and _primed then
		return
	end
	_tapHint = on
	local hint = ui.tapHint
	local fading = _tapFade
	_tapFade = nil
	if fading then
		fading:Cancel() -- a fade cut short (TAP back on) must not leave the text clear
	end
	if on or not _primed or ClientState.reducedMotion() then
		hint.TextTransparency = 0
		hint.TextStrokeTransparency = _tapStroke
		hint.Visible = on
		return
	end
	-- The outline fades with the text, or it would linger after the letters are gone.
	local tween = TweenService:Create(
		hint,
		ClientState.tweenInfo(Motion.Leave),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }
	)
	_tapFade = tween
	tween.Completed:Once(function()
		if _tapFade == tween then
			_tapFade = nil
			hint.Visible = false
			hint.TextTransparency = 0
			hint.TextStrokeTransparency = _tapStroke
		end
	end)
	tween:Play()
end

-- The keyboard-and-mouse hint shows on the first track this client sees, at a booth.
local function desktopHintWanted(): boolean
	if not (UserInputService.KeyboardEnabled or UserInputService.MouseEnabled) then
		return false
	end
	if not ClientState.hasClock() or ClientState.boothIndex() < 1 then
		return false
	end
	local key = ClientState.trackStart()
	if _hintTrack == nil then
		_hintTrack = key
	end
	return key == _hintTrack
end

-- HoloShop's tag is up (DesktopHint gives way to it: buglist #19).
local function tagShowing(ui: Refs): boolean
	local tag = ui.holoTag
	return tag ~= nil and tag.Visible
end

-- TAP hides while the count-in's digits show; DesktopHint while the hologram tag shows.
local function refreshHints(ui: Refs, boss: boolean)
	local helper = ClientState.toggle(Keys.BeatHelper)
	local learned = math.max(ClientState.hits(), _goodTaps) >= Balance.Tutorial.TapHintGoodTaps
	setTapHint(ui, helper and ClientState.loaded() and not learned and _countDigit == 0)
	ui.ticks.Visible = helper and boss
	ui.desktopHint.Visible = desktopHintWanted() and not tagShowing(ui)
end

-- Reveal, swap and fill everything that follows attributes (A:1097-1103).
local function refresh()
	local ui = _ui
	if ui == nil then
		return
	end
	_dirty = false
	local affordable = ClientState.anyGearAffordable()
	local step = ClientState.tutorialStep()
	if ClientState.cheers() > 0 or ClientState.fans() > 0 then
		_countersShown = true
	end
	if affordable or step >= Balance.Tutorial.DoneStep or next(ClientState.gearLevels()) ~= nil then
		_gearShown = true
	end
	local boss = ClientState.isBossTrack()
	ui.hypeMeter.Visible = not boss
	ui.tug.Visible = boss
	ui.song.Visible = boss
	-- CROWD steps aside while your DROP banner shows: the banner covers it on phones (844x390).
	ui.crowdMeter.Visible = not boss
		and ClientState.activePlayers() >= CROWD_MIN_PLAYERS
		and not (_dropRunning and not _headlineRunning)
	ui.counters.Visible = _countersShown
	ui.settingsButton.Visible = _countersShown
	ui.gearButton.Visible = _gearShown
	ui.gearDot.Visible = affordable
	ui.leftColumn.Visible = step >= Content.TutorialSteps.FirstGear
	refreshHype(ui)
	refreshCrowd(ui)
	refreshCounters(ui)
	refreshVenueButton(ui)
	refreshBoosts(ui)
	if boss then
		refreshBoss(ui)
	end
	refreshLoop(ui, boss)
	refreshCombo(ui)
	refreshHints(ui, boss)
	_primed = true
end

-- Signals -------------------------------------------------------------------------------------------

-- A tap's local judgement (BeatInput): PERFECT or GOOD pops; an off-beat tap shows nothing.
local function onPrediction(prediction: Prediction)
	local ui = _ui
	if ui == nil then
		return
	end
	local judgement = prediction.judgement
	if judgement == Judgements.Perfect or judgement == Judgements.Good then
		local perfect = judgement == Judgements.Perfect
		ui.judge.Text = ClientState.copy(if perfect then "JudgePerfect" else "JudgeGood")
		ui.judge.TextColor3 = if perfect then GOLD else CHROME
		flashCard(ui.judge, Ui.JudgePopSeconds)
		_goodTaps += 1
		if perfect then
			_goldSlots[prediction.slot % #ui.approach + 1] = prediction.slot
			_goldTrack = ClientState.trackStart()
			_perfects += 1
			-- In The Zone the crowd chants HEY on its own beats (CrowdFx), so this one stays quiet.
			if _perfects % Balance.Audio.CrowdHeyEvery == 0 and not ClientState.zone() then
				Sfx.play("CrowdHey")
			end
		end
		if _tapHint then
			_dirty = true
		end
	elseif judgement == Judgements.Miss then
		_cardTokens[ui.judge] = (_cardTokens[ui.judge] or 0) + 1
		ui.judge.Visible = false
	end
end

-- Each heard beat: the target ring pulses on tap beats; VENUES swells while it glows.
local function onBeat(k: number)
	local ui = _ui
	if ui == nil or not ClientState.pulseBeat(k) then
		return
	end
	local row = ClientState.trackRow()
	if row and RhythmMath.isTapBeat(row.pattern, k) and not ClientState.reducedMotion() then
		ui.targetPulse.Scale = 1 + Motion.BeatScaleMax
		TweenService:Create(ui.targetPulse, ClientState.tweenInfo(Motion.Beat), { Scale = 1 })
			:Play()
	end
	if _venuePulse then
		ui.venueStroke.Thickness = Ui.PulseStrokeThickness
		TweenService:Create(
			ui.venueStroke,
			ClientState.tweenInfo(Motion.Settle),
			{ Thickness = Ui.GlassStrokeThickness }
		):Play()
	end
end

local function endDropBanner(ui: Refs)
	_dropRunning = false
	_dirty = true -- CROWD comes back (refresh)
	hideCard(ui.dropBanner)
end

local function endHeadlineBanner(ui: Refs)
	_headlineRunning = false
	_dirty = true -- the DROP banner may come back, and CROWD steps aside again (refresh)
	hideCard(ui.headlineBanner)
	if _dropRunning then
		showCard(ui.dropBanner)
	end
end

-- Your drop shows "DROP! x<mult>" from its downbeat to its end; the headline shows its banner
-- (and hides the drop banner, which would sit under it in the wide shot).
local function onDrop(event: DropEvent)
	local ui = _ui
	if ui == nil then
		return
	end
	_dirty = true -- a drop changes what the boosts allow
	if event.headline then
		if event.phase == Phases.Start then
			_headlineRunning = true
			_headlineToken += 1
			local token = _headlineToken
			local djs = math.max(1, ClientState.activePlayers())
			ui.headlineBanner.Text =
				ClientState.copy(if djs == 1 then "HeadlineBannerSolo" else "HeadlineBanner", {
					count = djs,
					mult = multText(Balance.Headline.Mult),
				})
			showCard(ui.headlineBanner)
			if ui.dropBanner.Visible then
				hideCard(ui.dropBanner)
			end
			task.delay(dropSeconds(event), function()
				if _headlineRunning and _headlineToken == token then
					endHeadlineBanner(ui)
				end
			end)
		elseif event.phase == Phases.End and _headlineRunning then
			endHeadlineBanner(ui)
		end
	elseif event.own then
		if event.phase == Phases.Start then
			_dropRunning = true
			_dropToken += 1
			local token = _dropToken
			local sums = RhythmMath.sums(ClientState.gearLevels())
			local mult =
				math.min(Balance.Economy.MaxStackMult, Balance.Meter.DropBaseMult + sums.drop)
			ui.dropBanner.Text = ClientState.copy("DropBanner", { mult = multText(mult) })
			if not _headlineRunning then
				showCard(ui.dropBanner)
			end
			task.delay(dropSeconds(event), function()
				if _dropRunning and _dropToken == token then
					endDropBanner(ui)
				end
			end)
		elseif event.phase == Phases.End and _dropRunning then
			endDropBanner(ui)
		end
	end
end

-- Moving Day (your booth's swap beat): the new venue in one line. A fallback: while Showtime runs,
-- its Venue Unlock card says it (decision #10).
local function onSwap(boothIndex: number)
	local ui = _ui
	local own = ClientState.boothIndex()
	if ui == nil or own < 1 or boothIndex ~= own or ClientState.showtimeReady() then
		return
	end
	local venue = ClientState.venue()
	local row = Content.Venues[venue]
	local newGear = 0
	for _, gear in Content.Gear do
		if gear.venueMin == venue then
			newGear += 1
		end
	end
	ui.movingDayLabel.Text = ClientState.copy("MovingDay", {
		venue = string.upper(row.displayName),
		mult = multText(row.mult),
		cap = row.levelCap,
		count = newGear,
	})
	flashCard(ui.movingDay, Ui.CardSeconds)
end

local function onTrack()
	_tickBeat = nil
	_dirty = true
end

-- Per frame -----------------------------------------------------------------------------------------

-- Your character's torso (UpperTorso, else Torso) and root part, found again when it changes.
local function bodyParts(): (BasePart?, BasePart?)
	local player = _player
	local character = if player then player.Character else nil
	local torso = _torso
	if character ~= _character or torso == nil or torso.Parent == nil then
		_character = character
		_torso = nil
		_root = nil
		if character then
			for _, name in TORSO_NAMES do
				local part = character:FindFirstChild(name)
				if part and part:IsA("BasePart") then
					_torso = part
					break
				end
			end
			local root = character:FindFirstChild(ROOT_NAME)
			_root = if root and root:IsA("BasePart") then root else nil
		end
	end
	return _torso, _root
end

-- The ring's world centre: your DJ's torso once the server has anchored you on your deck
-- (StageService.placeAtDeck), else DeckSpot + Stage.RingHeightOffset; nil without a booth.
local function ringPoint(): Vector3?
	local torso, root = bodyParts()
	if torso and root and root.Anchored then
		return torso.Position
	end
	local index = ClientState.boothIndex()
	local deck = if index > 0 then ClientState.deckSpot(index) else nil
	if deck then
		return deck.Position + Vector3.new(0, Balance.Stage.RingHeightOffset, 0)
	end
	return nil
end

-- The ring follows its projection; the wide shot, the lineup and no booth park it on the wide-shot
-- spot. DropBanner sits above JudgeLabel, DesktopHint under the ring, Ui.TagRingGapPx apart.
local function stepRing(ui: Refs, dt: number)
	local hudSize = ui.hud.AbsoluteSize
	if hudSize.X <= 0 or hudSize.Y <= 0 then
		return
	end
	local mode = ClientState.cameraMode()
	local parked = mode == Modes.Wide or mode == Modes.Lineup or mode == Modes.NoBooth
	local camera = workspace.CurrentCamera
	if not parked and camera then
		local point = ringPoint()
		if point then
			local screen = camera:WorldToScreenPoint(point)
			if screen.Z > 0 then
				local hudPosition = ui.hud.AbsolutePosition
				_ringX = (screen.X - hudPosition.X) / hudSize.X
				_ringY = (screen.Y - hudPosition.Y) / hudSize.Y
			end
		else
			parked = true
		end
	end
	local target = if parked then 1 else 0
	if ClientState.reducedMotion() then
		_parked = target
	elseif _parked < target then
		_parked = math.min(target, _parked + dt / Motion.EaseCam.seconds)
	elseif _parked > target then
		_parked = math.max(target, _parked - dt / Motion.EaseCam.seconds)
	end
	local alpha = ClientState.ease(Motion.EaseCam, _parked)
	local ringSize = ui.ring.AbsoluteSize
	local halfH = ringSize.Y / 2 / hudSize.Y
	local x = clampInside(_ringX + (Ui.RingWideShotX - _ringX) * alpha, ringSize.X / 2 / hudSize.X)
	local y = clampInside(_ringY + (Ui.RingWideShotY - _ringY) * alpha, halfH)
	setPosition(ui.ring, x, y)
	local gap = Ui.TagRingGapPx / hudSize.Y
	local banner = ui.dropBanner
	if banner.Visible then
		local judge = ui.judge
		local judgeOffset = (judge.Position.Y.Scale - judge.Size.Y.Scale) * ringSize.Y / hudSize.Y
		local judgeTop = y - halfH + judgeOffset
		local bannerSize = banner.AbsoluteSize
		setPosition(
			banner,
			clampInside(x, bannerSize.X / 2 / hudSize.X),
			math.max(bannerSize.Y / hudSize.Y, judgeTop - gap)
		)
	end
	-- DesktopHint sits beside the ring, its top on the ring's centre line, Ui.TagRingGapPx out: on
	-- the right, or on the left when the right has no room. Under the ring it covered the NamePlate
	-- on desktop-size screens (ui-designer-1 #2).
	local hint = ui.desktopHint
	if hint.Visible then
		local hintSize = hint.AbsoluteSize
		local hintHalfW = hintSize.X / 2 / hudSize.X
		local reach = ringSize.X / 2 / hudSize.X + Ui.TagRingGapPx / hudSize.X + hintHalfW
		local hintX = if x + reach + hintHalfW <= 1 then x + reach else x - reach
		setPosition(
			hint,
			clampInside(hintX, hintHalfW),
			math.clamp(y, 0, 1 - hintSize.Y / hudSize.Y)
		)
	end
	-- CountHint sits under the ring (where DesktopHint used to), Ui.TagRingGapPx below it.
	local countHint = ui.countHint
	if countHint and countHint.Visible then
		local hintSize = countHint.AbsoluteSize
		setPosition(
			countHint,
			clampInside(x, hintSize.X / 2 / hudSize.X),
			math.clamp(y + halfH + gap, 0, 1 - hintSize.Y / hudSize.Y)
		)
	end
end

-- Pooled ring i serves the tap beats k with k % pool == i - 1: from beat k - APPROACH_BEATS it
-- closes from Ui.ApproachScale to 1 exactly on beat k, fading in over its first
-- Ui.ApproachFadeInFraction of the close (buglist #5), then fades out over Motion.Beat. The
-- count-in's beats -Showtime.CountInBeats..-1 get ghost rings (hollow ChromeShade at
-- GHOST_TRANSPARENCY, GHOST_THICKNESS px), closing and fading the same way. The cinematic fade
-- (_fadeAmount) lies on top.
local function stepApproach(ui: Refs)
	local row = ClientState.trackRow()
	local period = ClientState.period()
	local pool = #ui.approach
	local now = ClientState.beatNow()
	local length = ClientState.lengthBeats()
	local fade = if period > 0 then Motion.Beat.seconds / period else 0
	local track = ClientState.trackStart()
	local first = -Balance.Showtime.CountInBeats
	local fadeIn = Ui.ApproachFadeInFraction
	for index, ring in ui.approach do
		local shown = false
		if row and period > 0 and fade > 0 then
			local k = math.ceil(now - fade)
			k += (index - 1 - k) % pool
			local ghost = k < 0
			if
				k >= first
				and k < length
				and now >= k - APPROACH_BEATS
				and (ghost or RhythmMath.isTapBeat(row.pattern, k))
			then
				shown = true
				local base = if ghost then GHOST_TRANSPARENCY else 0
				local transparency
				if now < k then
					local progress = (now - (k - APPROACH_BEATS)) / APPROACH_BEATS
					ring.scale.Scale = Ui.ApproachScale + (1 - Ui.ApproachScale) * progress
					local appear = if fadeIn > 0 then math.clamp(progress / fadeIn, 0, 1) else 1
					transparency = 1 - appear * (1 - base)
				else
					ring.scale.Scale = 1
					transparency = base + (1 - base) * math.clamp((now - k) / fade, 0, 1)
				end
				ring.stroke.Transparency = transparency + (1 - transparency) * _fadeAmount
				local gold = not ghost and _goldTrack == track and _goldSlots[index] == k
				ring.stroke.Color = if ghost then GHOST elseif gold then GOLD else VIOLET
				local thickness = if ghost then GHOST_THICKNESS else ring.thickness
				if ring.stroke.Thickness ~= thickness then
					ring.stroke.Thickness = thickness
				end
			end
		end
		if ring.frame.Visible ~= shown then
			ring.frame.Visible = shown
		end
	end
end

-- The count-in -----------------------------------------------------------------------------------

-- CountLabel shows text at size in colour. pop: a pop from Ui.PopFromScale (Motion.Pop), or under
-- Reduced Motion a fade in over Motion.Beat with no scale; else it shows at once (GO, which leaves
-- straight away).
local function showCountText(ui: Refs, text: string, size: number, colour: Color3, pop: boolean)
	local label, scale = ui.countLabel, ui.countScale
	if label == nil then
		return
	end
	_countToken += 1
	label.Text = text
	if size > 0 then
		label.TextSize = size
	end
	label.TextColor3 = colour
	label.Visible = true
	local stroke = _countStroke
	local fadeIn = pop and (ClientState.reducedMotion() or scale == nil)
	label.TextTransparency = if fadeIn then 1 else 0
	if stroke then
		stroke.Transparency = if fadeIn then 1 else 0
	end
	if scale then
		scale.Scale = if pop and not fadeIn then Ui.PopFromScale else 1
	end
	if fadeIn then
		TweenService:Create(label, ClientState.tweenInfo(Motion.Beat), { TextTransparency = 0 })
			:Play()
		if stroke then
			TweenService:Create(stroke, ClientState.tweenInfo(Motion.Beat), { Transparency = 0 })
				:Play()
		end
	elseif pop and scale then
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Pop), { Scale = 1 }):Play()
	end
end

-- CountLabel leaves over Motion.Leave (a shrink, or a fade under Reduced Motion), then hides.
local function leaveCount(ui: Refs)
	local label, scale = ui.countLabel, ui.countScale
	if label == nil or not label.Visible then
		return
	end
	_countToken += 1
	local token = _countToken
	local tween
	if ClientState.reducedMotion() or scale == nil then
		tween = TweenService:Create(
			label,
			ClientState.tweenInfo(Motion.Leave),
			{ TextTransparency = 1 }
		)
		local stroke = _countStroke
		if stroke then
			TweenService:Create(stroke, ClientState.tweenInfo(Motion.Leave), { Transparency = 1 })
				:Play()
		end
	else
		tween = TweenService:Create(
			scale,
			ClientState.tweenInfo(Motion.Leave),
			{ Scale = Ui.PopFromScale }
		)
	end
	tween.Completed:Once(function()
		if _countToken == token then
			label.Visible = false
			label.TextTransparency = 0
			if scale then
				scale.Scale = 1
			end
			local stroke = _countStroke
			if stroke then
				stroke.Transparency = 0
			end
		end
	end)
	tween:Play()
end

-- Heard beats -Showtime.CountInBeats..-1 show 3, 2, 1; beat 0 shows GO, which leaves at once. The
-- clock alone decides (in a Gap it is the coming track's), so a late joiner sees the rest of it.
local function stepCount(ui: Refs)
	if ui.countLabel == nil or not ClientState.hasClock() then
		return
	end
	local beat = ClientState.beatNow()
	local digit = 0
	if beat >= -Balance.Showtime.CountInBeats and beat < 0 then
		digit = -math.floor(beat)
	end
	if digit == _countDigit then
		return
	end
	local previous = _countDigit
	_countDigit = digit
	_dirty = true -- TAP hides while the digits show
	local track = ClientState.trackStart()
	if digit > 0 then
		_countTrack = track
		showCountText(ui, tostring(digit), _countSize, _countColour, true)
	elseif previous > 0 and _countTrack == track and beat >= 0 and beat < 1 then
		showCountText(ui, ClientState.copy("ShowGo"), _goSize, _goColour, false)
		leaveCount(ui) -- GO leaves at once (build HANDOFF)
	else
		leaveCount(ui)
	end
end

-- CountHint ("Tap with the count") fades in over Motion.Settle with the count-in's digits while
-- TutorialStep is below Tutorial.DoneStep, and out over Motion.Leave; never while the HUD fades.
local function stepCountHint(ui: Refs, dt: number)
	local hint = ui.countHint
	if hint == nil then
		return
	end
	local wanted = _countDigit > 0
		and ClientState.tutorialStep() < Balance.Tutorial.DoneStep
		and not _hudHidden
		and _fadeDirection == FADE_STILL
	local alpha = if wanted
		then math.min(1, _hintAlpha + dt / Motion.Settle.seconds)
		else math.max(0, _hintAlpha - dt / Motion.Leave.seconds)
	if alpha == _hintAlpha then
		return
	end
	_hintAlpha = alpha
	local eased = ClientState.ease(if wanted then Motion.Settle else Motion.Leave, alpha)
	hint.TextTransparency = 1 - eased * (1 - _hintText)
	hint.BackgroundTransparency = 1 - eased * (1 - _hintBackground)
	local stroke = ui.countHintStroke
	if stroke then
		stroke.Transparency = 1 - eased * (1 - _hintStroke)
	end
	hint.Visible = alpha > 0
end

-- In The Zone's trail -------------------------------------------------------------------------------

-- The scale of the approach ring at heard beat t (the ring closing on the first tap beat at or
-- after t), or nil when no ring closes then.
local function approachScaleAt(t: number, row: Content.Track?, length: number): number?
	if row == nil then
		return nil
	end
	local k = math.ceil(t)
	if k < 0 or k >= length or not RhythmMath.isTapBeat(row.pattern, k) then
		return nil
	end
	local progress = math.clamp((t - (k - APPROACH_BEATS)) / APPROACH_BEATS, 0, 1)
	return Ui.ApproachScale + (1 - Ui.ApproachScale) * progress
end

local function onZone(on: boolean)
	_zoneOn = on
	if not on then
		_zoneOffAt = os.clock()
		_zoneExitSeconds = ZONE_EXIT_BEATS * ClientState.period()
	end
end

-- The zone's gold rings trail the approach ring by their LagBeats (an afterglow; their brightness
-- never pulses) and fade out over ZONE_EXIT_BEATS when it ends. Reduced Motion: Trail1 only, still
-- at ZoneTrail's RmScale.
local function stepTrail(ui: Refs, now: number)
	local holder = ui.zoneTrail
	if holder == nil then
		return
	end
	local strength = 1
	if not _zoneOn then
		local u = if _zoneExitSeconds > 0 then (now - _zoneOffAt) / _zoneExitSeconds else 1
		strength = 1 - math.clamp(u, 0, 1)
	end
	local shown = strength > 0 and ClientState.hasClock()
	if holder.Visible ~= shown then
		holder.Visible = shown
	end
	if not shown then
		return
	end
	local rm = ClientState.reducedMotion()
	local beat = ClientState.beatNow()
	local row = ClientState.trackRow()
	local length = ClientState.lengthBeats()
	for index, trail in ui.trails do
		local scale: number? = nil
		if rm then
			scale = if index == 1 then _rmScale else nil
		else
			scale = approachScaleAt(beat - trail.lag, row, length)
		end
		local visible = scale ~= nil
		if trail.frame.Visible ~= visible then
			trail.frame.Visible = visible
		end
		if scale then
			if trail.scale.Scale ~= scale then
				trail.scale.Scale = scale
			end
			local transparency = 1 - strength * (1 - trail.base)
			transparency += (1 - transparency) * _fadeAmount
			if trail.stroke.Transparency ~= transparency then
				trail.stroke.Transparency = transparency
			end
		end
	end
end

-- The cinematic fade ---------------------------------------------------------------------------------

local function addEntry(list: { FadeEntry }, instance: Instance, property: string, base: number)
	if base < 1 then
		table.insert(list, { instance = instance, property = property, base = base })
	end
end

-- Collects object's transparencies (and its subtree's, skipping the subtrees a per-frame writer
-- owns) into list.
local function collectFade(list: { FadeEntry }, object: Instance)
	if _fadeSkip[object] then
		return
	end
	if object:IsA("GuiObject") then
		addEntry(list, object, PROP_BACKGROUND, object.BackgroundTransparency)
		if object:IsA("TextLabel") or object:IsA("TextButton") then
			addEntry(list, object, PROP_TEXT, object.TextTransparency)
			addEntry(list, object, PROP_TEXT_STROKE, object.TextStrokeTransparency)
		elseif
			object:IsA("ImageLabel")
			or object:IsA("ImageButton")
			or object:IsA("ViewportFrame")
		then
			addEntry(list, object, PROP_IMAGE, object.ImageTransparency)
		end
	elseif object:IsA("UIStroke") then
		addEntry(list, object, PROP_STROKE, object.Transparency)
	end
	for _, child in object:GetChildren() do
		collectFade(list, child)
	end
end

-- Every entry at amount (0 its own value .. 1 clear).
local function applyFade(list: { FadeEntry }, amount: number)
	for _, entry in list do
		local value = entry.base + (1 - entry.base) * amount
		local target: any = entry.instance
		if target[entry.property] ~= value then
			target[entry.property] = value
		end
	end
end

-- HoloTagButton takes no taps while the HUD is out (a skip tap must never buy gear); Hud never
-- writes its Visible, which stays HoloShop's.
local function lockHoloTag(ui: Refs, locked: boolean)
	local tag = ui.holoTag
	if tag == nil then
		return
	end
	local button: any = tag -- Interactable: GuiObject's tap switch (Activated never fires while false)
	if locked then
		if not _holoLocked then
			_holoLocked = true
			_holoActive = tag.Active
			_holoInteractable = button.Interactable
			if #_holoEntries == 0 then
				collectFade(_holoEntries, tag) -- kept through a reversed fade: its own values
			end
		end
		tag.Active = false
		button.Interactable = false
	elseif _holoLocked then
		_holoLocked = false
		tag.Active = _holoActive
		button.Interactable = _holoInteractable
	end
end

-- Hides what the fade hides (each frame while the HUD is out: refresh and the cards may have shown
-- one again in the meantime).
local function gate(ui: Refs)
	for _, object in ui.gated do
		if object.Visible then
			object.Visible = false
		end
	end
end

-- Puts back what the HUD shows now (refresh, the goal chip, the ring).
local function reveal(ui: Refs)
	_dirty = true
	refresh()
	renderGoal(ClientState.currentGoal())
	ui.ring.Visible = true
end

local function startFade(ui: Refs, direction: number, now: number)
	_fadeFrom = _fadeAmount
	_fadeAt = now
	if direction == FADE_OUT then
		if _fadeDirection ~= FADE_IN then
			table.clear(_fadeEntries)
			for _, object in ui.gated do
				if object.Visible then
					collectFade(_fadeEntries, object)
				end
			end
		end
		lockHoloTag(ui, true)
	else
		if _hudHidden then
			_hudHidden = false
			reveal(ui)
			table.clear(_fadeEntries)
			for _, object in ui.gated do
				if object.Visible then
					collectFade(_fadeEntries, object)
				end
			end
			_fadeFrom = 1
			applyFade(_fadeEntries, 1)
		end
		lockHoloTag(ui, false)
	end
	_fadeDirection = direction
end

-- A cinematic moment hides the HUD, but never on a playable beat at a booth and never past
-- ClientState.windowEnd() (Showtime.HudReturnSeconds before heard beat -CountInBeats of the coming
-- track; SceneUntil in a story scene; never with no booth, so a booth-less Cold Open keeps it
-- hidden). The old track's closing beats may hide it (Venue Unlock begins on the first one).
local function cinematicHides(): boolean
	if not _cinematic then
		return false
	end
	if ClientState.playing() then
		return ClientState.boothIndex() <= 0 or ClientState.beatNow() >= ClientState.lengthBeats()
	end
	return ClientState.serverNow() < ClientState.windowEnd()
end

-- Every frame: start, run and finish the fade; while the HUD is out, keep it hidden.
local function stepCinematic(ui: Refs, now: number)
	local hides = cinematicHides()
	if hides and not _hudHidden and _fadeDirection ~= FADE_OUT then
		startFade(ui, FADE_OUT, now)
	elseif not hides and (_hudHidden or _fadeDirection == FADE_OUT) then
		startFade(ui, FADE_IN, now)
	end
	if _fadeDirection ~= FADE_STILL then
		local out = _fadeDirection == FADE_OUT
		local token = if out then Motion.Leave else Motion.Settle
		local target = if out then 1 else 0
		local u = (now - _fadeAt) / token.seconds
		local amount = if u >= 1
			then target
			else _fadeFrom + (target - _fadeFrom) * ClientState.ease(token, u)
		_fadeAmount = amount
		applyFade(_fadeEntries, amount)
		applyFade(_holoEntries, amount)
		if u >= 1 then
			_fadeDirection = FADE_STILL
			applyFade(_fadeEntries, 0) -- Hud's own pieces hide by Visible from here: back to normal
			table.clear(_fadeEntries)
			if out then
				_hudHidden = true
			else
				table.clear(_holoEntries) -- the tag is back at its own transparencies
			end
		end
	end
	if _hudHidden then
		gate(ui)
	end
end

-- A Showtime moment began, changed or ended (its cinematic flag is what the fade follows).
local function onShowtime(state: ClientState.ShowtimeState?)
	_cinematic = state ~= nil and state.cinematic
end

-- The HUD's buttons answer only while it shows.
local function whenShown(handler: () -> ()): () -> ()
	return function()
		if not _hudHidden and _fadeDirection ~= FADE_OUT then
			handler()
		end
	end
end

-- Boss rows with beatHelper on: the ticks show this 2-bar window, gold for the tap beats ahead.
local function stepTicks(ui: Refs)
	if not ui.ticks.Visible then
		_tickBeat = nil
		return
	end
	local row = ClientState.trackRow()
	local count = #ui.tickFrames
	if row == nil or count == 0 then
		return
	end
	local current = math.floor(ClientState.beatNow())
	if current == _tickBeat then
		return
	end
	_tickBeat = current
	local first = math.floor(math.max(current, 0) / count) * count
	for index, tick in ui.tickFrames do
		local beat = first + index - 1
		local ahead = beat > current and RhythmMath.isTapBeat(row.pattern, beat)
		tick.BackgroundTransparency = if ahead then 0 else 1
	end
end

-- Boss rows: the tug knot (your boss hits against the rival's pace) and the song's progress.
local function stepBoss(ui: Refs)
	if not ui.tug.Visible then
		return
	end
	local row = ClientState.trackRow()
	local length = ClientState.lengthBeats()
	if row == nil or length <= 0 then
		return
	end
	local now = ClientState.beatNow()
	local elapsed = math.clamp(math.floor(now) + 1, 0, length)
	local tug = RhythmMath.tugPosition(
		ClientState.bossHits(),
		ClientState.trackClearHits(),
		tapBeatsBefore(row.pattern, elapsed),
		tapBeatsBefore(row.pattern, length)
	)
	ui.youFill.Size = UDim2.fromScale(tug, 1)
	ui.voltFill.Size = UDim2.fromScale(1 - tug, 1)
	ui.knot.Position = UDim2.fromScale(tug, ui.knot.Position.Y.Scale)
	ui.songFill.Size = UDim2.fromScale(math.clamp(now / length, 0, 1), 1)
end

-- Binding ---------------------------------------------------------------------------------------

local function bind(hud: Frame): Refs
	local need = ClientState.need
	local hype = need(hud, "HypeMeter", "Frame")
	local crowd = need(hud, "CrowdMeter", "Frame")
	local chip = need(hud, "GoalChip", "TextButton")
	local counters = need(hud, "Counters", "Frame")
	local settingsButton = need(hud, "SettingsButton", "TextButton")
	local gearButton = need(hud, "GearButton", "TextButton")
	local column = need(hud, "LeftColumn", "Frame")
	local venueButton = need(column, "VenueButton", "TextButton")
	local boostBar = need(hud, "BoostBar", "Frame")
	local ring = need(hud, "BeatRing", "Frame")
	local approachHolder = need(ring, "ApproachRing", "Frame")
	local ticks = need(ring, "PatternTicks", "Frame")
	local combo = need(ring, "ComboLabel", "Frame")
	local tug = need(hud, "TugBar", "Frame")
	local song = need(hud, "SongBar", "Frame")
	local movingDay = need(hud, "MovingDayCard", "Frame")

	local approach: { Approach } = {}
	for _, pooled in numbered(approachHolder, RING_PREFIX) do
		local stroke: UIStroke = need(pooled, STROKE_NAME, "UIStroke")
		table.insert(approach, {
			frame = need(approachHolder, pooled.Name, "Frame"),
			scale = need(pooled, "Scale", "UIScale"),
			stroke = stroke,
			thickness = stroke.Thickness,
		})
	end
	if #approach == 0 then
		error("Hud: " .. approachHolder:GetFullName() .. " has no pooled Ring1")
	end
	local tickFrames: { Frame } = {}
	for _, tick in numbered(ticks, TICK_PREFIX) do
		table.insert(tickFrames, need(ticks, tick.Name, "Frame"))
	end
	local boosts: { [number]: TextButton } = {}
	for _, child in boostBar:GetChildren() do
		local index = ClientState.whole(child:GetAttribute(BOOST_ATTRIBUTE), 1, #Content.Boosts)
		if index and child:IsA("TextButton") then
			boosts[index] = child
		end
	end
	-- Showtime's hooks (optional: a place without them only loses the count-in and the trail).
	local find = ClientState.find
	local countLabel: TextLabel? = find(ring, "CountLabel", "TextLabel")
	local zoneTrail: Frame? = find(ring, "ZoneTrail", "Frame")
	local trails: { Trail } = {}
	if zoneTrail then
		for _, trailFrame in numbered(zoneTrail, TRAIL_PREFIX) do
			local scale: UIScale? = find(trailFrame, "Scale", "UIScale")
			local stroke: UIStroke? = find(trailFrame, STROKE_NAME, "UIStroke")
			if trailFrame:IsA("Frame") and scale and stroke then
				table.insert(trails, {
					frame = trailFrame,
					scale = scale,
					stroke = stroke,
					lag = ClientState.finite(trailFrame:GetAttribute(LAG_BEATS)) or 0,
					base = stroke.Transparency,
				})
			end
		end
	end
	local countHint: TextLabel? = find(hud, "CountHint", "TextLabel")
	local desktopHint: TextLabel = need(hud, "DesktopHint", "TextLabel")
	local gated: { GuiObject } = {
		hype,
		tug,
		crowd,
		song,
		chip,
		counters,
		settingsButton,
		gearButton,
		column,
		boostBar,
		desktopHint,
		ring,
	}
	if countHint then
		table.insert(gated, countHint)
	end
	local loopBar: Frame? = find(hud, "LoopBar", "Frame")
	if loopBar then
		table.insert(gated, loopBar)
	end

	return {
		hud = hud,
		hypeMeter = hype,
		hypeFill = need(hype, "Fill", "Frame"),
		dropTag = need(hype, "DropTag", "TextLabel"),
		crowdMeter = crowd,
		crowdFill = need(crowd, "Fill", "Frame"),
		crowdLabel = need(crowd, "CrowdLabel", "TextLabel"),
		goalChip = chip,
		goalStroke = need(chip, STROKE_NAME, "UIStroke"),
		goalIcon = need(chip, "Icon", "ViewportFrame"),
		goalGlyph = need(chip, "IconGlyph", "TextLabel"),
		goalTitle = need(chip, "GoalTitle", "TextLabel"),
		goalProgress = need(chip, "GoalProgress", "TextLabel"),
		counters = counters,
		cheersLabel = need(counters, "CheersLabel", "TextLabel"),
		fansLabel = need(counters, "FansLabel", "TextLabel"),
		settingsButton = settingsButton,
		gearButton = gearButton,
		gearDot = need(gearButton, "Dot", "Frame"),
		leftColumn = column,
		storeButton = need(column, "StoreButton", "TextButton"),
		venueButton = venueButton,
		venueStroke = need(venueButton, STROKE_NAME, "UIStroke"),
		styleButton = need(column, "StyleButton", "TextButton"),
		boostBar = boostBar,
		boosts = boosts,
		desktopHint = desktopHint,
		ring = ring,
		targetPulse = need(need(ring, "TargetRing", "Frame"), "PulseScale", "UIScale"),
		approach = approach,
		ticks = ticks,
		tickFrames = tickFrames,
		tapHint = need(ring, "TapHint", "TextLabel"),
		judge = need(ring, "JudgeLabel", "TextLabel"),
		combo = combo,
		comboValue = need(combo, "Value", "TextLabel"),
		comboWord = need(combo, "Word", "TextLabel"),
		tug = tug,
		youFill = need(tug, "YouFill", "Frame"),
		voltFill = need(tug, "VoltFill", "Frame"),
		knot = need(tug, "Knot", "Frame"),
		voltLabel = need(tug, "VoltLabel", "TextLabel"),
		song = song,
		songFill = need(song, "Fill", "Frame"),
		songLabel = need(song, "SongLabel", "TextLabel"),
		dropBanner = need(hud, "DropBanner", "TextLabel"),
		headlineBanner = need(hud, "HeadlineBanner", "TextLabel"),
		movingDay = movingDay,
		movingDayLabel = need(movingDay, "CardLabel", "TextLabel"),
		countLabel = countLabel,
		countScale = find(countLabel, POP_SCALE, "UIScale"),
		zoneTrail = zoneTrail,
		trails = trails,
		countHint = countHint,
		countHintStroke = find(countHint, STROKE_NAME, "UIStroke"),
		holoTag = find(hud, HOLO_TAG, "GuiButton"),
		gated = gated,
		loopBar = loopBar,
		loopFill = find(loopBar, "Fill", "Frame"),
		loopLabel = find(loopBar, "LoopLabel", "TextLabel"),
	}
end

local function requester(panelName: string): () -> ()
	return function()
		ClientState.requestPanel(panelName)
	end
end

-- Lifecycle -------------------------------------------------------------------------------------

function Hud.init(context: ClientState.Context)
	local hud = context.hud
	if hud == nil then
		error("Hud: DropGui.Hud is missing")
	end
	local ui = bind(hud)
	_ui = ui
	_player = context.player
	_playerGui = context.playerGui
	_youTag = context.youTag
	_ringX = ui.ring.Position.X.Scale
	_ringY = ui.ring.Position.Y.Scale
	_tapStroke = ui.tapHint.TextStrokeTransparency
	ui.comboWord.Text = ClientState.copy("ComboWord")
	local countLabel = ui.countLabel
	if countLabel then
		countLabel.Visible = false
		_countStroke = ClientState.find(countLabel, STROKE_NAME, "UIStroke")
		_countSize = ClientState.finite(countLabel:GetAttribute(COUNT_SIZE)) or countLabel.TextSize
		_goSize = ClientState.finite(countLabel:GetAttribute(GO_SIZE)) or countLabel.TextSize
		local countKey = countLabel:GetAttribute(COUNT_PALETTE)
		local goKey = countLabel:GetAttribute(GO_PALETTE)
		_countColour = if type(countKey) == "string" then ClientState.color(countKey) else CHROME
		_goColour = if type(goKey) == "string" then ClientState.color(goKey) else GOLD
	end
	local countHint = ui.countHint
	if countHint then
		countHint.Visible = false
		_hintText = countHint.TextTransparency
		_hintBackground = countHint.BackgroundTransparency
		local stroke = ui.countHintStroke
		_hintStroke = if stroke then stroke.Transparency else 0
	end
	local zoneTrail = ui.zoneTrail
	if zoneTrail then
		zoneTrail.Visible = false
		_rmScale = ClientState.finite(zoneTrail:GetAttribute(RM_SCALE)) or 1
	end
	local loopBar = ui.loopBar
	if loopBar then
		loopBar.Visible = false
		local loopLabel = ui.loopLabel
		if loopLabel then
			_loopLabelColour = loopLabel.TextColor3
		end
	end
	-- Per-frame writers own these transparencies; the cinematic fade leaves them alone.
	local owners: { Instance? } =
		{ ui.ring:FindFirstChild("ApproachRing"), ui.zoneTrail, ui.countLabel, ui.countHint }
	for _, owned in owners do
		if owned then
			_fadeSkip[owned] = true
		end
	end
	local holoTag = ui.holoTag
	if holoTag then
		holoTag:GetPropertyChangedSignal("Visible"):Connect(markDirty) -- DesktopHint follows it
	end

	ui.goalChip.Activated:Connect(whenShown(onGoalChip))
	ui.gearButton.Activated:Connect(whenShown(requester(GEAR_PANEL)))
	ui.settingsButton.Activated:Connect(whenShown(requester(SETTINGS_PANEL)))
	ui.storeButton.Activated:Connect(whenShown(requester(STORE_PANEL)))
	ui.venueButton.Activated:Connect(whenShown(requester(VENUE_PANEL)))
	ui.styleButton.Activated:Connect(whenShown(requester(STYLE_PANEL)))
	for index, button in ui.boosts do
		button.Activated:Connect(whenShown(function()
			ClientState.useBoost(index)
		end))
	end

	for _, section in WATCHED do
		ClientState.on(section, markDirty)
	end
	ClientState.GoalChanged:Connect(renderGoal)
	ClientState.Prediction:Connect(onPrediction)
	ClientState.Beat:Connect(onBeat)
	ClientState.Drop:Connect(onDrop)
	ClientState.Swap:Connect(onSwap)
	ClientState.Track:Connect(onTrack)
	ClientState.CameraMode:Connect(applyYouTag)
	ClientState.ShowtimeChanged:Connect(onShowtime)
	ClientState.Zone:Connect(onZone)
end

-- After every init: the first render, and YouTag (made by StarterGui, so PlayerGui may get it late:
-- it is adopted whenever it arrives).
function Hud.start()
	local playerGui = _playerGui
	if _youTag == nil and playerGui then
		local function adopt(child: Instance)
			if _youTag == nil and child.Name == YOU_TAG and child:IsA("BillboardGui") then
				_youTag = child
				applyYouTag()
			end
		end
		local found = playerGui:FindFirstChild(YOU_TAG)
		if found then
			adopt(found)
		end
		if _youTag == nil then
			local connection: RBXScriptConnection? = nil
			connection = playerGui.ChildAdded:Connect(function(child: Instance)
				adopt(child)
				if _youTag ~= nil and connection then
					connection:Disconnect()
				end
			end)
		end
	end
	local player = _player
	if player then
		player.CharacterAdded:Connect(function()
			task.defer(applyYouTag)
		end)
	end
	renderGoal(ClientState.currentGoal())
	refresh()
	applyYouTag()
end

-- Every frame, after CameraRig (DropClient's order): the count-in, what changed, the ring and the
-- bars, the zone trail, then the cinematic fade (last, so whatever was shown this frame is hidden
-- again while the HUD is out).
function Hud.onRender(dt: number)
	local ui = _ui
	if ui == nil then
		return
	end
	local now = os.clock()
	stepCount(ui)
	if _dirty then
		refresh()
	end
	stepCountHint(ui, dt)
	stepRing(ui, dt)
	stepApproach(ui)
	stepTicks(ui)
	stepBoss(ui)
	stepTrail(ui, now)
	stepCinematic(ui, now)
end

return Hud
