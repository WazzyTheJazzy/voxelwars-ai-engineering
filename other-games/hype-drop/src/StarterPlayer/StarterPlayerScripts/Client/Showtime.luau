--!strict
-- Showtime: the client's moment director (reports/c2/roblox-architect-showtime.md FD1-FD3, FD6, FD7;
-- reports/c2/experience-designer-build.md HANDOFF; experience-spec-showtime.md sections 3-4; the Game
-- Master's decisions of 2026-10-26; luau-scripter run S4). It turns the game's big events into short
-- shows without ever costing a tap. Nothing requires it; it calls the public hooks of CameraRig,
-- StageFx, CrowdFx, Notify, Sfx and (when DropClient loaded it) ShowFx, and owns StarterGui.ShowGui.
-- - Moments: Content.Moments rows. Cutscenes (Venue Unlock, Boss Victory, VOLT Entrance, Boss Loss)
--   hold the stage: the HUD fades (ClientState.setShowtime, cinematic), the letterbox slides in, the
--   camera may take Content.Shots shots, and cards (ShowCard, VsCard) show. One cutscene at a time:
--   in a Gap the highest priority plays its best fitting version and every other one plays its card
--   version (a ticker line plus its world bits: VOLT's clip, the trophy, the gear fire). Flourishes
--   (Gear Unbox, Tier-Up, In The Zone, Fan Milestone) run beside play and beside each other; Between
--   Songs runs in every Gap. Only cutscenes set ShowtimeState; their ticker lines queue with the rest.
-- - Windows: a cutscene opens at its Gap's start (Venue Unlock on the old track's closing beat
--   SwapBeat - Showtime.ShutterLeadBeats, its timeline anchored at the swap) and must end by the
--   count-in's window, ClientState.countInStart() - Showtime.HudReturnSeconds. Version: long (or rm
--   under Reduced Motion) when its long condition holds, the camera may move and the window is at
--   least longSeconds - Showtime.PlanSlackSeconds; else short when the window fits shortSeconds;
--   else card. No camera with no booth, a panel open, the lineup held, or after joining mid-Gap. A
--   window shorter than the timeline plays it time-scaled down to Showtime.MinTimeScale; below that
--   Venue Unlock drops to its short version. Every timeline is a frozen step array (Balance.ShowTimes)
--   built when its moment starts and walked by index from onRender.
-- - First times (FD1, no schema change): VOLT's long entrance while BossClears is 0 and it has not
--   played this session; Boss Victory's long version on the first win ever (BossClears was 0 when
--   the boss row began); Tier-Up's ticker on the first tier-up ever (no piece at 5+ before), once a
--   session; In The Zone's ticker while BestCombo was below the top combo tier's minCombo.
-- - Skip: a tap (ClientState.Prediction) once SkipHint's ShowAfterSeconds have passed after the bars
--   arrived ends a skippable cutscene's long (or rm) version at its end state, exactly while TAP TO
--   SKIP shows; the camera goes home over Showtime.SkipReturnSeconds; ShowtimeLast gets ":skipped".
--   The tap itself counts as usual.
-- - Reduced Motion: camera moves become CameraRig.fadeShot cross-fades; cards and the ticker show and
--   hide without scale or slide; the letterbox fades; ShowFx fades instead of moving.
-- - Low quality: no screen close-ups, no phone lights; light versions only on full-fx booths.
-- - Others' booths (light versions, no camera, card or sound): a venue swap builds there; a
--   Booth<i>.BossWins rise that arrives in the same frame as SetState's change to "Gap" after a boss
--   row, with the same owner as when that row began, fires the rig and raises the trophy there.
-- - In The Zone (FD3.6): Showtime judges it (Combo >= the top ComboTiers minCombo) and is
--   ClientState.setZone's only caller; StageFx.djLoop("DJ_HeadBang") while in it.
-- - Shouts: Notify hands them over through ClientState.Shout; the ticker carries them (your own
--   booking's shout gives way to its "opens after this song" line).
-- - Test hooks on ShowGui (ClientState.hookAttribute): ShowtimeLast "<id>:<version>[:skipped]",
--   ShowtimePlayed, ShowtimeState ("Idle" or the cutscene's id), CountInShown, TickerShown, ZoneOn,
--   DjLoop, TrophiesRisen, CameraShots, CameraFades. Studio only: the player attribute DevShowtime
--   "<id>|<version>|<n>" (Main's DevHooks) plays a moment: a cutscene in the next Gap, the rest now;
--   a test may add "|Print" or "|Shutter" to a VenueUnlock request to replay that build style.
-- The story (reports/c4/roblox-architect-story.md, run S6):
-- - Story plays: a Content.Scenes row played as its moment (StoryScene, or ColdOpen for P0) in its
--   long version (rm under Reduced Motion). A server hold (ClientState.Scene: SceneIndex > 0 with a
--   new SceneSerial) plays as soon as the stage is free; a client-only play (ClientState.
--   SceneRequest: the Cold Open, a Tour Log replay) the same way. One timeline (BUILDERS.StoryScene,
--   BUILDERS.ColdOpen) walks the scene's steps: shot (Content.Shots, eased over Motion.EaseCam; arg
--   "cut" cuts; "" goes home), line (ShowGui.Dialogue: the speaker's pixel portrait, accent and name,
--   the Copy line typed at Story.LineCharsPerSecond, whole at once under Reduced Motion; cycle 5:
--   the speaker's Talk through StoryCast.speak), actor and fx (StoryCast; deckGlow is StageFx's,
--   anthemCard the ticker's NOW PLAYING line), dj (your DJ's clip),
--   crowd (CrowdFx's sticky story moods; arg "all" every booth, else yours), wall (StageFx.storyRival
--   and rivalPlay), sfx, wait (the end).
-- - Taps: the first finishes the line's typing, the next (Story.TapAdvanceArmSeconds after the line
--   showed) moves the timeline's anchor so the next line runs now (after the last line: the end).
--   Dialogue.SkipButton shows Showtime.SkipArmSeconds after the play starts and ends it at its end
--   state (the remaining actor, crowd and wall steps at once). A story play's end sends
--   ClientState.sceneDone(index, serial, skipped) for a server hold and the Cold Open (never a
--   replay); a server hold that moved on ends its play without one. Tap-to-skip of the arena's
--   cutscenes never applies to a story play, and the ticker waits while one holds the stage.
-- - ChapterCard (Ui_Notify ChapterCleared): ShowCard in the Venue style, the chapter's label and
--   name, CLEARED, and the freed record when RecordFreed follows within its seconds.
-- - Windows: every window closes at ClientState.windowEnd() and every stage gives the screen back
--   once ClientState.tapDue() holds (a booth-less Cold Open keeps its letterbox and world shots).
-- - Test hooks on ShowGui: StoryScene (the story play on stage, "" off it), StoryLine
--   "<sceneId>:<n>"; a story play's ShowtimeLast is "<sceneId>:<version>[:skipped]". Studio only:
--   VoltPlan, the inputs of the VOLT Entrance's version (buglist #30), printed once per Gap too.
-- Kid safety: no free text anywhere (every word is Content.Copy or a row's name; a shout is the
-- server's); the VS card says YOU and shows your own headshot; the story never names the player.
-- Photosensitivity: every brightness change goes through StageFx's governor (StageFx's and ShowFx's
-- hooks, StageFx.flashSoon; StoryCast's fx too).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local CameraRig = require(script.Parent.CameraRig)
local ClientState = require(script.Parent.ClientState)
local CrowdFx = require(script.Parent.CrowdFx)
local Notify = require(script.Parent.Notify)
local Sfx = require(script.Parent.Sfx)
local StageFx = require(script.Parent.StageFx)

type Moment = Content.Moment
type FanMilestone = Content.FanMilestone
type MotionToken = Balance.MotionToken

-- ShowFx as this module calls it: optional (DropClient may skip it), found at load.
type ShowFxApi = {
	ready: () -> boolean,
	wallNext: (title: string, sub: string) -> (),
	wallCount: (count: number, plate: boolean, rm: boolean) -> (),
	wallClear: () -> (),
	wallGlitch: (seconds: number, rm: boolean) -> (),
	wallEyes: () -> (),
	wallReveal: (seconds: number) -> (),
	wallSparks: (rm: boolean) -> (),
	wallFinish: () -> (),
	screenShow: (boothIndex: number, gearId: string, seconds: number, rm: boolean) -> boolean,
	venuePrepare: (boothIndex: number) -> (),
	venueOpen: (
		boothIndex: number,
		style: string,
		rm: boolean,
		own: boolean,
		shutterSeconds: number
	) -> boolean,
	venueReplay: (boothIndex: number, style: string, rm: boolean, own: boolean) -> boolean,
	venueDown: (boothIndex: number, seconds: number) -> (),
	venueShutterUp: (boothIndex: number, seconds: number) -> (),
	venueBuild: (boothIndex: number, seconds: number, stepSeconds: number) -> (),
	venueFinish: (boothIndex: number) -> (),
	trophy: (boothIndex: number, rm: boolean, holdUntil: number) -> boolean,
	trophyFinish: (boothIndex: number) -> (),
	phones: (boothIndex: number, seconds: number, rm: boolean) -> boolean,
	phonesStop: () -> (),
}

-- StoryCast as this module calls it: optional (DropClient may skip it), found at load.
type StoryCastApi = {
	place: (castId: string, markId: string, arg: string, instant: boolean?) -> (),
	leave: (castId: string) -> (),
	fx: (op: string, targetId: string, arg: string) -> (),
	clear: () -> (),
	speak: (castId: string) -> (), -- a line's Talk (cycle 5; StoryCast decides when it plays)
}

-- One step of a timeline: when (seconds from the anchor, before scaling) and what; a story play's
-- steps also carry their scene step (a skip applies the remaining state steps at once).
type Step = { at: number, order: number, run: () -> (), story: Content.SceneStep? }

-- What a moment is about; each moment reads its own fields.
type Detail = {
	gearId: string,
	level: number,
	maxed: boolean,
	cheers: number,
	fans: number,
	rival: number,
	venue: number,
	firstWin: boolean,
	glow: string, -- a glow the result unlocked ("": none)
	milestone: FanMilestone?,
	replay: boolean, -- DevHooks Showtime: a booth replays its own Venue Unlock
	style: string, -- Venue Unlock's build style
	bossGap: boolean, -- Between Songs before a boss row
	wave: boolean, -- Between Songs: your DJ waves
}

type Play = {
	id: string,
	row: Moment,
	version: string,
	booth: number,
	own: boolean, -- yours (hooks, sounds, cards); false: another booth's light version
	stage: boolean, -- holds the stage (HUD, letterbox, camera, cards)
	rm: boolean, -- Reduced Motion when it started (it finishes in that version)
	camera: boolean,
	anchor: number, -- server time of t = 0 (math.huge: a Venue Unlock waiting for its swap)
	scale: number,
	steps: { Step },
	index: number,
	done: number, -- t at which it ends
	startClock: number,
	shotHeld: boolean,
	ended: boolean,
	open: (() -> ())?, -- runs at its start (before any step)
	finish: { () -> () }, -- the end state at once (a skip, the window closing, a lost booth)
	windowEnd: number, -- server time its window closes (math.huge until known)
	replanned: boolean,
	detail: Detail,
	-- a story play (nil scene: any other moment)
	scene: Content.Scene?,
	sceneIndex: number,
	serial: number, -- the server hold's SceneSerial (0: a client-only play)
	ack: boolean, -- ClientState.sceneDone at its end (a server hold, the Cold Open)
	client: boolean, -- plays on this client only (the Cold Open, a replay)
	lines: { number }, -- its line steps' times, in order
	lineNo: number, -- the line on screen (0: none yet)
	lineShownAt: number, -- os.clock that line showed
	lineTyped: boolean,
	typedAt: number, -- os.clock its typing finished
}

type Card = {
	text: string,
	glyph: string, -- a Content.Copy glyph key ("" with a gear icon)
	gearId: string, -- the icon's GearPreview piece ("" for a glyph line)
	gold: boolean,
	popOut: boolean,
	sound: string, -- an Sfx key played when it shows ("" none)
	queued: number,
}

-- A booth's pending venue swap (SwapBeat >= 0 on the clock it was read on).
type Pending = {
	booth: number,
	swapBeat: number,
	key: number,
	backdrop: Instance?,
	opened: boolean,
	cleared: boolean,
	clearedClock: number,
	movedClock: number, -- os.clock the track clock moved on with no swap (math.huge: not yet)
	play: Play?,
}

type Gap = {
	key: number,
	afterBoss: boolean,
	bossGap: boolean,
	joined: boolean,
	awaitResult: boolean,
	awaitUntil: number,
	resultDone: boolean, -- its boss result has played (once per Gap)
}

type BossRow = {
	key: number,
	clearsBefore: number,
	owners: { [number]: number },
	held: boolean,
	length: number,
}

type Result = {
	key: number,
	won: boolean,
	cheers: number,
	fans: number,
	rival: number,
	glow: string,
}

type Candidate = { id: string, version: string, detail: Detail }

-- A ShowCard look (ShowCard.Styles.<name>'s attributes, read once).
type Style = {
	cardWidth: number,
	cardHeight: number,
	maxWidth: number,
	maxHeight: number,
	glass: boolean,
	strokePalette: string,
	titleFont: string,
	titleSize: number,
	titleColor: string,
	titleGlow: boolean,
	titleGlowThickness: number,
	titleGlowTransparency: number,
	accentBar: boolean,
	accentBarWidth: number,
	accentBarPx: number,
	subtitleFont: string,
	subtitleSize: number,
	subtitleColor: string,
	detailSize: number,
	detailColor: string,
	detailPill: boolean,
}

type Refs = {
	gui: ScreenGui,
	letterbox: GuiObject,
	topBar: GuiObject,
	bottomBar: GuiObject,
	barHeight: number,
	skipHint: GuiObject,
	card: GuiObject,
	cardStroke: UIStroke?,
	cardScale: UIScale?,
	cardLimit: UISizeConstraint?,
	title: TextLabel,
	titleGlow: UIStroke?,
	accentBar: GuiObject?,
	subtitle: TextLabel,
	detail: TextLabel,
	vs: GuiObject,
	vsScale: UIScale?,
	youFace: ImageLabel,
	youRing: UIStroke?,
	youLabel: TextLabel?,
	vsLabel: TextLabel?,
	rivalLabel: TextLabel?,
	rivalFace: GuiObject,
	ticker: GuiObject,
	tickerStroke: UIStroke?,
	icon: ViewportFrame,
	iconStroke: UIStroke?,
	sweep: GuiObject?,
	glyph: TextLabel,
	tickerLabel: TextLabel,
	-- the story's Dialogue (optional: without it a story play runs without its lines)
	dialogue: GuiObject?,
	dialogueStroke: UIStroke?,
	portrait: GuiObject?,
	portraitRing: UIStroke?,
	portraitGrid: GuiObject?,
	nameTag: GuiObject?,
	nameLabel: TextLabel?,
	lineLabel: TextLabel?,
	tapHint: TextLabel?,
	skipButton: GuiButton?,
}

local Motion = Balance.Motion
local ShowCfg = Balance.Showtime
local Times = Balance.ShowTimes
local Audio = Balance.Audio
local Ui = Balance.Ui
local Fx = Balance.Fx
local Stage = Balance.Stage
local Attr = Content.Attributes
local Values = Content.Values
local Modes = ClientState.CameraModes
local Qualities = ClientState.Qualities
local Section = ClientState.Section
local Fonts = ClientState.Fonts

local MOMENT = table.freeze({
	VenueUnlock = "VenueUnlock",
	BossVictory = "BossVictory",
	VoltEntrance = "VoltEntrance",
	BossLoss = "BossLoss",
	GearUnbox = "GearUnbox",
	FanMilestone = "FanMilestone",
	TierUp = "TierUp",
	InTheZone = "InTheZone",
	BetweenSongs = "BetweenSongs",
	StoryScene = "StoryScene",
	ColdOpen = "ColdOpen",
	ChapterCard = "ChapterCard",
})
local LONG = Values.VersionLong
local SHORT = Values.VersionShort
local RM = Values.VersionRm
local CARD = Values.VersionCard
local AUTO = Values.VersionAuto
local SHOT = table.freeze({
	VenueFront = "VenueFront",
	VenueCrane = "VenueCrane",
	VenueHero = "VenueHero",
	VoltWall = "VoltWall",
	VictoryPush = "VictoryPush",
})
local MOOD = table.freeze({
	Clap = "Clap",
	Wave = "Wave",
	Phones = "Phones",
	Celebrate = "Celebrate",
})
local CLIP = table.freeze({
	VictoryPose = "DJ_VictoryPose",
	Spin = "DJ_Spin",
	Bow = "DJ_Bow",
	Wave = "DJ_Wave",
	CrowdPump = "DJ_CrowdPump",
	Point = "DJ_Point",
	HeadBang = "DJ_HeadBang",
})
local RIVAL = table.freeze({ Intro = "intro", Win = "win", Lose = "lose", Bow = "bow" })
local SFX = table.freeze({
	ShutterRoll = "ShutterRoll",
	VenueDoors = "VenueDoors",
	HoloPrint = "HoloPrint",
	LightSnap = "LightSnap",
	CrowdRoar = "CrowdRoar",
	ShowTitle = "ShowTitle",
	WallGlitch = "WallGlitch",
	VoltEyes = "VoltEyes",
	VoltChallenge = "VoltChallenge",
	VsSting = "VsSting",
	VoltShortCircuit = "VoltShortCircuit",
	TrophyRise = "TrophyRise",
	NewGear = "NewGear",
	SpotSweep = "SpotSweep",
	TierUp = "TierUp",
	ZoneOn = "ZoneOn",
	FansArrive = "FansArrive",
})
local MESSAGE = table.freeze({
	GearLanded = "GearLanded",
	VenueBooked = "VenueBooked",
	BossCleared = "BossCleared",
	BossLost = "BossLost",
	GlowUnlocked = "GlowUnlocked",
	ShoutVenue = "ShoutVenue",
	ChapterCleared = "ChapterCleared",
	RecordFreed = "RecordFreed",
})
local HOOK = table.freeze({
	Last = "ShowtimeLast",
	Played = "ShowtimePlayed",
	State = "ShowtimeState",
	CountIn = "CountInShown",
	Ticker = "TickerShown",
	Zone = "ZoneOn",
	DjLoop = "DjLoop",
	Trophies = "TrophiesRisen",
	Shots = "CameraShots",
	Fades = "CameraFades",
	StoryScene = Attr.StoryScene,
	StoryLine = Attr.StoryLine,
	VoltPlan = "VoltPlan",
})
local STYLE = table.freeze({ Venue = "Venue", Result = "Result", Loss = "Loss" })
local STATE_IDLE = "Idle"
local ACCENT = "Accent" -- a ShowCard style colour that takes the venue's accentHex
local FONT_NUMBERS = "Numbers" -- ShowCard style font roles
local TITLE_SEPARATOR = " · " -- a venue's showTitle: the title, then its subtitle
local VERSION_SEPARATOR = ":" -- ShowtimeLast "<id>:<version>[:skipped]"
local SKIPPED = "skipped"
local DEV_SEPARATOR = "|" -- DevShowtime "<id>|<version>|<n>[|<VenueUnlock build style>]"
local ALL_BOOTHS = 0 -- CrowdFx.showMood's every-booth key
local NAME_BACKDROP = "Backdrop"
local NAME_GEAR = "Gear"
local PREVIEW_NAME = "Preview" -- the ticker icon's pooled GearPreview clone (cleared by name only)
local PREVIEW_CAMERA = "PreviewCamera"
local ATTR_SKIP_AFTER = "ShowAfterSeconds" -- SkipHint
local ATTR_SLIDE = "SlideFromY" -- Ticker
local ATTR_POP_FRACTION = "PopHeightFraction" -- Ticker.Icon
local ATTR_POP_MIN = "PopMinPx"
local ATTR_POP_MAX = "PopMaxPx"
local ATTR_TURN = "TurnRevPerSecond"
local FULL_TURN = 2 * math.pi
local TICKER_IDLE = 0
local TICKER_ENTER = 1
local TICKER_HOLD = 2
local TICKER_LEAVE = 3
local PORTRAIT_NAME = "Portrait" -- VsCard.RivalFace's pixel head (built once, build HANDOFF)
local PORTRAIT_FILL = 0.76 -- the head's share of the disc (build HANDOFF)
local CENTRE = 0.5 -- a GuiObject's centre in Scale (a geometry fact)
local PALETTE_GOLD = "PerfectGold" -- the ticker's gold stroke (a Content.Palette key)
local EMPTY_PIXEL = "." -- a clear pixel in Content.Rivals pixels
-- The top combo tier's first combo: In The Zone (FD3.6).
local ZONE_COMBO = Content.ComboTiers[#Content.ComboTiers].minCombo
-- The first level of the second tier: a tier-up there is the first one ever (FD1).
local FIRST_TIER_UP_LEVEL = Fx.LevelTierAt[2]
-- The last venue's level cap: a level reaching it is a tier-up (MAX) though its tier stays.
local MAX_LEVEL = Content.Venues[#Content.Venues].levelCap
-- The story's scene steps (Content.Values Step* kinds and their args) and fx ops Showtime itself
-- runs (the rest are StoryCast's).
local FX_DECK_GLOW = "deckGlow"
local FX_ANTHEM_CARD = "anthemCard"
local SFX_DIALOGUE = "DialogueBlip"
local SFX_SCENE_SKIP = "SceneSkip"
local LINE_SEPARATOR = ":" -- StoryLine "<sceneId>:<n>"
local FACE_PREFIX = "Face_" -- a cached portrait in Dialogue.Portrait.Grid: Face_<castId>[_Looped]
local FACE_LOOPED = "_Looped"
local LINE_EPSILON = 1e-3 -- a tap jumps to the first line step strictly after now

-- ShowFx is optional: when DropClient skipped it, the moments play without the wall, the screens,
-- the build, the trophy and the phones.
local ShowFx: ShowFxApi? = nil
do
	local moduleScript = script.Parent:FindFirstChild("ShowFx")
	if moduleScript and moduleScript:IsA("ModuleScript") then
		local ok, result = pcall(require, moduleScript)
		if ok and type(result) == "table" then
			ShowFx = result :: any
		end
	end
end

-- StoryCast is optional too: without it a story play's actor and fx steps skip.
local StoryCast: StoryCastApi? = nil
do
	local moduleScript = script.Parent:FindFirstChild("StoryCast")
	if moduleScript and moduleScript:IsA("ModuleScript") then
		local ok, result = pcall(require, moduleScript)
		if ok and type(result) == "table" then
			StoryCast = result :: any
		end
	end
end

local Showtime = {}

local _ui: Refs? = nil
local _styles: { [string]: Style } = {}
local _plays: { Play } = {}
local _stage: Play? = nil
local _count: Play? = nil -- the Between Songs of this Gap
local _gap: Gap? = nil
local _gapKey = 0
local _gapFrame = -1 -- the frame SetState changed to "Gap" in
local _frame = 0
local _playingKey = 0 -- the clock of the track that played last
local _bossRow: BossRow? = nil
local _result: Result? = nil
local _resultDetail: Detail? = nil -- the win whose card may still carry a new glow
local _glowSkipped = false -- this Gap's GlowUnlocked toast is dropped (the first win)
local _pending: { [number]: Pending } = {}
local _winsSeen: { [number]: number } = {}
local _winFrame: { [number]: number } = {}
local _winRise: { [number]: boolean } = {}
local _counters: { [string]: number } = {}
local _warned: { [string]: boolean } = {}
local _voltLongShown = false
local _tierLongShown = false
local _bestBefore = 0
local _fansSeen: number? = nil
local _levelsSeen: { [string]: number }? = nil
local _devCutscene: Candidate? = nil
local _devCount = ""
local _headshot = ""
local _portraitFor = 0

-- the story
type StoryRequest = { sceneIndex: number, serial: number, ack: boolean, client: boolean }
local _voltPlanGap = 0 -- the Gap whose VOLT Entrance plan was printed (Studio, buglist #30)

-- The letterbox, card, ticker and icon state live in four tables, not a local each: Showtime's
-- module scope reached Luau's 200-register limit (run S6).

-- the letterbox
local _box = {
	amount = 0,
	from = 0,
	to = 0,
	at = 0,
	rm = false,
	arrived = math.huge, -- os.clock the bars arrived (math.huge: not in)
}
local _skipArm = ShowCfg.SkipArmSeconds

-- cards: a leaving card turns invisible on the frame its Motion.Leave has run (stepCards), so
-- its Visible never waits on TweenService, which stands still while a viewport is not drawn
type Leaving = { card: Tween?, cardHideAt: number, vs: Tween?, vsHideAt: number }
local _leaving: Leaving = {
	card = nil,
	cardHideAt = math.huge, -- os.clock the leaving ShowCard hides (math.huge: not leaving)
	vs = nil,
	vsHideAt = math.huge, -- the same for VsCard
}

-- the ticker
local _queue: { Card } = {}
local _shown: Card? = nil
local _ticker = {
	phase = TICKER_IDLE,
	at = 0,
	shownAt = 0,
	rm = false,
	slideFromY = 0,
	sweepAt = math.huge,
	sweepRest = UDim2.new(),
}
type Icon = {
	size: UDim2,
	model: Model?,
	gear: string,
	camera: Camera?,
	focus: Vector3,
	distance: number,
	turn: number,
	shownAt: number,
}
local _icon: Icon = {
	size = UDim2.new(),
	model = nil,
	gear = "",
	camera = nil,
	focus = Vector3.zero,
	distance = 0,
	turn = 0,
	shownAt = 0,
}

-- Small helpers -------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn(message)
	end
end

-- ShowFx once DropClient ran it (its init and start both returned), else nil.
local function fx(): ShowFxApi?
	local showFx = ShowFx
	if showFx and showFx.ready() then
		return showFx
	end
	return nil
end

local function hook(name: string, value: any)
	local ui = _ui
	if ui then
		ClientState.hookAttribute(ui.gui, name, value)
	end
end

local function countUp(name: string)
	local value = (_counters[name] or 0) + 1
	_counters[name] = value
	hook(name, value)
end

local function emptyDetail(): Detail
	return {
		gearId = "",
		level = 0,
		maxed = false,
		cheers = 0,
		fans = 0,
		rival = 0,
		venue = 0,
		firstWin = false,
		glow = "",
		milestone = nil,
		replay = false,
		style = Values.VenueBuildPrint,
		bossGap = false,
		wave = false,
	}
end

-- FD1 decision 1: "Shutter" or (any other value, which Main already refuses in Studio) "Print".
local function buildStyle(): string
	return if ShowCfg.VenueBuildStyle == Values.VenueBuildShutter
		then Values.VenueBuildShutter
		else Values.VenueBuildPrint
end

-- Full fx on a booth (StageFx's rule): yours on Low, +- Fx.NeighbourBoothsMid on Mid, all on High.
local function fullBooth(index: number): boolean
	local quality = ClientState.quality()
	if quality == Qualities.High then
		return true
	end
	local own = ClientState.boothIndex()
	local centre = if own > 0 then own else Stage.AssignOrder[1]
	local radius = if quality == Qualities.Mid then Fx.NeighbourBoothsMid else 0
	return math.abs(index - centre) <= radius
end

local function lowQuality(): boolean
	return ClientState.quality() == Qualities.Low
end

-- The heard beat right after now (a one-shot's hit lands on it), or nil before any clock.
local function nextBeat(): number?
	if not ClientState.hasClock() then
		return nil
	end
	return math.floor(ClientState.beatNow()) + 1
end

-- The heard beat at t seconds into a play (AnimSync lands a clip's hit there), or nil.
local function beatAt(play: Play, t: number): number?
	local period = ClientState.period()
	if period <= 0 or play.anchor == math.huge then
		return nil
	end
	local when = play.anchor + t * play.scale
	return ClientState.beatNow() + (when - ClientState.serverNow()) / period
end

-- A venue's showTitle split at " · ": its title, then the rest ("" without one).
local function titleParts(showTitle: string): (string, string)
	local at = string.find(showTitle, TITLE_SEPARATOR, 1, true)
	if at == nil then
		return showTitle, ""
	end
	return string.sub(showTitle, 1, at - 1), string.sub(showTitle, at + #TITLE_SEPARATOR)
end

local function rivalName(index: number): string
	local row = Content.Rivals[index] or Content.Rivals[1]
	return if row then row.displayName else ""
end

local function glowColour(): Color3
	local row = Content.GlowById[ClientState.glowSelected()]
	return ClientState.color(if row then row.hex else Content.Glows[1].hex)
end

-- Cards: ShowCard and VsCard ----------------------------------------------------------------------------

local function numberAttr(instance: Instance, name: string, fallback: number): number
	return ClientState.finite(instance:GetAttribute(name)) or fallback
end

local function boolAttr(instance: Instance, name: string, fallback: boolean): boolean
	local value = instance:GetAttribute(name)
	return if type(value) == "boolean" then value else fallback
end

local function stringAttr(instance: Instance, name: string, fallback: string): string
	local value = instance:GetAttribute(name)
	return if type(value) == "string" then value else fallback
end

-- ShowCard.Styles.<name>: the look's attributes, falling back to the card as built.
local function readStyle(config: Instance, ui: Refs): Style
	local card = ui.card
	local limit = ui.cardLimit
	local maxSize = if limit then limit.MaxSize else Vector2.zero
	return {
		cardWidth = numberAttr(config, "CardWidth", card.Size.X.Scale),
		cardHeight = numberAttr(config, "CardHeight", card.Size.Y.Scale),
		maxWidth = numberAttr(config, "MaxWidth", maxSize.X),
		maxHeight = numberAttr(config, "MaxHeight", maxSize.Y),
		glass = boolAttr(config, "Glass", true),
		strokePalette = stringAttr(config, "StrokePalette", ""),
		titleFont = stringAttr(config, "TitleFont", FONT_NUMBERS),
		titleSize = numberAttr(config, "TitleSize", ui.title.TextSize),
		titleColor = stringAttr(config, "TitleColor", ""),
		titleGlow = boolAttr(config, "TitleGlow", false),
		titleGlowThickness = numberAttr(
			config,
			"TitleGlowThickness",
			if ui.titleGlow then ui.titleGlow.Thickness else 0
		),
		titleGlowTransparency = numberAttr(
			config,
			"TitleGlowTransparency",
			if ui.titleGlow then ui.titleGlow.Transparency else 0
		),
		accentBar = boolAttr(config, "AccentBar", false),
		accentBarWidth = numberAttr(
			config,
			"AccentBarWidth",
			if ui.accentBar then ui.accentBar.Size.X.Scale else 0
		),
		accentBarPx = numberAttr(
			config,
			"AccentBarPx",
			if ui.accentBar then ui.accentBar.Size.Y.Offset else 0
		),
		subtitleFont = stringAttr(config, "SubtitleFont", FONT_NUMBERS),
		subtitleSize = numberAttr(config, "SubtitleSize", ui.subtitle.TextSize),
		subtitleColor = stringAttr(config, "SubtitleColor", ""),
		detailSize = numberAttr(config, "DetailSize", ui.detail.TextSize),
		detailColor = stringAttr(config, "DetailColor", ""),
		detailPill = boolAttr(config, "DetailPill", false),
	}
end

local function fontOf(role: string): Font
	return ClientState.font(if role == FONT_NUMBERS then Fonts.Numbers else Fonts.Labels)
end

-- A style colour: a Content.Palette key, ACCENT (the venue's accentHex), or "" (as built: nil).
local function colourOf(key: string, accent: Color3?): Color3?
	if key == "" then
		return nil
	elseif key == ACCENT then
		return accent
	end
	return ClientState.color(key)
end

-- The build HANDOFF's "Applying a style".
local function applyStyle(ui: Refs, style: Style, accent: Color3?)
	local card = ui.card
	card.Size = UDim2.fromScale(style.cardWidth, style.cardHeight)
	local limit = ui.cardLimit
	if limit and style.maxWidth > 0 and style.maxHeight > 0 then
		limit.MaxSize = Vector2.new(style.maxWidth, style.maxHeight)
	end
	card.BackgroundTransparency = if style.glass then Ui.GlassTransparency else 1
	local stroke = ui.cardStroke
	if stroke then
		local colour = colourOf(style.strokePalette, accent)
		stroke.Enabled = colour ~= nil
		if colour then
			stroke.Color = colour
		end
	end
	local title = ui.title
	title.FontFace = fontOf(style.titleFont)
	title.TextSize = style.titleSize
	local titleColour = colourOf(style.titleColor, accent)
	if titleColour then
		title.TextColor3 = titleColour
	end
	local glow = ui.titleGlow
	if glow then
		glow.Enabled = style.titleGlow and accent ~= nil
		if accent then
			glow.Color = accent
		end
		glow.Thickness = style.titleGlowThickness
		glow.Transparency = style.titleGlowTransparency
	end
	local bar = ui.accentBar
	if bar then
		bar.Visible = style.accentBar and accent ~= nil
		if accent then
			bar.BackgroundColor3 = accent
		end
		bar.Size = UDim2.new(style.accentBarWidth, 0, 0, style.accentBarPx)
	end
	local subtitle = ui.subtitle
	subtitle.FontFace = fontOf(style.subtitleFont)
	subtitle.TextSize = style.subtitleSize
	local subtitleColour = colourOf(style.subtitleColor, accent)
	if subtitleColour then
		subtitle.TextColor3 = subtitleColour
	end
	local detail = ui.detail
	detail.TextSize = style.detailSize
	local detailColour = colourOf(style.detailColor, accent)
	if detailColour then
		detail.TextColor3 = detailColour
	end
	detail.BackgroundTransparency = if style.detailPill then Ui.GlassTransparency else 1
end

-- Pops a card's UIScale in from Ui.PopFromScale (Motion.Pop); none under Reduced Motion.
local function popIn(scale: UIScale?, rm: boolean)
	if scale == nil then
		return
	end
	if rm then
		scale.Scale = 1
		return
	end
	scale.Scale = Ui.PopFromScale
	TweenService:Create(scale, ClientState.tweenInfo(Motion.Pop), { Scale = 1 }):Play()
end

-- The shared title card in a style (FD6; build HANDOFF): no card over FanMailCard (decision #10).
-- False when it did not show.
local function showCard(
	styleName: string,
	title: string,
	subtitle: string,
	detail: string,
	accent: Color3?,
	rm: boolean
): boolean
	local ui = _ui
	local style = _styles[styleName]
	if ui == nil or style == nil or Notify.fanMailShowing() then
		return false
	end
	applyStyle(ui, style, accent)
	ui.card:SetAttribute("Style", styleName)
	ui.title.Text = title
	ui.subtitle.Text = subtitle
	ui.subtitle.Visible = subtitle ~= ""
	ui.detail.Text = detail
	ui.detail.Visible = detail ~= ""
	local leaving = _leaving.card
	if leaving then
		leaving:Cancel() -- a leaving card is taken back
		_leaving.card = nil
	end
	_leaving.cardHideAt = math.huge
	ui.card.Visible = true
	popIn(ui.cardScale, rm)
	return true
end

-- The card leaves (Motion.Leave back to Ui.PopFromScale) and stepCards hides it once that has
-- run; at once under Reduced Motion.
local function hideCard(rm: boolean)
	local ui = _ui
	if ui == nil or not ui.card.Visible or _leaving.cardHideAt < math.huge then
		return
	end
	local scale = ui.cardScale
	if rm or scale == nil then
		ui.card.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	_leaving.card = tween
	_leaving.cardHideAt = os.clock() + Motion.Leave.seconds
	tween:Play()
end

-- VsCard.RivalFace's 12 x 12 pixel head, built once per rival (the mapping of StageFx's PixelGrid).
local function buildPortrait(ui: Refs, rivalIndex: number)
	local row = Content.Rivals[rivalIndex]
	if row == nil or _portraitFor == rivalIndex then
		return
	end
	local old = ui.rivalFace:FindFirstChild(PORTRAIT_NAME)
	if old then
		old:Destroy()
	end
	local portrait = Instance.new("Frame")
	portrait.Name = PORTRAIT_NAME
	portrait.AnchorPoint = Vector2.new(CENTRE, CENTRE)
	portrait.Position = UDim2.fromScale(CENTRE, CENTRE)
	portrait.Size = UDim2.fromScale(PORTRAIT_FILL, PORTRAIT_FILL)
	portrait.BackgroundTransparency = 1
	portrait.BorderSizePixel = 0
	portrait.Active = false
	portrait.ZIndex = ui.rivalFace.ZIndex + 1
	local rows = #row.pixels
	for y, line in row.pixels do
		local columns = #line
		for x = 1, columns do
			local letter = string.sub(line, x, x)
			local key = row.letters[letter]
			if letter ~= EMPTY_PIXEL and key ~= nil and key ~= "" then
				local pixel = Instance.new("Frame")
				pixel.Name = string.format("Pixel%02d_%02d", y, x)
				pixel.BorderSizePixel = 0
				pixel.Active = false
				pixel.BackgroundColor3 = ClientState.color(key)
				pixel.Size = UDim2.fromScale(1 / columns, 1 / rows)
				pixel.Position = UDim2.fromScale((x - 1) / columns, (y - 1) / rows)
				pixel.ZIndex = portrait.ZIndex
				pixel.Parent = portrait
			end
		end
	end
	portrait.Parent = ui.rivalFace
	_portraitFor = rivalIndex
end

-- YOU vs DJ VOLT (FD3.2): your own headshot ringed in your glow, VOLT's pixel head; pops in.
local function showVs(rm: boolean): boolean
	local ui = _ui
	if ui == nil or Notify.fanMailShowing() then
		return false
	end
	ui.youFace.Image = _headshot
	local ring = ui.youRing
	if ring then
		ring.Color = glowColour()
	end
	local you, versus, rival = ui.youLabel, ui.vsLabel, ui.rivalLabel
	if you then
		you.Text = ClientState.copy("ShowYou")
	end
	if versus then
		versus.Text = ClientState.copy("ShowVs")
	end
	local rivalIndex = ClientState.trackRival()
	if Content.Rivals[rivalIndex] == nil then
		rivalIndex = 1
	end
	if rival then
		rival.Text = rivalName(rivalIndex)
	end
	buildPortrait(ui, rivalIndex)
	local leaving = _leaving.vs
	if leaving then
		leaving:Cancel()
		_leaving.vs = nil
	end
	_leaving.vsHideAt = math.huge
	ui.vs.Visible = true
	popIn(ui.vsScale, rm)
	Sfx.play(SFX.VsSting)
	return true
end

local function hideVs(rm: boolean)
	local ui = _ui
	if ui == nil or not ui.vs.Visible or _leaving.vsHideAt < math.huge then
		return
	end
	local scale = ui.vsScale
	if rm or scale == nil then
		ui.vs.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	_leaving.vs = tween
	_leaving.vsHideAt = os.clock() + Motion.Leave.seconds
	tween:Play()
end

-- Every frame: a leaving card hides once its Motion.Leave has run, its leave tween cancelled and
-- its scale back at 1 for the next show, whether or not TweenService advanced meanwhile.
local function stepCards(ui: Refs, now: number)
	if now >= _leaving.cardHideAt then
		_leaving.cardHideAt = math.huge
		local tween = _leaving.card
		_leaving.card = nil
		if tween then
			tween:Cancel()
		end
		ui.card.Visible = false
		local scale = ui.cardScale
		if scale then
			scale.Scale = 1
		end
	end
	if now >= _leaving.vsHideAt then
		_leaving.vsHideAt = math.huge
		local tween = _leaving.vs
		_leaving.vs = nil
		if tween then
			tween:Cancel()
		end
		ui.vs.Visible = false
		local scale = ui.vsScale
		if scale then
			scale.Scale = 1
		end
	end
end

-- The headshot for YouFace: fetched once (pcall), cached; the disc stays dark until it arrives.
local function fetchHeadshot(userId: number)
	local ok, image = pcall(function(): string
		local size = (Enum.ThumbnailSize :: any)[Ui.JumboHeadshotSize]
		return (Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, size))
	end)
	if ok and type(image) == "string" then
		_headshot = image
	end
end

-- The letterbox --------------------------------------------------------------------------------------

-- The bars slide in (Motion.Settle) or out (Motion.Leave); under Reduced Motion they fade.
local function setLetterbox(on: boolean, rm: boolean)
	local target = if on then 1 else 0
	if _box.to == target and _box.rm == rm then
		return
	end
	_box.from = _box.amount
	_box.to = target
	_box.at = os.clock()
	_box.rm = rm
	if not on then
		_box.arrived = math.huge
	end
end

local function stepLetterbox(ui: Refs, now: number)
	local token = if _box.to > _box.from then Motion.Settle else Motion.Leave
	local u = (now - _box.at) / token.seconds
	local amount = if u >= 1
		then _box.to
		else _box.from + (_box.to - _box.from) * ClientState.ease(token, u)
	if u >= 1 and _box.to == 1 and _box.arrived == math.huge then
		_box.arrived = now
	end
	if
		amount == _box.amount
		and (amount == 0 or amount == 1)
		and ui.letterbox.Visible == (amount > 0)
	then
		return -- at rest and drawn
	end
	_box.amount = amount
	local visible = amount > 0
	if ui.letterbox.Visible ~= visible then
		ui.letterbox.Visible = visible
	end
	local bar = ui.barHeight
	local slide = if _box.rm then 0 else bar * (1 - amount)
	local clear = if _box.rm then 1 - amount else 0
	local top = UDim2.fromScale(0, -slide)
	if ui.topBar.Position ~= top then
		ui.topBar.Position = top
	end
	local bottom = UDim2.fromScale(0, 1 + slide)
	if ui.bottomBar.Position ~= bottom then
		ui.bottomBar.Position = bottom
	end
	if ui.topBar.BackgroundTransparency ~= clear then
		ui.topBar.BackgroundTransparency = clear
		ui.bottomBar.BackgroundTransparency = clear
	end
end

-- TAP TO SKIP: long versions only, once the bars have been in for ShowAfterSeconds.
local function skipArmed(now: number): boolean
	return _box.arrived < math.huge and now >= _box.arrived + _skipArm
end

-- The stage offers TAP TO SKIP: a skippable cutscene's long (or rm) version whose bars have been in
-- for the arm time. The hint shows exactly then, and only then does a tap skip (no unseen skip). A
-- story play never: its taps advance lines and its SkipButton skips.
local function skipOffered(stage: Play?, now: number): boolean
	return stage ~= nil
		and not stage.ended
		and stage.scene == nil
		and stage.row.skippable
		and (stage.version == LONG or stage.version == RM)
		and skipArmed(now)
end

local function stepSkipHint(ui: Refs, now: number)
	local wanted = skipOffered(_stage, now)
	if ui.skipHint.Visible ~= wanted then
		ui.skipHint.Visible = wanted
	end
end

-- The ticker ----------------------------------------------------------------------------------------

local function clearIcon(icon: ViewportFrame)
	for _, child in icon:GetChildren() do
		if child.Name == PREVIEW_NAME then
			child:Destroy()
		end
	end
end

-- The ticker icon's pooled GearPreview clone of gearId, framed by the Hud icon rule; false when that
-- preview is missing (the line shows its glyph).
local function iconFor(ui: Refs, gearId: string): boolean
	if _icon.gear == gearId and _icon.model and _icon.model.Parent then
		return true
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local previews = if assets then assets:FindFirstChild("GearPreview") else nil
	local template = if previews then previews:FindFirstChild(gearId) else nil
	if template == nil or not template:IsA("Model") then
		return false
	end
	clearIcon(ui.icon)
	local model = template:Clone()
	model.Name = PREVIEW_NAME
	local box, size = model:GetBoundingBox()
	_icon.focus = box.Position
	_icon.distance = size.Magnitude / 2 / math.sin(math.rad(Ui.IconFov) / 2) / Ui.IconFill
	local camera = _icon.camera
	if camera == nil then
		local created = Instance.new("Camera")
		created.Name = PREVIEW_CAMERA
		created.FieldOfView = Ui.IconFov
		created.Parent = ui.icon
		_icon.camera = created
		camera = created
	end
	ui.icon.CurrentCamera = camera
	model.Parent = ui.icon
	_icon.model = model
	_icon.gear = gearId
	return true
end

local function aimIcon(angle: number)
	local camera = _icon.camera
	if camera == nil then
		return
	end
	local pitch = math.rad(Ui.IconPitchDegrees)
	local flat = math.cos(pitch) * _icon.distance
	local eye = _icon.focus
		+ Vector3.new(
			math.sin(angle) * flat,
			math.sin(pitch) * _icon.distance,
			math.cos(angle) * flat
		)
	camera.CFrame = CFrame.lookAt(eye, _icon.focus)
end

-- 7.2's pop-out: the icon grows to PopHeightFraction of the screen height (PopMinPx..PopMaxPx),
-- anchored at its bottom-right, with its LaserCyan stroke and one sweep band.
local function popOutIcon(ui: Refs, rm: boolean)
	local icon = ui.icon
	local height = ui.gui.AbsoluteSize.Y
	local fraction = numberAttr(icon, ATTR_POP_FRACTION, 0)
	local low = numberAttr(icon, ATTR_POP_MIN, 0)
	local high = numberAttr(icon, ATTR_POP_MAX, low)
	if fraction <= 0 or height <= 0 then
		return
	end
	local side = math.clamp(math.round(fraction * height), low, math.max(low, high))
	local size = UDim2.fromOffset(side, side)
	local stroke = ui.iconStroke
	if stroke then
		stroke.Enabled = true
	end
	if rm then
		icon.Size = size
		return
	end
	TweenService:Create(icon, ClientState.tweenInfo(Motion.Pop), { Size = size }):Play()
	_ticker.sweepAt = os.clock() + ShowCfg.IconSweepDelaySeconds
end

local function restoreIcon(ui: Refs)
	ui.icon.Size = _icon.size
	local stroke = ui.iconStroke
	if stroke then
		stroke.Enabled = false
	end
	local sweep = ui.sweep
	if sweep then
		sweep.Visible = false
		sweep.Position = _ticker.sweepRest
	end
	_ticker.sweepAt = math.huge
end

-- A line for the ticker queue (one card on screen; FD1: a card waiting past
-- Showtime.TickerMaxWaitSeconds is dropped).
local function enqueue(
	text: string,
	glyph: string,
	gearId: string,
	gold: boolean,
	popOut: boolean,
	sound: string
)
	if text == "" then
		return
	end
	table.insert(_queue, {
		text = text,
		glyph = glyph,
		gearId = gearId,
		gold = gold,
		popOut = popOut,
		sound = sound,
		queued = os.clock(),
	})
end

-- A new glow's line on the ticker (its toast was dropped for a win whose card cannot carry it).
local function glowLine(glow: string)
	enqueue(ClientState.copy("ShowNewGlow", { glow = glow }), "ShowGlyphWin", "", true, false, "")
end

local function tickerIdle(): boolean
	return _shown == nil and #_queue == 0
end

local function showTicker(ui: Refs, card: Card, now: number)
	_shown = card
	_ticker.rm = ClientState.reducedMotion()
	ui.tickerLabel.Text = card.text
	local iconShown = card.gearId ~= "" and iconFor(ui, card.gearId)
	ui.icon.Visible = iconShown
	ui.glyph.Visible = not iconShown
	if not iconShown then
		ui.glyph.Text = if card.glyph ~= "" then ClientState.copy(card.glyph) else ""
	end
	local stroke = ui.tickerStroke
	if stroke then
		stroke.Color = ClientState.color(if card.gold then PALETTE_GOLD else Ui.GlassStroke)
	end
	restoreIcon(ui)
	_icon.turn = numberAttr(ui.icon, ATTR_TURN, 0)
	_icon.shownAt = now
	if iconShown then
		aimIcon(0)
	end
	ui.ticker.Visible = true
	_ticker.phase = TICKER_ENTER
	_ticker.at = now
	_ticker.shownAt = now
	countUp(HOOK.Ticker)
	if card.sound ~= "" then
		Sfx.play(card.sound)
	end
	if card.popOut and iconShown then
		popOutIcon(ui, _ticker.rm)
	end
end

local function stepTicker(ui: Refs, now: number)
	for index = #_queue, 1, -1 do
		if now - _queue[index].queued > ShowCfg.TickerMaxWaitSeconds then
			table.remove(_queue, index)
		end
	end
	local storyStage = _stage ~= nil and (_stage :: Play).scene ~= nil
	if _shown == nil and not storyStage then -- the queue waits while a story play holds the stage
		local nextCard = table.remove(_queue, 1)
		if nextCard then
			showTicker(ui, nextCard, now)
		end
	end
	if _shown == nil then
		return
	end
	local slide = 0
	if _ticker.phase == TICKER_ENTER then
		local u = (now - _ticker.at) / Motion.Settle.seconds
		if u >= 1 or _ticker.rm then
			_ticker.phase = TICKER_HOLD
		else
			slide = _ticker.slideFromY * (1 - ClientState.ease(Motion.Settle, u))
		end
	end
	if _ticker.phase == TICKER_HOLD and now - _ticker.shownAt >= ShowCfg.TickerSeconds then
		_ticker.phase = TICKER_LEAVE
		_ticker.at = now
	end
	if _ticker.phase == TICKER_LEAVE then
		local u = (now - _ticker.at) / Motion.Leave.seconds
		if u >= 1 or _ticker.rm then
			ui.ticker.Visible = false
			restoreIcon(ui)
			_shown = nil
			_ticker.phase = TICKER_IDLE
			return
		end
		slide = _ticker.slideFromY * ClientState.ease(Motion.Leave, u)
	end
	local y = ClientState.tickerY(_box.amount) + slide
	local position = ui.ticker.Position
	if position.Y.Scale ~= y then
		ui.ticker.Position = UDim2.new(position.X.Scale, position.X.Offset, y, position.Y.Offset)
	end
	if ui.icon.Visible and not _ticker.rm and _icon.turn > 0 then
		aimIcon(FULL_TURN * _icon.turn * (now - _icon.shownAt))
	end
	local sweep = ui.sweep
	if sweep and now >= _ticker.sweepAt then
		local u = (now - _ticker.sweepAt) / ShowCfg.IconSweepSeconds
		if u >= 1 then
			sweep.Visible = false
			sweep.Position = _ticker.sweepRest
			_ticker.sweepAt = math.huge
		else
			-- one band crosses from its rest X to the mirror X (build: -0.4 -> 1.4), Quad Out
			local from = _ticker.sweepRest.X.Scale
			local x = from + (1 - 2 * from) * ClientState.ease(Motion.Settle, u)
			sweep.Visible = true
			sweep.Position = UDim2.new(
				x,
				_ticker.sweepRest.X.Offset,
				_ticker.sweepRest.Y.Scale,
				_ticker.sweepRest.Y.Offset
			)
		end
	end
end

-- The camera ------------------------------------------------------------------------------------------

-- A shot over seconds (CameraRig cross-fades it under Reduced Motion); counted when it took.
local function takeShot(play: Play, shotId: string, seconds: number)
	if not play.camera then
		return
	end
	local fades = ClientState.reducedMotion()
	if CameraRig.playShot(shotId, seconds) then
		play.shotHeld = true
		countUp(if fades then HOOK.Fades else HOOK.Shots)
	end
end

-- The rm versions' cross-fade cuts (FD1): to a shot, or home (nil).
local function fadeShot(play: Play, shotId: string?)
	if not play.camera then
		return
	end
	if shotId == nil then
		if play.shotHeld and CameraRig.fadeShot(nil) then
			countUp(HOOK.Fades)
		end
		play.shotHeld = false
		return
	end
	if CameraRig.fadeShot(shotId) then
		play.shotHeld = true
		countUp(HOOK.Fades)
	end
end

local function releaseShot(play: Play, seconds: number)
	if not play.shotHeld then
		return
	end
	play.shotHeld = false
	CameraRig.releaseShot(seconds)
	if ClientState.reducedMotion() then
		countUp(HOOK.Fades)
	end
end

-- Plays ------------------------------------------------------------------------------------------------

local function addStep(steps: { Step }, at: number, run: () -> ())
	table.insert(steps, { at = at, order = #steps, run = run })
end

-- What ShowtimeLast calls a play: a story play by its scene id, any other by its moment id.
local function lastName(play: Play): string
	local scene = play.scene
	return if scene then scene.id else play.id
end

local function takeStage(play: Play)
	_stage = play
	ClientState.setShowtime({ id = play.id, version = play.version, cinematic = true })
	setLetterbox(true, play.rm)
	hook(HOOK.State, play.id)
	local scene = play.scene
	hook(HOOK.StoryScene, if scene then scene.id else "")
end

local function leaveStage(play: Play)
	if _stage ~= play then
		return
	end
	_stage = nil
	ClientState.setShowtime(nil)
	setLetterbox(false, play.rm)
	hideCard(play.rm)
	hideVs(play.rm)
	hook(HOOK.State, STATE_IDLE)
	hook(HOOK.StoryScene, "")
end

-- A play ends: every finish runs (the end state at once; harmless after a normal end), the camera
-- goes home, the stage clears. skipped: a tap ended it (ShowtimeLast says so).
local function endPlay(play: Play, skipped: boolean)
	if play.ended then
		return
	end
	play.ended = true
	for _, finish in play.finish do
		local ok, err = pcall(finish)
		if not ok then
			warnOnce(
				"finish " .. play.id,
				"Showtime: " .. play.id .. " did not finish: " .. tostring(err)
			)
		end
	end
	releaseShot(play, if skipped then ShowCfg.SkipReturnSeconds else Motion.EaseCam.seconds)
	leaveStage(play)
	if skipped and play.own then
		hook(
			HOOK.Last,
			lastName(play) .. VERSION_SEPARATOR .. play.version .. VERSION_SEPARATOR .. SKIPPED
		)
	end
	if _count == play then
		_count = nil
	end
	if play.scene ~= nil and play.ack then
		ClientState.sceneDone(play.sceneIndex, play.serial, skipped)
	end
end

local function newPlay(
	id: string,
	version: string,
	booth: number,
	own: boolean,
	detail: Detail
): Play
	local row = Content.MomentById[id]
	-- the Cold Open plays booth-less on world shots: its camera needs no booth
	local boothOk = id == MOMENT.ColdOpen or (booth > 0 and booth == ClientState.boothIndex())
	local cameraOk = row.camera
		and own
		and boothOk
		and ClientState.panel() == nil
		and ClientState.cameraMode() ~= Modes.Lineup
	return {
		id = id,
		row = row,
		version = version,
		booth = booth,
		own = own,
		stage = own and row.kind == Values.MomentCutscene and version ~= CARD,
		rm = ClientState.reducedMotion(),
		camera = cameraOk and version ~= SHORT and version ~= CARD,
		anchor = ClientState.serverNow(),
		scale = 1,
		steps = {},
		index = 1,
		done = 0,
		startClock = os.clock(),
		shotHeld = false,
		ended = false,
		open = nil,
		finish = {},
		windowEnd = math.huge,
		replanned = false,
		detail = detail,
		scene = nil,
		sceneIndex = 0,
		serial = 0,
		ack = false,
		client = false,
		lines = {},
		lineNo = 0,
		lineShownAt = 0,
		lineTyped = true,
		typedAt = 0,
	}
end

local BUILDERS: { [string]: (Play, { Step }) -> () } = {}

-- Builds the play's frozen timeline, puts it on the stage (a cutscene's full version), runs its
-- opening and records it (ShowtimeLast, ShowtimePlayed).
local function startPlay(play: Play)
	local builder = BUILDERS[play.id]
	local steps: { Step } = {}
	if builder then
		builder(play, steps)
	end
	table.sort(steps, function(a: Step, b: Step): boolean
		if a.at ~= b.at then
			return a.at < b.at
		end
		return a.order < b.order
	end)
	play.steps = table.freeze(steps)
	if play.windowEnd < math.huge and play.done > 0 then
		local window = play.windowEnd - play.anchor
		if window < play.done then
			play.scale = math.max(ShowCfg.MinTimeScale, window / play.done)
		end
	end
	table.insert(_plays, play)
	if play.own then
		countUp(HOOK.Played)
		hook(HOOK.Last, lastName(play) .. VERSION_SEPARATOR .. play.version)
	end
	if play.stage then
		takeStage(play)
	end
	local open = play.open
	if open then
		local ok, err = pcall(open)
		if not ok then
			warnOnce(
				"open " .. play.id,
				"Showtime: " .. play.id .. " did not open: " .. tostring(err)
			)
		end
	end
end

local function walkPlay(play: Play, serverNow: number)
	while not play.ended do
		local step = play.steps[play.index]
		if step == nil or serverNow < play.anchor + step.at * play.scale then
			return
		end
		play.index += 1
		local ok, err = pcall(step.run)
		if not ok then
			warnOnce(
				"step " .. play.id,
				"Showtime: a " .. play.id .. " step failed: " .. tostring(err)
			)
		end
	end
end

-- The light snaps of a Venue Unlock: one held step on (governed), LightSnap a semitone up per snap.
local function snapLight(play: Play)
	local snap = StageFx.snapVenueLight(play.booth)
	if snap > 0 and play.own then
		Sfx.play(SFX.LightSnap, {
			semitones = (snap - 1) * Audio.LightSnapSemitones,
			noJitter = true,
		})
	end
end

-- The trophy on the play's booth (held until the count-in); counted when it rose.
local function riseTrophy(play: Play)
	local showFx = fx()
	if showFx and showFx.trophy(play.booth, play.rm, ClientState.countInStart()) then
		countUp(HOOK.Trophies)
		if play.own then
			Sfx.play(SFX.TrophyRise)
		end
	end
end

-- Venue Unlock (FD3.1, decision 1) ------------------------------------------------------------------

local function venueCard(play: Play)
	local venue = Content.Venues[play.detail.venue]
	if venue == nil then
		return
	end
	local title, subtitle = titleParts(venue.showTitle)
	local newGear = 0
	for _, gear in Content.Gear do
		if gear.venueMin == play.detail.venue then
			newGear += 1
		end
	end
	local detail = ClientState.copy("ShowVenueDetail", {
		mult = venue.mult,
		cap = venue.levelCap,
		count = newGear,
	})
	if
		showCard(STYLE.Venue, title, subtitle, detail, ClientState.color(venue.accentHex), play.rm)
	then
		Sfx.play(SFX.ShowTitle)
	end
end

BUILDERS[MOMENT.VenueUnlock] = function(play: Play, steps: { Step })
	local booth = play.booth
	local own = play.own
	local style = play.detail.style
	local print = style == Values.VenueBuildPrint
	local showFx = fx()
	if play.version == CARD then
		addStep(steps, 0, function()
			if showFx then
				showFx.venueFinish(booth)
			end
			if own then
				local venue = Content.Venues[play.detail.venue]
				local head = if venue then (titleParts(venue.showTitle)) else ""
				enqueue(
					ClientState.copy("ShowVenueOpen", { venue = head }),
					"ShowGlyphVenue",
					"",
					false,
					false,
					""
				)
			end
		end)
		addStep(steps, 0, function()
			endPlay(play, false)
		end)
		return
	end
	local short = play.version == SHORT
	local rm = play.version == RM
	local times = if short
		then Times.VenueUnlock.short
		elseif rm then Times.VenueUnlock.rm
		else Times.VenueUnlock.long
	local buildStep = if short then ShowCfg.ShortBuildStepSeconds else ShowCfg.BuildStepSeconds
	local lightStep = if short then ShowCfg.ShortLightStepSeconds else ShowCfg.LightStepSeconds
	local shutterUp = if short then ShowCfg.ShortShutterSeconds else ShowCfg.ShutterUpSeconds
	-- the window opens: lights and new fans wait, the build gets ready (the copy of the old room
	-- was taken while it was still lit), the shutter rolls down
	play.open = function()
		-- late: the swap came first, or a replay of the room on stage (no swap is coming)
		local late = play.anchor < math.huge
		if own then
			CrowdFx.holdArrivals(booth, true)
		end
		if showFx then
			local seconds = if late
				then 0
				elseif short then ShowCfg.ShortShutterSeconds
				else ShowCfg.ShutterSeconds
			if play.detail.replay then
				showFx.venueReplay(booth, style, play.rm, own)
			else
				showFx.venueOpen(booth, style, play.rm, own, seconds)
			end
			if own and not print and not late then
				Sfx.play(SFX.ShutterRoll)
			end
		end
		-- the pieces go dark now and the arriving room binds dark; the room on stage keeps its
		-- light until the swap replaces it with its lit copy, unless no swap is coming (late)
		StageFx.holdVenueLights(booth, true, late)
	end
	table.insert(play.finish, function()
		if showFx then
			showFx.venueFinish(booth)
		end
		StageFx.holdVenueLights(booth, false)
		if own then
			CrowdFx.holdArrivals(booth, false)
			CrowdFx.showMood(booth, nil)
		end
	end)
	-- 0.0: the swap (ShowFx hid the new room the frame it came); the old room goes. Durations handed
	-- to ShowFx and CameraRig are scaled like the steps (a shrunk window; replanVenue runs first).
	addStep(steps, 0, function()
		if showFx and print then
			showFx.venueDown(booth, times.build * play.scale)
		end
		if own then
			Sfx.play(if print then SFX.HoloPrint else SFX.VenueDoors)
			if not short and not rm then
				takeShot(
					play,
					if print then SHOT.VenueFront else SHOT.VenueCrane,
					ShowCfg.RiseSeconds * play.scale
				)
			end
		end
	end)
	if rm then
		addStep(steps, Times.VenueUnlock.rm.fade, function()
			fadeShot(play, SHOT.VenueHero)
		end)
	end
	if not print then
		addStep(steps, times.shutterUp, function()
			if showFx then
				showFx.venueShutterUp(booth, shutterUp * play.scale)
			end
		end)
	end
	addStep(steps, times.build, function()
		if showFx then
			showFx.venueBuild(
				booth,
				(times.hero - times.build) * play.scale,
				buildStep * play.scale
			)
		end
		if own and print and not rm then
			Sfx.play(SFX.HoloPrint)
		end
	end)
	addStep(steps, times.hero, function()
		if own then
			if not short and not rm then
				takeShot(play, SHOT.VenueHero, ShowCfg.HeroShotSeconds * play.scale)
			end
			CrowdFx.runIn(booth, CrowdFx.RunFrom.Back)
			Sfx.play(SFX.CrowdRoar)
		end
	end)
	-- the lights snap on one step at a time from the hero shot (the backdrop, then each piece in
	-- Content.Gear order); the release puts on whatever is still dark
	for step = 0, #Content.Gear do
		local at = times.hero + step * lightStep
		if at >= times.done then
			break
		end
		addStep(steps, at, function()
			snapLight(play)
		end)
	end
	if own then
		addStep(steps, times.card, function()
			CrowdFx.showMood(booth, MOOD.Celebrate)
			StageFx.djPlay(CLIP.VictoryPose, nextBeat())
			venueCard(play)
		end)
	end
	if rm then
		addStep(steps, Times.VenueUnlock.rm.fadeHome, function()
			fadeShot(play, nil)
		end)
	end
	addStep(steps, times.done, function()
		endPlay(play, false)
	end)
	play.done = times.done
end

-- VOLT Entrance (FD3.2, decision 2) --------------------------------------------------------------------

BUILDERS[MOMENT.VoltEntrance] = function(play: Play, steps: { Step })
	local showFx = fx()
	local rm = play.version == RM
	local cued = false
	local function cueIntro(t: number?)
		cued = true
		StageFx.rivalPlay(RIVAL.Intro, if t then beatAt(play, t) else nil)
	end
	table.insert(play.finish, function()
		if showFx then
			showFx.wallFinish()
		end
		StageFx.rivalSettle()
		if not cued then
			cueIntro(nil) -- a skip before the reveal: VOLT is there, finger wag and all
		end
	end)
	if play.version == CARD then
		addStep(steps, 0, function()
			cueIntro(nil)
			endPlay(play, false)
		end)
		return
	end
	if play.version == SHORT then
		local t = Times.VoltEntrance.short
		addStep(steps, 0, function()
			cueIntro(t.point) -- his own slide-in carries him; the point lands on t.point
			Sfx.play(SFX.VoltChallenge)
		end)
		addStep(steps, t.vs, function()
			showVs(play.rm)
		end)
		addStep(
			steps,
			math.min(t.vs + ShowCfg.VsCardSeconds, t.done - Motion.Leave.seconds),
			function()
				hideVs(play.rm)
			end
		)
		addStep(steps, t.done, function()
			endPlay(play, false)
		end)
		play.done = t.done
		return
	end
	local t = Times.VoltEntrance.long
	addStep(steps, 0, function()
		if rm then
			fadeShot(play, SHOT.VoltWall)
		else
			takeShot(play, SHOT.VoltWall, ShowCfg.VoltShotSeconds)
		end
		if showFx then
			showFx.wallGlitch(ShowCfg.VoltGlitchSeconds * play.scale, play.rm)
		end
		Sfx.play(SFX.WallGlitch)
	end)
	addStep(steps, ShowCfg.VoltGlitchSeconds, function()
		if showFx then
			showFx.wallEyes()
		end
		Sfx.play(SFX.VoltEyes)
	end)
	addStep(steps, t.reveal, function()
		if showFx then
			showFx.wallReveal(ShowCfg.VoltRevealSeconds * play.scale)
		end
		StageFx.rivalSettle()
		cueIntro(t.point) -- the whole wag shows; its forward point lands on t.point
		Sfx.play(SFX.VoltChallenge)
	end)
	addStep(steps, t.vs, function()
		showVs(play.rm)
	end)
	addStep(steps, math.min(t.vs + ShowCfg.VsCardSeconds, t.done - Motion.Leave.seconds), function()
		hideVs(play.rm)
	end)
	addStep(steps, t.release, function()
		if rm then
			fadeShot(play, nil)
		else
			releaseShot(play, Motion.EaseCam.seconds)
		end
	end)
	addStep(steps, t.done, function()
		endPlay(play, false)
	end)
	play.done = t.done
end

-- Boss Victory and Loss (FD3.3, decision 3) ------------------------------------------------------------

local function resultCard(play: Play)
	local detail = play.detail
	local glow = if detail.glow ~= ""
		then ClientState.copy("ShowNewGlow", { glow = detail.glow })
		else ""
	local shown = showCard(
		STYLE.Result,
		ClientState.copy("ShowBossWinTitle", { rival = rivalName(detail.rival) }),
		ClientState.copy("ShowBossWinSub", { cheers = detail.cheers, fans = detail.fans }),
		glow,
		nil,
		play.rm
	)
	if shown then
		if _resultDetail == detail then
			_resultDetail = nil -- the card carries the glow: a later glow line goes to the ticker
		end
		Sfx.play(SFX.ShowTitle)
	end
	-- Not shown (FanMailCard holds the spot): _resultDetail stays, so the finish puts the glow
	-- on the ticker.
end

BUILDERS[MOMENT.BossVictory] = function(play: Play, steps: { Step })
	local showFx = fx()
	local booth = play.booth
	local rm = play.version == RM
	local risen = false
	local function trophy()
		if not risen and booth > 0 then
			risen = true
			riseTrophy(play)
		end
	end
	table.insert(play.finish, function()
		trophy() -- the end state has the trophy on the plate
		if showFx and booth > 0 then
			showFx.trophyFinish(booth)
		end
		if booth > 0 then
			CrowdFx.showMood(booth, nil)
		end
		if _resultDetail == play.detail then
			_resultDetail = nil
			-- the card never showed (a skip, the window closing): the ticker carries its new glow
			if play.detail.glow ~= "" then
				glowLine(play.detail.glow)
			end
		end
	end)
	if play.version == CARD then
		addStep(steps, 0, function()
			StageFx.rivalPlay(RIVAL.Win)
			if booth > 0 then
				StageFx.fireAll(booth, 1)
			end
			trophy()
			enqueue(
				ClientState.copy("ShowBossWinTitle", { rival = rivalName(play.detail.rival) }),
				"ShowGlyphWin",
				"",
				false,
				false,
				""
			)
			if play.detail.glow ~= "" then
				-- its toast was dropped for this card: the ticker carries the new glow
				glowLine(play.detail.glow)
			end
			endPlay(play, false)
		end)
		return
	end
	local t = if play.version == SHORT then Times.BossVictory.short else Times.BossVictory.long
	addStep(steps, 0, function()
		StageFx.rivalPlay(RIVAL.Win) -- StageFx turns, wobbles and bows him (S3)
		if showFx then
			showFx.wallSparks(play.rm)
		end
		if booth > 0 then
			CrowdFx.showMood(booth, MOOD.Celebrate)
		end
		Sfx.play(SFX.VoltShortCircuit)
	end)
	addStep(steps, t.fire, function()
		if booth > 0 then
			StageFx.fireAll(booth, 1)
		end
		Sfx.play(SFX.CrowdRoar)
	end)
	addStep(steps, t.spin, function()
		StageFx.djPlay(CLIP.Spin)
	end)
	if play.version ~= SHORT then
		addStep(steps, Times.BossVictory.long.push, function()
			if rm then
				fadeShot(play, SHOT.VictoryPush)
			else
				takeShot(play, SHOT.VictoryPush, ShowCfg.VictoryPushSeconds)
			end
		end)
	end
	addStep(steps, t.trophy, trophy)
	addStep(steps, t.pose, function()
		StageFx.djPlay(CLIP.VictoryPose)
	end)
	addStep(steps, t.card, function()
		resultCard(play)
	end)
	addStep(steps, t.bow, function()
		StageFx.rivalPlay(RIVAL.Bow) -- his bow lands before the card leaves (decision 3)
	end)
	addStep(steps, t.release, function()
		if rm then
			fadeShot(play, nil)
		else
			releaseShot(play, Motion.EaseCam.seconds)
		end
		hideCard(play.rm)
	end)
	addStep(steps, t.done, function()
		endPlay(play, false)
	end)
	play.done = t.done
end

BUILDERS[MOMENT.BossLoss] = function(play: Play, steps: { Step })
	if play.version == CARD then
		addStep(steps, 0, function()
			StageFx.rivalPlay(RIVAL.Lose)
			enqueue(ClientState.copy("ShowBossLossTitle"), "ShowGlyphNext", "", false, false, "")
			endPlay(play, false)
		end)
		return
	end
	local t = Times.BossLoss.short
	addStep(steps, 0, function()
		StageFx.rivalPlay(RIVAL.Lose) -- a cheeky dance, never at the player (FD3.3)
	end)
	addStep(steps, t.bow, function()
		StageFx.djPlay(CLIP.Bow)
	end)
	addStep(steps, t.card, function()
		-- no sound of its own: Notify keeps CrowdAww, then Applause
		showCard(
			STYLE.Loss,
			ClientState.copy("ShowBossLossTitle"),
			ClientState.copy("ShowBossLossSub", { count = Balance.Set.BossEveryTracks }),
			"",
			nil,
			play.rm
		)
	end)
	addStep(steps, t.release, function()
		hideCard(play.rm)
	end)
	addStep(steps, t.done, function()
		endPlay(play, false)
	end)
	play.done = t.done
end

-- Flourishes (FD3.4-FD3.7) --------------------------------------------------------------------------

BUILDERS[MOMENT.GearUnbox] = function(play: Play, steps: { Step })
	local showFx = fx()
	local booth = play.booth
	local gearId = play.detail.gearId
	local row = Content.GearById[gearId]
	addStep(steps, 0, function()
		if row then
			enqueue(
				ClientState.copy("ShowNewGearWords", { gear = row.displayName, words = row.words }),
				"",
				gearId,
				true,
				true,
				SFX.NewGear
			)
		end
		if showFx and booth > 0 and not lowQuality() then
			showFx.screenShow(booth, gearId, ShowCfg.UnboxScreenSeconds, play.rm)
		end
	end)
	addStep(steps, Times.GearUnbox.sweep, function()
		local model = ClientState.booth(booth)
		local folder = if model then model:FindFirstChild(NAME_GEAR) else nil
		local piece = if folder then folder:FindFirstChild(gearId) else nil
		if piece == nil or not piece:IsA("Model") then
			return
		end
		local box, size = piece:GetBoundingBox()
		local left = (box * CFrame.new(-size.X / 2, 0, 0)).Position
		local right = (box * CFrame.new(size.X / 2, 0, 0)).Position
		if StageFx.sweepSpot(booth, left, right, ShowCfg.UnboxSweepSeconds) then
			Sfx.play(SFX.SpotSweep)
		end
	end)
	addStep(steps, play.row.longSeconds, function()
		endPlay(play, false)
	end)
	play.done = play.row.longSeconds
end

BUILDERS[MOMENT.TierUp] = function(play: Play, steps: { Step })
	local detail = play.detail
	local row = Content.GearById[detail.gearId]
	addStep(steps, 0, function()
		-- two semitones per tier (one more step for MAX, whose tier stays)
		local step = RhythmMath.levelTier(detail.level) - 1 + (if detail.maxed then 1 else 0)
		Sfx.play(SFX.TierUp, { semitones = step * Audio.TierUpSemitones, noJitter = true })
		StageFx.djPlay(CLIP.Point)
		if play.version == LONG and row then
			local text = if detail.maxed
				then ClientState.copy("ShowTierMax", { gear = row.displayName })
				else ClientState.copy(
					"ShowTierUp",
					{ gear = row.displayName, level = detail.level }
				)
			enqueue(text, "ShowGlyphZone", "", true, false, "")
		end
	end)
	local done = if play.version == LONG then play.row.longSeconds else play.row.shortSeconds
	addStep(steps, done, function()
		endPlay(play, false)
	end)
	play.done = done
end

BUILDERS[MOMENT.InTheZone] = function(play: Play, steps: { Step })
	addStep(steps, 0, function()
		Sfx.play(SFX.ZoneOn)
		if play.version == LONG then
			enqueue(ClientState.copy("ShowZone"), "ShowGlyphZone", "", true, false, "")
		end
	end)
	addStep(steps, play.row.longSeconds, function()
		endPlay(play, false)
	end)
	play.done = play.row.longSeconds
end

-- About eight beats (FD3.7): the pit cheers and hops where it stands until the wave at waveBeats
-- (the fans the server adds run in from the sides by themselves, CrowdFx's arrivals), then the back
-- row's phones until waveBeats + Showtime.PhoneSwayBeats x 2. Nobody is re-run: with the pit at its
-- cap nothing new comes, and a re-run would jump visible fans to the side start (the Game Master's
-- decision on S3's #P2-1), so this moment never calls CrowdFx.runIn.
BUILDERS[MOMENT.FanMilestone] = function(play: Play, steps: { Step })
	local showFx = fx()
	local booth = play.booth
	local milestone = play.detail.milestone
	local period = ClientState.period()
	local waveBeat = Times.FanMilestone.waveBeats
	local animated = period > 0 and booth > 0
	table.insert(play.finish, function()
		if showFx then
			showFx.phonesStop()
		end
	end)
	addStep(steps, 0, function()
		if animated then
			CrowdFx.showMood(booth, MOOD.Celebrate, ClientState.beatNow() + waveBeat)
		end
		if milestone then
			enqueue(milestone.title, "ShowGlyphFans", "", true, false, "")
		end
		Sfx.play(SFX.FansArrive)
		Sfx.play(SFX.CrowdRoar)
		StageFx.djPlay(CLIP.CrowdPump)
	end)
	if not animated then
		addStep(steps, play.row.longSeconds, function()
			endPlay(play, false)
		end)
		play.done = play.row.longSeconds
		return
	end
	local phonesBeat = waveBeat + ShowCfg.WaveBeatsAcross + 1
	local endBeat = waveBeat + ShowCfg.PhoneSwayBeats * 2
	addStep(steps, waveBeat * period, function()
		CrowdFx.showMood(booth, MOOD.Wave, ClientState.beatNow() + ShowCfg.WaveBeatsAcross + 1)
	end)
	if phonesBeat < endBeat then
		addStep(steps, phonesBeat * period, function()
			local beats = endBeat - phonesBeat
			CrowdFx.showMood(booth, MOOD.Phones, ClientState.beatNow() + beats)
			if showFx and not lowQuality() then
				showFx.phones(booth, beats * period, play.rm)
			end
		end)
	end
	addStep(steps, endBeat * period, function()
		endPlay(play, false)
	end)
	play.done = endBeat * period
end

-- Between Songs (FD3.8): the next song's line, your DJ's wave and the crowd's clap at the Gap's
-- start, then 3-2-1 on the wall (not in a boss Gap while Showtime.WallCountInBossGap is false) on
-- heard beats -Showtime.CountInBeats..-1, and everything clear on beat 0. Hud, MusicSync and
-- CameraRig run their own parts of the count-in.
BUILDERS[MOMENT.BetweenSongs] = function(play: Play, steps: { Step })
	local showFx = fx()
	local detail = play.detail
	local now = ClientState.serverNow()
	play.anchor = now
	local bossGap = detail.bossGap
	local wallCount = not bossGap or ShowCfg.WallCountInBossGap
	local countIn = ShowCfg.CountInBeats
	if ClientState.heardTime(-countIn) > now then
		addStep(steps, 0, function()
			local row = ClientState.trackRow()
			if row then
				local bpm = ClientState.displayBpm(ClientState.bpm())
				-- VOLT owns his section of the wall while his panel is up: in a boss Gap, and
				-- in the Gap after his row, where it is held for his reaction until the count-in
				-- (FD3.3). The NEXT plate would cover him there; the ticker still has the line.
				if showFx and not bossGap and not StageFx.rivalShown() then
					showFx.wallNext(
						ClientState.copy("ShowNext", { track = row.displayName }),
						ClientState.copy("ShowBpm", { bpm = bpm })
					)
				end
				if tickerIdle() then
					enqueue(
						ClientState.copy("ShowTickerNext", { track = row.displayName, bpm = bpm }),
						"ShowGlyphNext",
						"",
						false,
						false,
						""
					)
				end
			end
			if detail.wave then
				StageFx.djPlay(CLIP.Wave)
			end
			CrowdFx.showMood(ALL_BOOTHS, MOOD.Clap, 0)
		end)
	end
	local counted = false
	for count = countIn, 1, -1 do
		local at = ClientState.heardTime(-count) - now
		local ends = ClientState.heardTime(-count + 1) - now
		if ends > 0 then
			addStep(steps, math.max(at, 0), function()
				if not counted then
					counted = true
					countUp(HOOK.CountIn)
				end
				if showFx and wallCount then
					showFx.wallCount(count, not bossGap, play.rm)
				end
			end)
		end
	end
	local zero = math.max(ClientState.heardTime(0) - now, 0)
	table.insert(play.finish, function()
		if showFx then
			showFx.wallClear()
		end
	end)
	addStep(steps, zero, function()
		endPlay(play, false)
	end)
	play.done = zero
end

-- The story: dialogue, scene steps, the ChapterCard (run S6) ---------------------------------------

-- One builder, called once below, keeps the story's helpers and state out of Showtime's module scope
-- (Luau allows 200 registers there and S4 left it at 199); the rest of Showtime calls StoryFlow.
local function buildStoryFlow()
	local Story = Balance.Story
	local storyWaiting: StoryRequest? = nil -- a story play waiting for the stage
	local heldSerial = -1 -- the server hold last queued (its SceneSerial)
	local faceShown: GuiObject? = nil -- the portrait the Dialogue shows
	local lineLength = 0 -- the line on screen, in graphemes
	local chapterCard: Play? = nil -- the ChapterCard on screen (a RecordFreed adds its record line)
	local chapterTitle = ""

	-- The Dialogue's portrait of a cast row (looped or not), built once into Portrait.Grid and kept.
	local function faceFor(ui: Refs, castId: string, looped: boolean): GuiObject?
		local grid = ui.portraitGrid
		if grid == nil then
			return nil
		end
		local name = FACE_PREFIX .. castId .. (if looped then FACE_LOOPED else "")
		local existing = grid:FindFirstChild(name)
		if existing and existing:IsA("GuiObject") then
			return existing
		end
		local pixels, letters = ClientState.castPixels(castId, looped)
		if #pixels == 0 then
			return nil
		end
		local face = Instance.new("Frame")
		face.Name = name
		face.Size = UDim2.fromScale(1, 1)
		face.BackgroundTransparency = 1
		face.BorderSizePixel = 0
		face.Active = false
		face.Visible = false
		face.ZIndex = grid.ZIndex + 1
		ClientState.buildPixels(face, pixels, letters, face.ZIndex)
		face.Parent = grid
		return face
	end

	-- The speaker's pieces (portrait, name, line) show from a play's first line on.
	local function setSpeakerVisible(ui: Refs, on: boolean)
		for _, object in { ui.portrait, ui.nameTag, ui.lineLabel } do
			if object and object.Visible ~= on then
				object.Visible = on
			end
		end
	end

	local function hideDialogue(ui: Refs)
		local dialogue = ui.dialogue
		if dialogue and dialogue.Visible then
			dialogue.Visible = false
		end
		local skip = ui.skipButton
		if skip and skip.Visible then
			skip.Visible = false
		end
		local tap = ui.tapHint
		if tap and tap.Visible then
			tap.Visible = false
		end
	end

	-- A line step: the speaker's face (looped: VOLT's visor band), accent and name, and its Copy line,
	-- typed by stepDialogue (whole at once under Reduced Motion).
	local function showLine(play: Play, step: Content.SceneStep)
		play.lineNo += 1
		local scene = play.scene
		if scene then
			hook(HOOK.StoryLine, scene.id .. LINE_SEPARATOR .. play.lineNo)
		end
		local actors = StoryCast
		if actors then
			actors.speak(step.speaker) -- the speaker's Talk, when StoryCast's rules allow it
		end
		play.lineShownAt = os.clock()
		play.lineTyped = play.rm
		play.typedAt = play.lineShownAt
		local ui = _ui
		if ui == nil or ui.dialogue == nil then
			return
		end
		local cast = ClientState.castRow(step.speaker)
		local accent =
			ClientState.color(if cast and cast.accent ~= "" then cast.accent else Ui.GlassStroke)
		local text = ClientState.copy(step.ref)
		local line = ui.lineLabel
		if line then
			line.Text = text
			line.MaxVisibleGraphemes = if play.rm then -1 else 0
		end
		lineLength = utf8.len(text) or #text
		local name = ui.nameLabel
		if name then
			name.Text = if cast then cast.displayName else ""
		end
		local tag = ui.nameTag
		if tag then
			tag.BackgroundColor3 = accent
		end
		for _, stroke in { ui.dialogueStroke, ui.portraitRing } do
			if stroke then
				stroke.Color = accent
			end
		end
		local face = faceFor(ui, step.speaker, step.arg == Values.LineLooped)
		local previous = faceShown
		if previous and previous ~= face then
			previous.Visible = false
		end
		faceShown = face
		if face then
			face.Visible = true
		end
		setSpeakerVisible(ui, true)
		local dialogue = ui.dialogue :: GuiObject
		dialogue.Visible = true
		Sfx.play(SFX_DIALOGUE)
	end

	-- Every frame: the Dialogue follows the story play on stage (SKIP armed after SkipArmSeconds, the
	-- line typing, the TAP hint's soft pulse once it is typed; no pulse under Reduced Motion).
	local function stepDialogue(ui: Refs, now: number)
		local dialogue = ui.dialogue
		if dialogue == nil then
			return
		end
		local stage = _stage
		if stage == nil or stage.scene == nil or stage.ended then
			hideDialogue(ui)
			return
		end
		local armed = now - stage.startClock >= ShowCfg.SkipArmSeconds
		local skip = ui.skipButton
		if skip and skip.Visible ~= armed then
			skip.Visible = armed
		end
		if armed and not dialogue.Visible then
			setSpeakerVisible(ui, stage.lineNo > 0)
			dialogue.Visible = true
		end
		local line = ui.lineLabel
		if line and stage.lineNo > 0 and not stage.lineTyped then
			local shown = math.floor((now - stage.lineShownAt) * Story.LineCharsPerSecond)
			if shown >= lineLength then
				stage.lineTyped = true
				stage.typedAt = now
				line.MaxVisibleGraphemes = -1
			elseif line.MaxVisibleGraphemes ~= shown then
				line.MaxVisibleGraphemes = shown
			end
		end
		local tap = ui.tapHint
		if tap then
			local wanted = stage.lineNo > 0 and stage.lineTyped
			if tap.Visible ~= wanted then
				tap.Visible = wanted
			end
			if wanted then
				local transparency = 0
				if not stage.rm then
					local wave = (
						1 - math.cos(FULL_TURN * (now - stage.typedAt) / Motion.Float.seconds)
					) / 2
					transparency = Ui.DisabledTransparency * wave
				end
				if tap.TextTransparency ~= transparency then
					tap.TextTransparency = transparency
				end
			end
		end
	end

	-- A tap on a story play: the first finishes the line's typing; the next, once the line has shown
	-- Story.TapAdvanceArmSeconds (a double tap never skips two lines), moves the anchor so the next
	-- line step runs now (after the last line: the end). The steps in between run at once.
	local function storyTap(play: Play)
		local now = os.clock()
		if play.lineNo > 0 and not play.lineTyped then
			play.lineTyped = true
			play.typedAt = now
			local ui = _ui
			local line = if ui then ui.lineLabel else nil
			if line then
				line.MaxVisibleGraphemes = -1
			end
			return
		end
		if play.lineNo > 0 and now - play.lineShownAt < Story.TapAdvanceArmSeconds then
			return
		end
		local t = (ClientState.serverNow() - play.anchor) / play.scale
		local target = play.done
		for _, at in play.lines do
			if at > t + LINE_EPSILON then
				target = at
				break
			end
		end
		if target > t then
			play.anchor -= (target - t) * play.scale
		end
	end

	local function storyShot(play: Play, step: Content.SceneStep)
		if step.ref == "" then
			if play.rm then
				fadeShot(play, nil)
			else
				releaseShot(play, Motion.EaseCam.seconds)
			end
		elseif play.rm then
			fadeShot(play, step.ref) -- Reduced Motion: cross-fades only
		else
			takeShot(
				play,
				step.ref,
				if step.arg == Values.ShotCut then 0 else Motion.EaseCam.seconds
			)
		end
	end

	-- A crowd step: a sticky story mood (or its clear) on every booth ("all") or on yours.
	local function storyCrowd(step: Content.SceneStep)
		local all = step.arg == Values.CrowdAll
		local own = ClientState.boothIndex()
		if not all and own <= 0 then
			return
		end
		CrowdFx.showMood(
			if all then ALL_BOOTHS else own,
			if step.ref ~= "" then step.ref else nil,
			nil,
			true
		)
	end

	-- A wall step: a rival cast row's face on the LED wall (its clip unless instant), or none.
	local function storyWall(step: Content.SceneStep, instant: boolean)
		if step.ref == "" then
			StageFx.storyRival(nil)
			return
		end
		local cast = ClientState.castRow(step.ref)
		if cast == nil or cast.rival <= 0 then
			return
		end
		StageFx.storyRival(cast.rival)
		if not instant and step.arg ~= "" then
			StageFx.rivalPlay(step.arg)
		end
	end

	-- The anthem's NOW PLAYING line on the ticker (it shows once the scene leaves the stage).
	local function anthemCard(play: Play)
		local scene = play.scene
		local chapter = if scene then ClientState.chapterRow(scene.chapter) else nil
		local setlist = if chapter then ClientState.setlistRow(chapter.setlist) else nil
		if setlist then
			enqueue(
				ClientState.copy("AnthemNow", { setlist = setlist.displayName }),
				"ShowGlyphNext",
				"",
				true,
				false,
				""
			)
		end
	end

	local function storyFx(play: Play, step: Content.SceneStep)
		if step.ref == FX_DECK_GLOW then
			local own = ClientState.boothIndex()
			if own > 0 then
				StageFx.deckGlow(own)
			end
		elseif step.ref == FX_ANTHEM_CARD then
			anthemCard(play)
		else
			local cast = StoryCast
			if cast then
				cast.fx(step.ref, step.speaker, step.arg)
			end
		end
	end

	-- One scene step. instant: a play's end state after a skip (actor, crowd and wall steps apply at
	-- once with moves cut; what is only seen or heard is dropped).
	local function runSceneStep(play: Play, step: Content.SceneStep, instant: boolean)
		local kind = step.kind
		if kind == Values.StepActor then
			local cast = StoryCast
			if cast then
				cast.place(step.speaker, step.ref, step.arg, instant)
			end
		elseif kind == Values.StepCrowd then
			storyCrowd(step)
		elseif kind == Values.StepWall then
			storyWall(step, instant)
		elseif instant then
			return
		elseif kind == Values.StepShot then
			storyShot(play, step)
		elseif kind == Values.StepLine then
			showLine(play, step)
		elseif kind == Values.StepDj then
			StageFx.djPlay(step.ref)
		elseif kind == Values.StepFx then
			storyFx(play, step)
		elseif kind == Values.StepSfx then
			Sfx.play(step.ref)
		elseif kind == Values.StepWait then
			endPlay(play, false)
		end
	end

	-- A story play's end state: the steps it did not reach (actor, crowd and wall at once), every
	-- story mood and the wall face cleared, the Dialogue hidden; a client-only play takes its actors.
	local function finishStory(play: Play)
		for index = play.index, #play.steps do
			local sceneStep = play.steps[index].story
			if sceneStep then
				runSceneStep(play, sceneStep, true)
			end
		end
		play.index = #play.steps + 1
		CrowdFx.clearStoryMoods()
		StageFx.storyRival(nil)
		local ui = _ui
		if ui then
			hideDialogue(ui)
		end
		if play.client then
			local cast = StoryCast
			if cast then
				cast.clear()
			end
		end
	end

	-- BUILDERS.StoryScene and BUILDERS.ColdOpen: the scene's steps on its timeline, the end at its
	-- seconds (the wait step), the end state on any early end.
	local function buildStory(play: Play, steps: { Step })
		local scene = play.scene
		if scene == nil then
			return
		end
		for _, sceneStep in scene.steps do
			table.insert(steps, {
				at = sceneStep.at,
				order = #steps,
				run = function()
					runSceneStep(play, sceneStep, false)
				end,
				story = sceneStep,
			})
			if sceneStep.kind == Values.StepLine then
				table.insert(play.lines, sceneStep.at)
			end
		end
		addStep(steps, scene.seconds, function()
			endPlay(play, false)
		end)
		table.insert(play.finish, function()
			finishStory(play)
		end)
		play.done = scene.seconds
	end
	BUILDERS[MOMENT.StoryScene] = buildStory
	BUILDERS[MOMENT.ColdOpen] = buildStory

	-- ChapterCard (Ui_Notify ChapterCleared): ShowCard in the Venue style, the chapter's label and
	-- name over CLEARED in the venue's accent, for the row's longSeconds (StoryClient holds the menu
	-- back meanwhile); RecordFreed adds its record line while it shows.
	BUILDERS[MOMENT.ChapterCard] = function(play: Play, steps: { Step })
		local venue = Content.Venues[play.detail.venue]
		local accent = if venue then ClientState.color(venue.accentHex) else nil
		local seconds = play.row.longSeconds
		addStep(steps, 0, function()
			if
				showCard(
					STYLE.Venue,
					chapterTitle,
					ClientState.copy("CardCleared"),
					"",
					accent,
					play.rm
				)
			then
				Sfx.play(SFX.ShowTitle)
			end
		end)
		addStep(steps, math.max(0, seconds - Motion.Leave.seconds), function()
			hideCard(play.rm)
		end)
		addStep(steps, seconds, function()
			endPlay(play, false)
		end)
		play.done = seconds
	end

	-- RecordFreed: the ChapterCard on screen adds "Record freed: <anthem>".
	local function recordLine(setlistIndex: number?)
		local play = chapterCard
		local ui = _ui
		local setlist = ClientState.rowAt(Content.Setlists, setlistIndex)
		if play == nil or play.ended or ui == nil or setlist == nil then
			return
		end
		if ui.card.Visible and ui.title.Text == chapterTitle then
			ui.detail.Text = ClientState.copy("CardRecord", { setlist = setlist.displayName })
			ui.detail.Visible = true
		end
	end

	-- A story play starts now: the scene as its moment's long version (rm under Reduced Motion).
	local function startStory(request: StoryRequest)
		local scene = ClientState.sceneRow(request.sceneIndex)
		local row = if scene then Content.MomentById[scene.moment] else nil
		if scene == nil or row == nil then
			return
		end
		local version = if ClientState.reducedMotion() then RM else LONG
		local play = newPlay(row.id, version, ClientState.boothIndex(), true, emptyDetail())
		play.scene = scene
		play.sceneIndex = request.sceneIndex
		play.serial = request.serial
		play.ack = request.ack
		play.client = request.client
		play.anchor = ClientState.serverNow()
		play.windowEnd = if request.client then math.huge else ClientState.windowEnd()
		startPlay(play)
	end

	-- A story play plays at once when the stage is free, else as soon as it is (the newest waits).
	local function queueStory(request: StoryRequest)
		if _stage == nil then
			storyWaiting = nil
			startStory(request)
		else
			storyWaiting = request
		end
	end

	-- A waiting story play starts once the stage is free; a server hold that moved on meanwhile drops.
	local function stepStoryWaiting()
		local waiting = storyWaiting
		if waiting == nil or _stage ~= nil then
			return
		end
		storyWaiting = nil
		if not waiting.client then
			local live = ClientState.inScene()
				and ClientState.sceneIndex() == waiting.sceneIndex
				and ClientState.sceneSerial() == waiting.serial
			if not live then
				return
			end
		end
		startStory(waiting)
	end

	-- Server holds other than serial (every one with -1) end with no ack: the server let them go.
	local function endStaleHolds(serial: number)
		for _, play in _plays do
			if
				play.scene ~= nil
				and not play.client
				and not play.ended
				and play.serial ~= serial
			then
				play.ack = false
				endPlay(play, false)
			end
		end
		local waiting = storyWaiting
		if waiting and not waiting.client and waiting.serial ~= serial then
			storyWaiting = nil
		end
	end

	-- ClientState.Scene: the story clock holds a new scene (play it) or idles at the menu.
	local function onScene(sceneIndex: number, serial: number)
		endStaleHolds(serial)
		if sceneIndex <= 0 then
			heldSerial = -1
			local stage = _stage
			local replaying = stage ~= nil and stage.scene ~= nil and stage.client
			local cast = StoryCast
			if cast and not replaying and ClientState.storyActive() == 0 then
				cast.clear() -- the menu: no chapter's actors stay on stage
			end
			return
		end
		if serial == heldSerial then
			return
		end
		heldSerial = serial
		queueStory({ sceneIndex = sceneIndex, serial = serial, ack = true, client = false })
	end

	-- ClientState.SceneRequest: the Cold Open (ack) or a Tour Log replay (no ack), on this client only.
	local function onSceneRequest(sceneIndex: number, serial: number, ack: boolean)
		queueStory({ sceneIndex = sceneIndex, serial = serial, ack = ack, client = true })
	end

	-- Ui_Notify ChapterCleared: the ChapterCard for that chapter (StoryClient holds the menu meanwhile).
	local function chapterCleared(chapterIndex: number)
		local chapter = ClientState.chapterRow(chapterIndex)
		if chapter == nil then
			return
		end
		chapterTitle = ClientState.copy(chapter.label) .. TITLE_SEPARATOR .. chapter.displayName
		local detail = emptyDetail()
		detail.venue = chapter.venue
		local play = newPlay(MOMENT.ChapterCard, LONG, ClientState.boothIndex(), true, detail)
		chapterCard = play
		startPlay(play)
	end

	-- standDown: no story play waits any more.
	local function dropWaiting()
		storyWaiting = nil
	end

	return {
		hideDialogue = hideDialogue,
		stepDialogue = stepDialogue,
		storyTap = storyTap,
		recordLine = recordLine,
		chapterCleared = chapterCleared,
		stepStoryWaiting = stepStoryWaiting,
		endStaleHolds = endStaleHolds,
		onScene = onScene,
		onSceneRequest = onSceneRequest,
		dropWaiting = dropWaiting,
	}
end
local StoryFlow = buildStoryFlow()

-- Versions and windows ------------------------------------------------------------------------------

-- FD1's long conditions (first times), from existing stats only.
local function longWanted(id: string, detail: Detail): boolean
	if id == MOMENT.VenueUnlock then
		return true -- each venue happens once in a lifetime
	elseif id == MOMENT.VoltEntrance then
		return ClientState.bossClears() == 0 and not _voltLongShown
	elseif id == MOMENT.BossVictory then
		return detail.firstWin
	end
	return false
end

-- A cutscene's version for a window of `window` seconds (FD1): long (rm under Reduced Motion) when
-- its long condition holds and the camera may move, else short when it fits, else card. joined: the
-- player joined mid-Gap (no camera).
local function chooseVersion(
	row: Moment,
	candidate: Candidate,
	window: number,
	joined: boolean
): string
	local forced = candidate.version
	if forced ~= AUTO then
		return forced
	end
	local cameraOk = row.camera
		and not joined
		and ClientState.boothIndex() > 0
		and ClientState.panel() == nil
		and ClientState.cameraMode() ~= Modes.Lineup
	if
		row.longSeconds > 0
		and cameraOk
		and longWanted(row.id, candidate.detail)
		and window + ShowCfg.PlanSlackSeconds >= row.longSeconds
	then
		return if ClientState.reducedMotion() then RM else LONG
	end
	if row.shortSeconds > 0 and window >= row.shortSeconds then
		return SHORT
	end
	return CARD
end

-- A cutscene in the Gap: its best version while the stage is free, else its card version.
local function playCutscene(candidate: Candidate, joined: boolean)
	local row = Content.MomentById[candidate.id]
	if row == nil then
		return
	end
	local windowEnd = ClientState.windowEnd()
	local now = ClientState.serverNow()
	local version = if _stage == nil
		then chooseVersion(row, candidate, windowEnd - now, joined)
		else CARD
	if candidate.id == MOMENT.VoltEntrance and RunService:IsStudio() then
		-- buglist #30: every input of the entrance's version, before its first-time flag moves
		local stage = _stage
		local plan = string.format(
			"window=%.2f slack=%.2f long=%.2f camera=%s joined=%s booth=%d panel=%s mode=%s stage=%s clears=%d shown=%s forced=%s version=%s",
			windowEnd - now,
			ShowCfg.PlanSlackSeconds,
			row.longSeconds,
			tostring(row.camera),
			tostring(joined),
			ClientState.boothIndex(),
			tostring(ClientState.panel()),
			ClientState.cameraMode(),
			if stage then lastName(stage) else "none",
			ClientState.bossClears(),
			tostring(_voltLongShown),
			candidate.version,
			version
		)
		hook(HOOK.VoltPlan, plan)
		if _voltPlanGap ~= _gapKey then
			_voltPlanGap = _gapKey
			print("Showtime VoltPlan: " .. plan)
		end
	end
	if candidate.id == MOMENT.VoltEntrance and (version == LONG or version == RM) then
		_voltLongShown = true
	end
	local play = newPlay(candidate.id, version, ClientState.boothIndex(), true, candidate.detail)
	play.anchor = now
	play.windowEnd = windowEnd
	play.replanned = true
	if candidate.id == MOMENT.BossVictory and version ~= CARD then
		_resultDetail = candidate.detail -- a glow unlocked with this win rides on its card
	end
	startPlay(play)
end

local function sortSteps(steps: { Step })
	table.sort(steps, function(a: Step, b: Step): boolean
		if a.at ~= b.at then
			return a.at < b.at
		end
		return a.order < b.order
	end)
end

-- Venue Unlock re-plans once its Gap's clock is known (the swap and the Gap land in one server
-- frame): a window shorter than its timeline plays it time-scaled (Showtime.MinTimeScale and up);
-- below that the camera goes home and the short version plays on from the swap (FD1).
local function replanVenue(play: Play)
	play.replanned = true
	play.windowEnd = ClientState.windowEnd()
	if play.done <= 0 then
		return
	end
	local window = play.windowEnd - play.anchor
	if window >= play.done then
		return
	end
	local scale = window / play.done
	if scale >= ShowCfg.MinTimeScale or play.version == SHORT or play.version == CARD then
		play.scale = math.max(ShowCfg.MinTimeScale, scale)
		return
	end
	releaseShot(play, ShowCfg.SkipReturnSeconds)
	local elapsed = ClientState.serverNow() - play.anchor
	play.version = SHORT
	play.camera = false
	play.scale = 1
	table.clear(play.finish)
	local steps: { Step } = {}
	BUILDERS[MOMENT.VenueUnlock](play, steps)
	sortSteps(steps)
	play.steps = table.freeze(steps)
	play.index = 1
	-- what the long version already did stays done
	while play.steps[play.index] and play.steps[play.index].at <= elapsed and elapsed > 0 do
		play.index += 1
	end
	if window < play.done then
		play.scale = math.max(ShowCfg.MinTimeScale, window / play.done)
	end
	-- Only your own Venue Unlock names itself, and only the stage's version reaches the HUD
	-- flag (another booth's light version has neither).
	if play.own then
		hook(HOOK.Last, play.id .. VERSION_SEPARATOR .. play.version)
	end
	if _stage == play then
		ClientState.setShowtime({ id = play.id, version = play.version, cinematic = true })
	end
end

-- Venue Unlock's windows (FD3.1; S2's SwapBeat) -----------------------------------------------------

local function backdropOf(index: number): Instance?
	local model = ClientState.booth(index)
	return if model then model:FindFirstChild(NAME_BACKDROP) else nil
end

-- A booth's SwapBeat changed: a swap pending at the end of the track on this clock (its old room's
-- copy is prepared now, while it is still lit), or back to -1 (it landed, or was dropped: onRender
-- tells which). Yours always; another booth's only on a full-fx booth.
local function onSwapBeat(index: number)
	local model = ClientState.booth(index)
	local value = if model then ClientState.finite(model:GetAttribute(Attr.SwapBeat)) else nil
	local pending = _pending[index]
	if value == nil or value < 0 then
		if pending and not pending.cleared then
			pending.cleared = true
			pending.clearedClock = os.clock()
		end
		return
	end
	if pending and (pending.opened or (pending.swapBeat == value and not pending.cleared)) then
		return -- under way (a second booking in the same song lands in this one), or known
	end
	if index ~= ClientState.boothIndex() and not fullBooth(index) then
		_pending[index] = nil
		return
	end
	_pending[index] = {
		booth = index,
		swapBeat = value,
		key = ClientState.trackStart(),
		backdrop = backdropOf(index),
		opened = false,
		cleared = false,
		clearedClock = 0,
		movedClock = math.huge,
		play = nil,
	}
	local showFx = fx()
	if showFx then
		showFx.venuePrepare(index)
	end
end

-- The window opens: on the old track's closing beat, or late (the swap came first: a Studio Track
-- call, a booking on the closing beats). Your booth plays its best version that fits the stage;
-- another booth plays the light version (no camera, card or sound).
local function openPending(pending: Pending, late: boolean)
	pending.opened = true
	local index = pending.booth
	local own = index == ClientState.boothIndex()
	if not own and not fullBooth(index) then
		-- no light version here any more (the quality or your booth changed since the booking):
		-- the prepared copy goes, and the booth's next SwapBeat opens a window of its own
		local showFx = fx()
		if showFx then
			showFx.venueFinish(index)
		end
		if _pending[index] == pending then
			_pending[index] = nil
		end
		return
	end
	local detail = emptyDetail()
	detail.style = buildStyle()
	local venue = ClientState.whole(ClientState.boothNum(index, Attr.Venue), 1, #Content.Venues)
	detail.venue = venue or ClientState.venue()
	local rm = ClientState.reducedMotion()
	local version = if rm then RM else LONG
	if own then
		local cameraOk = ClientState.panel() == nil and ClientState.cameraMode() ~= Modes.Lineup
		if _stage ~= nil then
			version = CARD
		elseif not cameraOk then
			version = SHORT
		end
	end
	local play = newPlay(MOMENT.VenueUnlock, version, index, own, detail)
	play.anchor = if late then ClientState.serverNow() else math.huge
	pending.play = play
	startPlay(play)
end

local function stepPending(now: number, serverNow: number)
	for index, pending in _pending do
		local current = backdropOf(index)
		local swapped = current ~= nil and current ~= pending.backdrop
		local onClock = ClientState.hasClock() and ClientState.trackStart() == pending.key
		if not onClock and pending.movedClock == math.huge then
			pending.movedClock = now -- the track ended: the swap is due this frame or the next
		end
		local giveUp = math.min(
			pending.movedClock,
			if pending.cleared then pending.clearedClock else math.huge
		) + ShowCfg.ResultWaitSeconds
		if not pending.opened then
			local due = onClock
				and ClientState.beatNow() >= pending.swapBeat - ShowCfg.ShutterLeadBeats
			if due or swapped then
				openPending(pending, swapped)
			elseif now >= giveUp then
				-- dropped (a leave, the Showcase skin): nothing lands, the prepared copy goes
				local showFx = fx()
				if showFx then
					showFx.venueFinish(index)
				end
				_pending[index] = nil
			end
		end
		local play = pending.play
		if _pending[index] == pending and play then
			if play.ended then
				_pending[index] = nil
			elseif play.anchor == math.huge then
				if swapped then
					play.anchor = serverNow -- the swap: t = 0
				elseif now >= giveUp then
					endPlay(play, false) -- no swap came: the room stands as it was
					_pending[index] = nil
				end
			end
			if
				not play.ended
				and play.anchor < math.huge
				and not play.replanned
				and not onClock
				and not ClientState.playing()
			then
				replanVenue(play)
			end
		end
	end
end

-- The Gap (FD1, FD3.2, FD3.3, FD3.8) ----------------------------------------------------------------

-- Moments whose DJ clips own the Gap (your DJ's wave stays out of their way).
local DJ_MOMENTS: { [string]: boolean } = {
	[MOMENT.VenueUnlock] = true,
	[MOMENT.BossVictory] = true,
	[MOMENT.BossLoss] = true,
}

local function startCount(gap: Gap, wave: boolean)
	local previous = _count
	if previous then
		endPlay(previous, false)
	end
	local detail = emptyDetail()
	detail.bossGap = gap.bossGap
	detail.wave = wave
	local play = newPlay(MOMENT.BetweenSongs, SHORT, ClientState.boothIndex(), true, detail)
	_count = play
	startPlay(play)
end

local function resultCandidate(result: Result): Candidate
	local detail = emptyDetail()
	detail.cheers = result.cheers
	detail.fans = result.fans
	detail.rival = result.rival
	detail.glow = result.glow
	local row = _bossRow
	detail.firstWin = result.won and row ~= nil and row.clearsBefore == 0
	return {
		id = if result.won then MOMENT.BossVictory else MOMENT.BossLoss,
		version = AUTO,
		detail = detail,
	}
end

-- Others' wins (FD1 multiplayer; review round 1 #5): a Booth<i>.BossWins rise in the very frame
-- SetState became "Gap" after a boss row, on a booth whose owner has not changed since that row
-- began, fires its rig and raises its trophy (full-fx booths only; a join is not a win).
local function lightWins()
	local row = _bossRow
	if row == nil then
		return
	end
	local own = ClientState.boothIndex()
	local showFx = fx()
	for index = 1, Stage.BoothCount do
		if index ~= own and _winRise[index] and _winFrame[index] == _gapFrame then
			local owner = ClientState.boothOwner(index)
			if owner > 0 and row.owners[index] == owner and fullBooth(index) then
				StageFx.fireAll(index, 1)
				local holdUntil = ClientState.countInStart()
				if showFx and showFx.trophy(index, ClientState.reducedMotion(), holdUntil) then
					countUp(HOOK.Trophies)
				end
			end
		end
	end
end

-- A new Gap (its clock is the coming track's): Between Songs, then the Gap's cutscenes, best first.
-- joined: this client started in the middle of it (no camera).
local function onGapStart(joined: boolean)
	if not ClientState.hasClock() then
		return
	end
	local key = ClientState.trackStart()
	if key == _gapKey then
		return
	end
	_gapKey = key
	local row = _bossRow
	local gap: Gap = {
		key = key,
		afterBoss = not joined and row ~= nil and row.key == _playingKey,
		bossGap = ClientState.sbool(Attr.BossActive) and ClientState.trackRival() > 0,
		joined = joined,
		awaitResult = false,
		awaitUntil = 0,
		resultDone = false,
	}
	_gap = gap
	if gap.afterBoss then
		lightWins()
	end
	local candidates: { Candidate } = {}
	if gap.bossGap then
		table.insert(
			candidates,
			{ id = MOMENT.VoltEntrance, version = AUTO, detail = emptyDetail() }
		)
	end
	if gap.afterBoss then
		local result = _result
		if result and result.key == _playingKey then
			_result = nil
			gap.resultDone = true
			table.insert(candidates, resultCandidate(result))
		else
			-- the result message is still on its way (or never comes: no boss hits)
			gap.awaitResult = true
			gap.awaitUntil = os.clock() + ShowCfg.ResultWaitSeconds
		end
	end
	local dev = _devCutscene
	if dev then
		_devCutscene = nil
		table.insert(candidates, dev)
	end
	table.sort(candidates, function(a: Candidate, b: Candidate): boolean
		return Content.MomentById[a.id].priority > Content.MomentById[b.id].priority
	end)
	local stage = _stage
	local djBusy = stage ~= nil and DJ_MOMENTS[stage.id] == true
	for _, candidate in candidates do
		if DJ_MOMENTS[candidate.id] then
			djBusy = true
		end
	end
	startCount(gap, not djBusy)
	for _, candidate in candidates do
		playCutscene(candidate, joined)
	end
	local held = _stage
	if held and held.own then
		-- ShowtimeLast names the stage's moment while it plays (Venue Unlock opened before the Gap)
		hook(HOOK.Last, lastName(held) .. VERSION_SEPARATOR .. held.version)
	end
end

local function stepGap(now: number)
	local gap = _gap
	if gap and gap.awaitResult and now >= gap.awaitUntil then
		gap.awaitResult = false
		StageFx.rivalHold(ClientState.serverNow()) -- no result for you: VOLT's panel goes now
	end
end

-- The boss row's closing beats: VOLT's panel is held over the coming Gap, so his reaction plays even
-- when the Gap's attributes reach this client before the result message (StageFx turns the hold
-- into its count-in hold when the result arrives; stepGap lets it go when none does).
local function stepBossHold()
	local row = _bossRow
	if row == nil or row.held or not ClientState.playing() or not ClientState.hasClock() then
		return
	end
	if ClientState.trackStart() ~= row.key or ClientState.beatNow() < row.length then
		return
	end
	row.held = true
	StageFx.rivalHold(
		ClientState.heardTime(row.length - 1 + Balance.Rhythm.ScoreLagBeats)
			+ Balance.Set.AfterBossGapSeconds
	)
end

-- The next track plays: nothing on the stage runs into it (FD1); a boss row is noted (its first-win
-- rule and its owners).
local function onPlaying()
	_playingKey = ClientState.trackStart()
	_gap = nil
	_result = nil -- a result nobody played belongs to a Gap that is over
	_glowSkipped = false
	local count = _count
	if count then
		endPlay(count, false)
	end
	local stage = _stage
	if stage and (stage.scene == nil or (stage.client and ClientState.boothIndex() > 0)) then
		-- a server hold is the story clock's (endStaleHolds); a booth-less Cold Open plays on (no tap
		-- is due); a client play at a booth (a late Cold Open, a replay) never holds a count-in
		endPlay(stage, false)
	end
	if ClientState.isBossTrack() then
		local owners: { [number]: number } = {}
		for index = 1, Stage.BoothCount do
			owners[index] = ClientState.boothOwner(index)
		end
		_bossRow = {
			key = _playingKey,
			clearsBefore = ClientState.bossClears(),
			owners = owners,
			held = false,
			length = ClientState.lengthBeats(),
		}
	else
		_bossRow = nil
	end
end

-- Messages, shouts and taps -------------------------------------------------------------------------

local function onResult(won: boolean, cheers: number, fans: number, rival: number)
	if ClientState.inScene() then
		return -- a story scene carries this boss row's result (its GlowUnlocked toast stays a toast)
	end
	local rivalIndex = if Content.Rivals[rival] then rival else 1
	local result: Result = {
		key = _playingKey,
		won = won,
		cheers = cheers,
		fans = fans,
		rival = rivalIndex,
		glow = "",
	}
	local row = _bossRow
	if won and row and row.clearsBefore == 0 then
		-- the first win's "New glow" line rides on its card (or the ticker): no GlowUnlocked toast
		-- in that Gap
		Notify.skipToast(MESSAGE.GlowUnlocked)
		_glowSkipped = true
	end
	local gap = _gap
	if gap and gap.afterBoss and not gap.resultDone and gap.key == ClientState.trackStart() then
		-- the Gap began first: the result plays now (after the wait too: VOLT's panel may be gone,
		-- the rest of the moment is not)
		gap.awaitResult = false
		gap.resultDone = true
		playCutscene(resultCandidate(result), gap.joined)
	else
		_result = result
	end
end

-- A glow unlocked with a win (Notify fires Message before it routes, so the toast is dropped here
-- in time): the win's card says it instead, or the ticker when the toast is already dropped and no
-- card is left to carry it.
local function onGlow(glowIndex: number?)
	local glow = ClientState.rowAt(Content.Glows, glowIndex)
	if glow == nil then
		return
	end
	local result = _result
	local detail = _resultDetail
	if result and result.won and result.key == _playingKey then
		result.glow = glow.displayName
	elseif detail then
		detail.glow = glow.displayName
	elseif _glowSkipped then
		glowLine(glow.displayName)
		return
	else
		return
	end
	Notify.skipToast(MESSAGE.GlowUnlocked)
end

local function onMessage(id: string, a: number?, b: number?, c: number?, _text: string)
	if id == MESSAGE.GearLanded then
		local row = ClientState.rowAt(Content.Gear, a)
		local booth = ClientState.boothIndex()
		if row and booth > 0 then
			local detail = emptyDetail()
			detail.gearId = row.id
			startPlay(newPlay(MOMENT.GearUnbox, LONG, booth, true, detail))
		end
	elseif id == MESSAGE.VenueBooked then
		local row = ClientState.rowAt(Content.Venues, a)
		if row then
			local head = titleParts(row.showTitle)
			local own = ClientState.ownBooth()
			local swapBeat = if own
				then ClientState.finite(own:GetAttribute(Attr.SwapBeat))
				else nil
			local key = if swapBeat and swapBeat >= 0 then "ShowVenueSoon" else "ShowVenueOpen"
			enqueue(ClientState.copy(key, { venue = head }), "ShowGlyphVenue", "", true, false, "")
		end
	elseif id == MESSAGE.BossCleared then
		onResult(true, a or 0, b or 0, c or 0)
	elseif id == MESSAGE.BossLost then
		onResult(false, 0, 0, a or 0)
	elseif id == MESSAGE.GlowUnlocked then
		onGlow(a)
	elseif id == MESSAGE.ChapterCleared then
		StoryFlow.chapterCleared(a or 0)
	elseif id == MESSAGE.RecordFreed then
		StoryFlow.recordLine(a)
	end
end

-- Notify's shouts while Showtime runs (decision #10): the ticker, except your own booking's, which
-- its "opens after this song" line already says.
local function onShout(text: string, messageId: string)
	if messageId == MESSAGE.ShoutVenue then
		local index = Content.MessageIndex[MESSAGE.ShoutVenue]
		local message = if index then Content.Messages[index] else nil
		local mine = if message
			then ClientState.fill(message.text, {
				name = Players.LocalPlayer.DisplayName,
				venue = ClientState.venueRow().displayName,
			})
			else nil
		if mine == text then
			return
		end
	end
	enqueue(text, "ShowGlyphFans", "", false, false, "")
end

-- A tap while the stage offers TAP TO SKIP skips its cutscene (the tap itself counts as usual); on
-- a story play it types or advances its lines instead.
local function onTap()
	local stage = _stage
	if stage and stage.scene ~= nil and not stage.ended then
		StoryFlow.storyTap(stage)
	elseif stage and skipOffered(stage, os.clock()) then
		endPlay(stage, true)
	end
end

-- Dialogue.SkipButton: the story play on stage ends at its end state (armed SkipArmSeconds in).
local function onSkipButton()
	local stage = _stage
	if stage and stage.scene ~= nil and not stage.ended then
		if os.clock() - stage.startClock >= ShowCfg.SkipArmSeconds then
			Sfx.play(SFX_SCENE_SKIP)
			endPlay(stage, true)
		end
	end
end

-- Flourish triggers -----------------------------------------------------------------------------------

-- In The Zone (FD3.6): your combo at the top tier. Showtime is setZone's only caller.
local function evaluateZone(moment: boolean)
	local on = ClientState.boothIndex() > 0 and ClientState.combo() >= ZONE_COMBO
	if on ~= ClientState.zone() then
		ClientState.setZone(on)
		if on then
			StageFx.djLoop(CLIP.HeadBang)
			if moment then
				local version = if _bestBefore < ZONE_COMBO then LONG else SHORT
				startPlay(
					newPlay(
						MOMENT.InTheZone,
						version,
						ClientState.boothIndex(),
						true,
						emptyDetail()
					)
				)
			end
		else
			StageFx.djLoop(nil)
		end
	end
	hook(HOOK.Zone, ClientState.zone())
end

-- The baselines (FD3.7: the first read after the profile loaded counts as no crossing).
local function takeBaselines(): boolean
	if not ClientState.loaded() or Players.LocalPlayer:GetAttribute(Attr.Fans) == nil then
		return false
	end
	_fansSeen = ClientState.fans()
	local levels: { [string]: number } = {}
	for _, row in Content.Gear do
		levels[row.id] = ClientState.gearLevel(row.id)
	end
	_levelsSeen = levels
	return true
end

-- Fan Milestones (FD3.7): your lifetime Fans crossing a Content.FanMilestones row live.
local function onEconomy()
	local previous = _fansSeen
	if previous == nil then
		takeBaselines()
		return
	end
	local fans = ClientState.fans()
	_fansSeen = fans
	if fans <= previous then
		return
	end
	local crossed: FanMilestone? = nil
	for _, row in Content.FanMilestones do
		if previous < row.fans and fans >= row.fans then
			crossed = row -- the highest crossed row speaks for all of them
		end
	end
	local booth = ClientState.boothIndex()
	if crossed and booth > 0 then
		local detail = emptyDetail()
		detail.milestone = crossed
		startPlay(newPlay(MOMENT.FanMilestone, LONG, booth, true, detail))
	end
end

local function tierUp(row: Content.Gear, level: number, maxed: boolean, highestBefore: number)
	local booth = ClientState.boothIndex()
	if booth <= 0 then
		return
	end
	local first = highestBefore < FIRST_TIER_UP_LEVEL and not _tierLongShown
	if first then
		_tierLongShown = true
	end
	local detail = emptyDetail()
	detail.gearId = row.id
	detail.level = level
	detail.maxed = maxed
	startPlay(newPlay(MOMENT.TierUp, if first then LONG else SHORT, booth, true, detail))
end

-- Tier-Ups (FD3.5): your Gear_<id> level raising its tier (RhythmMath.levelTier), or reaching the
-- last venue's cap. StageFx blooms the ring on every booth; here: the sound, the point, the line.
local function onGear()
	local seen = _levelsSeen
	if seen == nil then
		takeBaselines()
		return
	end
	local highest = 0
	for _, level in seen do
		highest = math.max(highest, level)
	end
	for _, row in Content.Gear do
		local level = ClientState.gearLevel(row.id)
		local before = seen[row.id] or 0
		seen[row.id] = level
		if before >= 1 and level > before then
			local raised = RhythmMath.levelTier(level) > RhythmMath.levelTier(before)
			local maxed = level >= MAX_LEVEL and before < MAX_LEVEL
			if raised or maxed then
				tierUp(row, level, maxed, highest)
			end
		end
	end
end

local function onBossWins(index: number)
	local model = ClientState.booth(index)
	local value = if model then ClientState.finite(model:GetAttribute(Attr.BossWins)) or 0 else 0
	local seen = _winsSeen[index]
	_winsSeen[index] = value
	_winRise[index] = seen ~= nil and value > seen
	_winFrame[index] = _frame
end

local function onBoothAttribute(index: number, name: string)
	if name == Attr.SwapBeat then
		onSwapBeat(index)
	elseif name == Attr.BossWins then
		onBossWins(index)
	elseif name == Attr.OwnerUserId then
		-- another owner: the light versions on that booth end (ShowFx clears its pieces too)
		for _, play in _plays do
			if not play.own and play.booth == index and not play.ended then
				endPlay(play, false)
			end
		end
		_winsSeen[index] = nil
	end
end

-- Your booth changed: your moments on the old one end at once.
local function onOwnBooth(index: number)
	for _, play in _plays do
		if play.own and play.booth > 0 and play.booth ~= index and not play.ended then
			endPlay(play, false)
		end
	end
	evaluateZone(false)
end

-- DevHooks Showtime (Studio only) --------------------------------------------------------------------

-- The highest-index piece you own (a dev Gear Unbox shows it), else the first piece.
local function sampleGear(): (Content.Gear, number)
	local best: Content.Gear = Content.Gear[1]
	local bestLevel = 0
	for _, row in Content.Gear do
		local level = ClientState.gearLevel(row.id)
		if level > 0 and level >= bestLevel then
			best, bestLevel = row, level
		end
	end
	return best, bestLevel
end

local function devDetail(id: string): Detail
	local detail = emptyDetail()
	if id == MOMENT.GearUnbox then
		detail.gearId = sampleGear().id
	elseif id == MOMENT.TierUp then
		local row, level = sampleGear()
		detail.gearId = row.id
		detail.level = math.max(level, FIRST_TIER_UP_LEVEL)
		detail.maxed = detail.level >= MAX_LEVEL
	elseif id == MOMENT.FanMilestone then
		local reached: FanMilestone = Content.FanMilestones[1]
		for _, row in Content.FanMilestones do
			if ClientState.fans() >= row.fans then
				reached = row
			end
		end
		detail.milestone = reached
	elseif id == MOMENT.VenueUnlock then
		detail.replay = true
		detail.style = buildStyle()
		detail.venue = ClientState.venue()
	elseif id == MOMENT.BossVictory or id == MOMENT.BossLoss then
		detail.rival = 1
		detail.firstWin = ClientState.bossClears() == 1
	end
	return detail
end

-- Player DevShowtime "<id>|<version>|<n>" (Main's DevHooks; read only in Studio): a cutscene plays in
-- the next Gap (the server asked for a long one), anything else at once. A fourth field "Print" or
-- "Shutter" on a VenueUnlock request replays that build style (decision 1: both paths are tested).
local function onDev()
	if not RunService:IsStudio() then
		return
	end
	local value = ClientState.pstring(Attr.DevShowtime)
	if value == "" or value == _devCount then
		return
	end
	_devCount = value
	local fields = string.split(value, DEV_SEPARATOR)
	local id = fields[1] or ""
	local version = fields[2] or AUTO
	local row = Content.MomentById[id]
	local known = version == AUTO
		or version == LONG
		or version == SHORT
		or version == RM
		or version == CARD
	if row == nil or not known then
		return
	end
	local detail = devDetail(id)
	local style = fields[4]
	if
		id == MOMENT.VenueUnlock
		and (style == Values.VenueBuildPrint or style == Values.VenueBuildShutter)
	then
		detail.style = style
	end
	if row.kind == Values.MomentCutscene then
		_devCutscene = { id = id, version = version, detail = detail }
		return
	end
	if id == MOMENT.BetweenSongs then
		local gap = _gap
		startCount(gap or {
			key = ClientState.trackStart(),
			afterBoss = false,
			bossGap = false,
			joined = false,
			awaitResult = false,
			awaitUntil = 0,
			resultDone = false,
		}, true)
		return
	end
	local chosen = version
	if chosen == AUTO then
		chosen = if id == MOMENT.InTheZone
			then (if _bestBefore < ZONE_COMBO then LONG else SHORT)
			else LONG
	end
	startPlay(newPlay(id, chosen, ClientState.boothIndex(), true, detail))
end

-- Per frame -----------------------------------------------------------------------------------------

local function stepPlays(serverNow: number)
	for index = 1, #_plays do
		local play = _plays[index]
		if play and not play.ended then
			walkPlay(play, serverNow)
		end
	end
	for index = #_plays, 1, -1 do
		if _plays[index].ended then
			table.remove(_plays, index)
		end
	end
end

-- The screen goes back to the taps whatever happened: a cutscene still up once a beat must be
-- tapped (ClientState.tapDue) or past its window ends, and a cinematic flag or letterbox nobody
-- holds is cleared (review round 2: a stale flag would hide the HUD again on a later song's
-- closing beats). A client-only story play's window is ClientState.windowEnd() as it moves (never
-- without a booth; the coming count-in with one).
local function stepSafety(serverNow: number)
	local stage = _stage
	if stage then
		if stage.ended then
			leaveStage(stage)
		elseif ClientState.tapDue() then
			endPlay(stage, false)
		elseif not ClientState.playing() then
			local limit = if stage.client then ClientState.windowEnd() else stage.windowEnd
			if serverNow >= limit then
				endPlay(stage, false)
			end
		end
		return
	end
	if ClientState.showtime() ~= nil then
		ClientState.setShowtime(nil)
	end
	if _box.to ~= 0 then
		setLetterbox(false, _box.rm)
	end
end

local function stepHooks()
	hook(HOOK.DjLoop, StageFx.djLoopPlaying() or "")
end

-- Lifecycle ------------------------------------------------------------------------------------------

-- A handler that acts only while DropClient has marked Showtime ready, which it does once this
-- module's start returned: after a failed start DropClient skips Showtime and every fallback
-- plays, and these handlers stay silent instead of taking the HUD or a venue build beside them.
local function whenReady(handler: (...any) -> ()): (...any) -> ()
	return function(...: any)
		if ClientState.showtimeReady() then
			handler(...)
		end
	end
end

-- A start that failed leaves nothing behind: the plays it began (a HUD fade, a light hold), the
-- venue builds it prepared and the zone with its DJ loop are undone before DropClient skips it.
local function standDown()
	for _, play in table.clone(_plays) do
		pcall(endPlay, play, false)
	end
	table.clear(_plays)
	_stage = nil
	_count = nil
	StoryFlow.dropWaiting()
	pcall(CrowdFx.clearStoryMoods)
	pcall(StageFx.storyRival, nil)
	local cast = StoryCast
	if cast then
		pcall(cast.clear)
	end
	local showFx = fx()
	if showFx then
		for index in _pending do
			pcall(showFx.venueFinish, index)
		end
	end
	table.clear(_pending)
	pcall(ClientState.setShowtime, nil)
	if ClientState.zone() then
		pcall(ClientState.setZone, false)
		pcall(StageFx.djLoop, nil)
	end
end

function Showtime.init(context: ClientState.Context)
	local gui = context.showGui
	if gui == nil then
		error("Showtime: PlayerGui.ShowGui is missing")
	end
	local letterbox = ClientState.need(gui, "Letterbox", "GuiObject")
	local topBar = ClientState.need(letterbox, "TopBar", "GuiObject")
	local bottomBar = ClientState.need(letterbox, "BottomBar", "GuiObject")
	local card = ClientState.need(gui, "ShowCard", "GuiObject")
	local title = ClientState.need(card, "Title", "TextLabel")
	local vs = ClientState.need(gui, "VsCard", "GuiObject")
	local youFace = ClientState.need(vs, "YouFace", "ImageLabel")
	local ticker = ClientState.need(gui, "Ticker", "GuiObject")
	local icon = ClientState.need(ticker, "Icon", "ViewportFrame")
	-- the story's Dialogue (run S6; optional: without it a story play runs without its lines)
	local find = ClientState.find
	local dialogue: GuiObject? = find(gui, "Dialogue", "GuiObject")
	local portrait: GuiObject? = find(dialogue, "Portrait", "GuiObject")
	local nameTag: GuiObject? = find(dialogue, "NameTag", "GuiObject")
	local ui: Refs = {
		gui = gui,
		letterbox = letterbox,
		topBar = topBar,
		bottomBar = bottomBar,
		barHeight = topBar.Size.Y.Scale,
		skipHint = ClientState.need(bottomBar, "SkipHint", "GuiObject"),
		card = card,
		cardStroke = ClientState.find(card, "Stroke", "UIStroke"),
		cardScale = ClientState.find(card, "PopScale", "UIScale"),
		cardLimit = ClientState.find(card, "SizeLimit", "UISizeConstraint"),
		title = title,
		titleGlow = ClientState.find(title, "Glow", "UIStroke"),
		accentBar = ClientState.find(card, "AccentBar", "GuiObject"),
		subtitle = ClientState.need(card, "Subtitle", "TextLabel"),
		detail = ClientState.need(card, "Detail", "TextLabel"),
		vs = vs,
		vsScale = ClientState.find(vs, "PopScale", "UIScale"),
		youFace = youFace,
		youRing = ClientState.find(youFace, "Ring", "UIStroke"),
		youLabel = ClientState.find(vs, "YouLabel", "TextLabel"),
		vsLabel = ClientState.find(vs, "VsLabel", "TextLabel"),
		rivalLabel = ClientState.find(vs, "RivalLabel", "TextLabel"),
		rivalFace = ClientState.need(vs, "RivalFace", "GuiObject"),
		ticker = ticker,
		tickerStroke = ClientState.find(ticker, "Stroke", "UIStroke"),
		icon = icon,
		iconStroke = ClientState.find(icon, "Stroke", "UIStroke"),
		sweep = ClientState.find(icon, "Sweep", "GuiObject"),
		glyph = ClientState.need(ticker, "Glyph", "TextLabel"),
		tickerLabel = ClientState.need(ticker, "TickerLabel", "TextLabel"),
		dialogue = dialogue,
		dialogueStroke = find(dialogue, "Stroke", "UIStroke"),
		portrait = portrait,
		portraitRing = find(portrait, "Ring", "UIStroke"),
		portraitGrid = find(portrait, "Grid", "GuiObject"),
		nameTag = nameTag,
		nameLabel = find(nameTag, "NameLabel", "TextLabel"),
		lineLabel = find(dialogue, "LineLabel", "TextLabel"),
		tapHint = find(dialogue, "TapHint", "TextLabel"),
		skipButton = find(dialogue, "SkipButton", "GuiButton"),
	}
	local styles = card:FindFirstChild("Styles")
	-- an array: a for-in over STYLE's named fields is "Cannot iterate over a table without
	-- indexer" to Luau's strict checker
	for _, name in { STYLE.Venue, STYLE.Result, STYLE.Loss } do
		local config = if styles then styles:FindFirstChild(name) else nil
		if config then
			_styles[name] = readStyle(config, ui)
		end
	end
	_ticker.slideFromY = numberAttr(ticker, ATTR_SLIDE, 0)
	_skipArm = numberAttr(ui.skipHint, ATTR_SKIP_AFTER, ShowCfg.SkipArmSeconds)
	_icon.size = icon.Size
	local sweep = ui.sweep
	if sweep then
		_ticker.sweepRest = sweep.Position
	end
	for _, object in { letterbox, card, vs, ticker } do
		object.Visible = false
	end
	StoryFlow.hideDialogue(ui)
	_ui = ui
	hook(HOOK.State, STATE_IDLE)
	hook(HOOK.StoryScene, "")
	task.spawn(fetchHeadshot, context.player.UserId)

	-- Every handler acts only once DropClient has marked Showtime ready (whenReady): a Showtime
	-- whose start failed stays silent while every fallback plays (review round 3 #2).
	ClientState.SetState:Connect(whenReady(function(state: string)
		if state ~= Values.SetScene then
			StoryFlow.endStaleHolds(-1) -- the story clock let its hold go (a timeout or a release)
		else
			-- the scene after a boss row carries its result (R_Boss, or the scene that replaces it)
			_result = nil
			_bossRow = nil
		end
		if state == Values.SetGap then
			onGapStart(false)
		elseif state == Values.SetPlaying then
			onPlaying()
		end
	end))
	ClientState.Scene:Connect(whenReady(StoryFlow.onScene))
	ClientState.SceneRequest:Connect(whenReady(StoryFlow.onSceneRequest))
	local skipButton = ui.skipButton
	if skipButton then
		skipButton.Activated:Connect(whenReady(onSkipButton))
	end
	ClientState.Track:Connect(whenReady(function()
		if not ClientState.playing() then
			onGapStart(false) -- a new clock in a Gap (a Studio Track call keeps SetState "Gap")
		end
	end))
	ReplicatedStorage:GetAttributeChangedSignal(Attr.SetState):Connect(function()
		if ClientState.sstring(Attr.SetState) == Values.SetGap then
			_gapFrame = _frame
		end
	end)
	ClientState.Message:Connect(whenReady(onMessage))
	ClientState.Shout:Connect(whenReady(onShout))
	ClientState.Prediction:Connect(whenReady(function(_prediction: ClientState.Prediction)
		onTap()
	end))
	ClientState.BoothAttribute:Connect(whenReady(onBoothAttribute))
	ClientState.OwnBooth:Connect(whenReady(onOwnBooth))
	ClientState.on(Section.Data, function()
		if ClientState.showtimeReady() and _fansSeen == nil then
			takeBaselines()
		end
	end)
	ClientState.on(Section.Economy, whenReady(onEconomy))
	ClientState.on(Section.Gear, whenReady(onGear))
	ClientState.on(Section.Rhythm, function()
		if ClientState.showtimeReady() then
			evaluateZone(true)
		end
	end)
	ClientState.on(Section.Stats, function()
		-- after Rhythm in the same flush: the zone judged its entry against the best combo before
		if ClientState.showtimeReady() then
			_bestBefore = ClientState.pnum(Attr.BestCombo)
		end
	end)
	if RunService:IsStudio() then
		Players.LocalPlayer:GetAttributeChangedSignal(Attr.DevShowtime):Connect(whenReady(onDev))
	end
	-- DropClient marks Showtime ready once its start returns (review round 2 #1): nothing here does.
end

local function startNow()
	takeBaselines()
	_bestBefore = ClientState.pnum(Attr.BestCombo)
	for index = 1, Stage.BoothCount do
		local model = ClientState.booth(index)
		if model then
			_winsSeen[index] = ClientState.finite(model:GetAttribute(Attr.BossWins)) or 0
		end
		onSwapBeat(index) -- a swap booked before this client started
	end
	if ClientState.hasClock() then
		if ClientState.playing() then
			onPlaying()
		else
			onGapStart(true) -- joined mid-Gap: its moments play without the camera
		end
	end
	evaluateZone(false)
end

-- A start that throws stands down first (standDown), then fails, so DropClient skips Showtime.
function Showtime.start()
	local ok, err = pcall(startNow)
	if not ok then
		standDown()
		error(err, 0)
	end
end

-- Every frame (after the presenters, before Notify): the swap windows, the Gap's waits, every
-- moment's timeline, the stage's safety, the letterbox, the skip hint, the ticker and the hooks.
-- Each part is guarded on its own, so one failing part never leaves a moment holding the screen.
function Showtime.onRender(_dt: number)
	_frame += 1
	local ui = _ui
	if ui == nil then
		return
	end
	local now = os.clock()
	local serverNow = ClientState.serverNow()
	local ok, err = pcall(stepPending, now, serverNow)
	if not ok then
		warnOnce("pending", "Showtime: the venue windows failed: " .. tostring(err))
	end
	ok, err = pcall(stepGap, now)
	if not ok then
		warnOnce("gap", "Showtime: the Gap step failed: " .. tostring(err))
	end
	ok, err = pcall(stepBossHold)
	if not ok then
		warnOnce("boss", "Showtime: the boss hold failed: " .. tostring(err))
	end
	ok, err = pcall(StoryFlow.stepStoryWaiting)
	if not ok then
		warnOnce("story", "Showtime: a waiting story play failed: " .. tostring(err))
	end
	ok, err = pcall(stepPlays, serverNow)
	if not ok then
		warnOnce("plays", "Showtime: a timeline failed: " .. tostring(err))
	end
	ok, err = pcall(stepSafety, serverNow)
	if not ok then
		warnOnce("safety", "Showtime: the safety step failed: " .. tostring(err))
		pcall(ClientState.setShowtime, nil)
	end
	ok, err = pcall(stepLetterbox, ui, now)
	if not ok then
		warnOnce("letterbox", "Showtime: the letterbox failed: " .. tostring(err))
	end
	ok, err = pcall(stepSkipHint, ui, now)
	if not ok then
		warnOnce("skip", "Showtime: the skip hint failed: " .. tostring(err))
	end
	ok, err = pcall(StoryFlow.stepDialogue, ui, now)
	if not ok then
		warnOnce("dialogue", "Showtime: the dialogue failed: " .. tostring(err))
	end
	ok, err = pcall(stepCards, ui, now)
	if not ok then
		warnOnce("cards", "Showtime: the cards failed: " .. tostring(err))
	end
	ok, err = pcall(stepTicker, ui, now)
	if not ok then
		warnOnce("ticker", "Showtime: the ticker failed: " .. tostring(err))
	end
	ok, err = pcall(stepHooks)
	if not ok then
		warnOnce("hooks", "Showtime: the hooks failed: " .. tostring(err))
	end
end

return Showtime
