--!strict
-- FairPlay: game mode and the fair's shared round controller (architecture-v2-drop5 A3, Scripts
-- Detail "Client.FairPlay"; rebase 185 A3; experience handoff 228b sections 1, 2 and 8; report
-- 231a). It decides nothing the server owns: the server takes a start, judges every stroke and
-- records every result; this module asks, shows and gets out of the way.
-- - Games register (FairPlay.register; step 3b's Regatta and GuessStand). A "Round" game's round
--   is the server's (Fair_Start, Fair_Input and Fair_Leave, the three literal FireServer sites
--   below, reached through ReplicatedStorage.Remotes without waiting: while Main has not made them,
--   a Round game is not offered and nothing is sent). A "Local" game (the Guess) has no server
--   round, so its module ends the mode (FairPlay.finish). An unregistered or disabled game is never
--   offered.
-- - The offers (ActionBubble mode Game, rank Bubble.OfferRank.Game): the nearest GameStart mark of
--   a registered, enabled game within Ui.PromptDistanceStuds, while the fair is open, not paused
--   and no round runs (rebase 185: no offer that cannot start; the sign says why). The view is the
--   game's picture, its button word, one line (the game's own, else today's punch or best) and the
--   glow while today's punch is open. The mark's StartPrompt is E's (ButtonX on a gamepad).
--   Drop 5.1 (world-builder 241 #2, the Game Master's ruling): the bubble stands OFFER_LIFT_STUDS
--   over the floor under the mark (a ray down from it, found once), not over the mark, so a mark
--   raised to keep its prompt on screen does not lift the bubble over the player's head.
-- - The mode (A3): a start the server takes (FairRound turns to the game with a new FairRoundId
--   within Fair.StartWaitSeconds), or a Local game's tap, begins the moment "FairRound" (the moment
--   lock: no gift, notice or greeting starts), then Hud.stepAside (the chip, the marker and the
--   event chip; the purse stays), the controls off (the thumbstick and jump hide), GameStart, and
--   the camera's ease to the game's camera (its own, else the mark's GameCamera) over
--   Motion.EaseCamSeconds. Fair.PanelInSeconds in, GameGui.Panel settles in with the game's layout
--   (its Panel* attributes, handoff 2.1) and the big button and Leave pop in. The end (Done, Leave,
--   the result's timeout, a respawn, the fair closing, or a round the server ended with no result
--   for Fair.ResultGraceSeconds): the pieces leave, the character is released, the camera eases
--   back, then the controls, Hud.stepBack and the moment's end, in that order, so stepAside and
--   stepBack have one owner at a time.
-- - The big button (handoff 2.4): the game's phase (FairPlay.setPhase) words it: "Ready" dimmed
--   while gathering, the countdown's 3, 2, 1 (each a bump and WeighTick), "Paddle!" for
--   Fair.GoWordsSeconds from GO, then "Paddle". A press while Playing sends one Stroke (never faster
--   than RemoteCooldowns.Fair_Input, the server's own gap) and restarts the ring, which closes from
--   its FromScale to its ToScale over Regatta.RingSeconds and is green from RushedBelowSeconds to
--   GoodUpToSeconds after the last stroke (every stroke the server takes restarts its judge's gap);
--   a splash (FairRules.strokeQuality) shows SplashColor for Fair.SplashFlashSeconds. Keys: Space or
--   a click, ButtonA (ContextActionService at high priority, so Space never jumps); Leave: Backspace
--   or ButtonB, never Escape.
-- - The character (A3): while the game's pose() gives a CFrame, the HumanoidRootPart is pinned there
--   each frame (Sit, no velocity); once it gives nil (the Regatta: when RaceState leaves Done, the
--   Game Master's step-2b note 5) or the mode ends, the character is released onto the game's exit()
--   floor point (stood up by its hip height), else where it is.
-- - The result (row 34 FairResult, with rows 33 and 31 for the same game): the card shows
--   Fair.ResultAfterSeconds after the row (the finish moment first): the mark counts up
--   (Motion.CountMinSeconds to CountMaxSeconds, WeighTick at most every Fair.ResultTickSeconds), the
--   best line, the place, a new pennant drops in and its stars pop (PennantFlap, then PennantBell),
--   then the punch line (PunchClack). A DNF reads "Out of time". The DNF of a round this player left
--   with x is ignored (note 6). Again asks for the next round once the game can start one; Done
--   ends the mode; Fair.ResultTimeoutSeconds with neither ends it too.
-- - In Studio only, Workspace.ClientFx.Games.FairTest (a BindableEvent) takes Fire("tap"),
--   Fire("leave"), Fire("again"), Fire("done"), Fire("start"), and Drop 5.1's Fire("down"),
--   Fire("up") (the pedal held and let go) and Fire("slider", n) (the slider at notch n), which
--   call the same functions the buttons, the slider and the bubble call.
-- Drop 5.1 wave 3 (report 239 sections 4.3 and 4.4; report 239b; review 244; experience handoff
-- 243b sections 2.3-2.7): a game's control is "Tap" (the regatta's strokes, as above), "Hold" or
-- "Slider", and its offer's ActionBubble mode its own (the kite's "Kite", whose LookButton press
-- goes to the game's extra, then the bubble renders again).
-- - Hold (the Tractor Pull's pedal): the BigButton held by a touch or the mouse (released wherever
--   that touch or click ends), Space or ButtonA (ContextActionService, Begin and End), or a click
--   in the world; the button dips to Fair.PressScale while held. The game hears held().
-- - Slider (Kite Hill): GameGui.Slider replaces the BigButton (its Cue carries the countdown and
--   the GO word, then leaves); the Thumb or a tap on the Track drags the notch, W/S or Up/Down step
--   it every Kite.SliderStepSeconds, the right stick past Kite.StickDeadzone too. The game hears
--   notch(). Neither control takes E or ButtonX (ActionBubble's #75 keys).
-- - The Pedal and Slider states go to the server through the one literal Fair_Input site with the
--   strokes: at least Fair.InputGapSeconds apart, the latest state winning, the state repeated
--   every Fair.InputRepeatSeconds while Playing (a state lost to the server's limiter comes back);
--   the game hears each send's server time (sent()), which the pull's dial carries its needle from.
-- - Fair_Start's option is the game's option() (the kite's look), else 0. The BigButton's face
--   takes the game's colour and its Ring shows for Tap games only.
-- - Review 234b #10 and 238: the result card holds until Done, Again or Fair.ResultTimeoutSeconds,
--   and the rider stays on the seat its game still poses (the pull's copy and the regatta's boat
--   stay drawn while it shows); once the game poses nothing the rider is released onto its exit
--   (review 248 #2: a lane another round took back leaves no seat to hold). Again releases the
--   rider onto the game's exit first and asks for the next round only
--   Fair.AgainAfterReleaseSeconds plus the round trip later (review 244: the server's reach check
--   reads its own copy of the root), and pins nothing more until that round begins.
-- - 243 #3: Leave pops with its PopScale, else its PressScale (ButtonFeel's), the one UIScale the
--   engine applies.
-- - No game is offered while PropLife's trailer ride (S3) holds the player: its PropSeated hook on
--   Workspace.ClientFx.Games reads "Ride" (the ride pins the character, as a round would).
-- Hooks: GameId and RoundPhase on GameGui, ResultKind on GameGui.Result. GameGui shows only while
-- ReplicatedStorage FairOpen is true, so a build published before the live switch shows and sends
-- nothing.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local ActionBubble = require(script.Parent.ActionBubble)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Sfx = require(script.Parent.Sfx)

type Offer = ActionBubble.Offer
type OfferView = ActionBubble.OfferView
type FairGame = Content.FairGame

-- A round the mode shows: the server's (kind "Round": roundId is its FairRoundId) or a Local
-- game's (roundId 0).
export type Round = { gameId: string, gameIndex: number, roundId: number, kind: string }

-- The big button's words for a game, Content.Copy keys (defaults BigReady, RaceGo and BigPaddle).
export type Words = { ready: string?, go: string?, play: string? }

-- What a game module gives FairPlay (FairPlay.register). Every function is optional, runs in a
-- pcall (its first error is reported, the round goes on) and must not yield.
export type Handlers = {
	kind: string, -- "Round" (the server's round) or "Local" (no server round: FairPlay.finish ends it)
	button: string?, -- the GameButton's word, a Copy key (ButtonRace, ButtonGuess); else ButtonPlay
	words: Words?, -- the big button's words (a Slider game's: its Cue's)
	layout: string?, -- its GameGui.Panel subframe (default: the id capitalised, "Regatta", "Guess")
	control: string?, -- Drop 5.1: "Tap" (default), "Hold" (the pull's pedal) or "Slider" (the kite)
	mode: string?, -- Drop 5.1: its offer's ActionBubble mode (default "Game")
	option: (() -> number)?, -- Drop 5.1: Fair_Start's option now (default 0; the kite's look)
	held: ((down: boolean) -> ())?, -- Drop 5.1: the Hold control went down (true) or up
	notch: ((notch: number) -> ())?, -- Drop 5.1: the Slider moved to a notch, 0..Kite.Notches
	sent: ((value: number, at: number) -> ())?, -- Drop 5.1: a Pedal or Slider send, server time
	extra: ((button: string) -> ())?, -- Drop 5.1: a press on another of the offer's buttons
	lookPicture: (() -> string?)?, -- Drop 5.1: the LookButton's picture now (nil: no LookButton)
	offerable: (() -> boolean)?, -- false: no offer now (default true)
	canStart: (() -> boolean)?, -- false: a tap wiggles the button and nothing is sent (default true)
	line: (() -> string?)?, -- the bubble's line now; nil: FairPlay's (today's punch or best)
	begin: ((round: Round) -> ())?, -- the round began (the mode shows, or Again's next round)
	finish: ((round: Round) -> ())?, -- the mode ends (Done, Leave, the timeout, a respawn, closing)
	stroke: ((kind: string, dt: number?) -> ())?, -- a sent Stroke: its kind (strokeQuality) and gap
	pose: (() -> CFrame?)?, -- the HumanoidRootPart's pinned CFrame now; nil releases the pin
	exit: (() -> CFrame?)?, -- the floor point a released character stands on (nil: where it is)
	camera: (() -> CFrame?)?, -- the camera now; nil: the GameStart mark's GameCamera
	boats: (() -> number)?, -- the result card's "{place} of {boats}"; nil shows the place alone
	result: ((mark: number, newBest: boolean, place: number) -> ())?, -- row 34 for its round
}

-- A Local game's result card (GuessStand's "Guessed"): its words, shown at once; another call
-- while that card shows only rewrites its words.
export type ResultSpec = { kind: string, mark: string, best: string?, again: boolean? }

type Mark = Attachment | BasePart

type Game = {
	id: string,
	index: number,
	row: FairGame,
	handlers: Handlers,
	layout: string,
}

-- A GameStart mark and its reused offer (ActionBubble reads it every frame); floor is the point
-- under the mark the bubble stands over (Drop 5.1).
type Start = {
	mark: Mark,
	game: Game,
	prompt: ProximityPrompt?,
	camera: Attachment?,
	offer: Offer,
	view: OfferView,
	floor: Vector3,
}

-- The round result being shown or waited for (row 34, then rows 33 and 31 for the same game).
type Pending = {
	gameIndex: number,
	mark: number,
	newBest: boolean,
	place: number,
	pennant: number, -- the highest new pennant tier (row 33), 0 for none
	punchHoles: number, -- row 31: the holes after it, and the holes it added (0: no punch)
	punchAdded: number,
	showAt: number, -- os.clock() when the card shows
	shown: boolean,
	spec: ResultSpec?, -- a Local game's card
}

type Count = {
	gameIndex: number,
	mark: number,
	startAt: number,
	seconds: number,
	shown: string,
	tickAt: number,
	token: number,
}

type Mode = {
	game: Game,
	start: Start?,
	round: Round,
	phase: string,
	goAt: number, -- server time of GO (0 = none)
	goClock: number, -- os.clock() of GO as seen here
	strokes: number, -- strokes sent since GO
	lastStroke: number, -- os.clock() of the last sent stroke
	ringFrom: number, -- os.clock() the ring last restarted
	splashUntil: number,
	countdown: number, -- the countdown number shown (0 = none)
	cueLeft: boolean, -- Drop 5.1: a Slider game's Cue left after its GO words
	scripted: boolean, -- this mode set the camera Scriptable
	camFrom: CFrame, -- where the camera's ease starts
	camAt: number, -- os.clock() the ease started
	saved: CFrame, -- the Custom camera when the mode began
	rootAt: Vector3?, -- the character when the mode began
	pinned: boolean,
	introBefore: number, -- CardIntroDay when the round began (row 31's "Your Fair Card!")
	result: Pending?,
	resultUntil: number, -- the result card's timeout (os.clock(), 0 = none)
	againAt: number, -- Again's request (os.clock(), 0 = none)
	againReadyAt: number, -- Drop 5.1 (review 244): Again's Fair_Start waits after the release
	againSent: number, -- when Again's Fair_Start went out (0 = not yet)
	againFrom: number, -- FairRoundId when it went out
	endedAt: number, -- FairRound left the game with no result (os.clock(), 0 = not)
	ending: boolean,
	endAt: number, -- os.clock() the camera's ease back ends
	returnTo: CFrame,
	token: number,
}

type Starting = { game: Game, start: Start?, sentAt: number, roundId: number }

type FairRemotes = { Fair_Start: RemoteEvent, Fair_Input: RemoteEvent, Fair_Leave: RemoteEvent }

local Attr = Content.Attributes
local Fair = Balance.Fair
local Kite = Balance.Kite
local Motion = Balance.Motion
local Regatta = Balance.Regatta

local MOMENT = "FairRound" -- A3: the round's moment lock
local KIND = table.freeze({ Round = "Round", Local = "Local" })
local PHASE = table.freeze({
	None = "",
	Gathering = "Gathering",
	Countdown = "Countdown",
	Playing = "Playing",
	Result = "Result",
})
local MODE_GAME = "Game" -- ActionBubble's mode for these offers (Bubble.OfferRank.Game)
local START_OPTION = 0 -- Fair_Start's option for a game with no option() (the kite's is its look)
local MAX_OPTION = 31 -- Fair_Start's option is a whole 0..31 (FairRoundService's OPTION_MAX)
local STROKE_KIND = Content.FairInputIndex.Stroke -- Fair_Input's kind on the wire (FairInputs)
local STROKE_VALUE = 0 -- a stroke carries no value (FairInputs.Stroke.maxValue)
local PEDAL_KIND = Content.FairInputIndex.Pedal -- Drop 5.1: the pull's pedal state (FairInputs)
local SLIDER_KIND = Content.FairInputIndex.Slider -- Drop 5.1: the kite's notch (FairInputs)
local PEDAL_DOWN, PEDAL_UP = 1, 0 -- FairInputs.Pedal: 1 held, 0 let go
local CONTROL = table.freeze({ Tap = "Tap", Hold = "Hold", Slider = "Slider" }) -- Drop 5.1
local GAME_BUTTON = "GameButton" -- the bubble's start button; another button's press is extra
local STROKE_ACTION, LEAVE_ACTION = "FairPlay_Stroke", "FairPlay_Leave"
local HOLD_ACTION, SLIDER_ACTION = "FairPlay_Hold", "FairPlay_Slider" -- Drop 5.1
local MOUSE_HOLD, TEST_HOLD = "mouse", "test" -- hold sources besides a touch and a key
-- Drop 5.1: the slider's keys, a notch up or down each Kite.SliderStepSeconds (never E or ButtonX)
local SLIDER_STEP: { [Enum.KeyCode]: number } = {
	[Enum.KeyCode.W] = 1,
	[Enum.KeyCode.Up] = 1,
	[Enum.KeyCode.S] = -1,
	[Enum.KeyCode.Down] = -1,
}
local GAME_CAMERA, START_PROMPT = "GameCamera", "StartPrompt" -- a mark's sibling and child
local OFFER_LIFT_STUDS = 3 -- the bubble beside the start at about head height (the stall's lift)
local FLOOR_PROBE_STUDS = 12 -- Drop 5.1: the floor under a mark is looked for this far down
local COPY_PLAY, COPY_READY, COPY_GO, COPY_PADDLE = "ButtonPlay", "BigReady", "RaceGo", "BigPaddle"
local WIGGLE_DEGREES = 6 -- a tap that cannot start wiggles the button (ActionBubble's refusal)
local PANEL_POP_FROM, RESULT_POP_FROM, BUTTON_POP_FROM = 0.9, 0.85, 0.7 -- handoff 2.1, 2.6, 2.4
local POP_LEAVE_TO = 0.9 -- the pieces leave to this PopScale
local BIG_DIM = 0.3 -- handoff 2.4: the big button's Face while gathering
local BIG_PEAK = 1.12 -- a countdown number's bump
local PENNANT_DROP_SCALE = 0.3 -- handoff 2.6: the pennant drops from this far above its home
local STAR_X: { { number } } = { { 0.5 }, { 0.36, 0.64 }, { 0.24, 0.5, 0.76 } } -- 2.6, by tier
local PENNANT_TIERS = 3 -- A2: three pennants per game
local MIN_POP = 0.01
local RESULT_FINISH, RESULT_DNF = "Finish", "DNF" -- the ResultKind hook
local LOWER = "lower" -- a FairGames row's better: a 0 mark in such a game is a DNF
local PLACE_PREFIX = "Place" -- Copy.Place1 .. Place6
local LEFT_IGNORE_SECONDS = 30 -- a left round's DNF row arrives well inside this
local TEST_EVENT = "FairTest" -- the Studio-only transport's BindableEvent
local SEATED_HOOK, RIDING = "PropSeated", "Ride" -- Drop 5.1: PropLife's hook while it rides (S3)
local TEST_VERBS = table.freeze({
	Tap = "tap",
	Leave = "leave",
	Again = "again",
	Done = "done",
	Start = "start",
	Down = "down",
	Up = "up",
	Slider = "slider",
})

local localPlayer = Players.LocalPlayer

local FairPlay = {}

local _gui: ScreenGui? = nil
local _panel: Frame? = nil
local _panelPop: UIScale? = nil
local _portrait: ImageLabel? = nil
local _title: TextLabel? = nil
local _line: TextLabel? = nil
local _big: GuiButton? = nil
local _bigPop: UIScale? = nil
local _bigLabel: TextLabel? = nil
local _bigFace: GuiObject? = nil
local _bigFaceRest = 0
local _ring: GuiObject? = nil
local _ringStroke: UIStroke? = nil
local _ringFromScale, _ringToScale = 1, 1
local _closingColor, _goodColor, _splashColor = Color3.new(), Color3.new(), Color3.new()
local _leave: GuiButton? = nil
local _leavePop: UIScale? = nil
local _result: Frame? = nil
local _resultPop: UIScale? = nil
local _resultTitle: TextLabel? = nil
local _resultMark: TextLabel? = nil
local _resultBest: TextLabel? = nil
local _resultPlace: TextLabel? = nil
local _resultPunch: TextLabel? = nil
local _againButton: GuiButton? = nil
local _doneButton: GuiButton? = nil
local _pennant: GuiObject? = nil
local _flag: ImageLabel? = nil
local _stars: { GuiObject } = {}
local _pennantHome = UDim2.new()
local _gameButton: GuiObject? = nil
local _games: { [string]: Game } = {}
local _starts: { [Mark]: Start } = {}
local _marks: { Instance } = {}
local _mode: Mode? = nil
local _starting: Starting? = nil
local _lastRoundId = 0 -- the highest FairRoundId shown or left here
local _token = 0
local _remotes: FairRemotes? = nil
local _left: { [number]: number } = {} -- game index -> os.clock() its round was left with x
local _bestToday: { [number]: number } = {} -- game index -> this session's best mark today
local _bestDay = -1
local _count: Count? = nil
local _controls: any = nil
local _warned: { [string]: boolean } = {}
local _open = false
-- Drop 5.1: the Slider, its Cue, and the Hold and Slider controls' state for the mode's round
local _slider: GuiObject? = nil
local _thumb: GuiObject? = nil
local _cue: GuiObject? = nil
local _cuePop: UIScale? = nil
local _cueLabel: TextLabel? = nil
local _holds: { [any]: boolean } = {} -- what holds the pedal now: a touch, MOUSE_HOLD, a key
local _holdDown = false
local _notch = 0
local _drag: any = nil -- the touch dragging the Thumb, or MOUSE_HOLD
local _keyStep = 0 -- the slider's key direction (+1, -1, 0)
local _stickY = 0 -- the right stick's Y
local _stepAt = 0 -- os.clock() of the slider's next key or stick step
local _inputKind, _inputValue = 0, 0 -- the Pedal or Slider state the server should have
local _sentKind, _sentValue, _sentAt = 0, -1, -math.huge -- the last one sent (os.clock())
local _fxGames: Folder? = nil -- Workspace.ClientFx.Games (PropLife's PropSeated hook)

-- Small helpers -----------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("FairPlay: " .. message)
	end
end

-- A game's handler that answers (offerable, canStart, line, pose, exit, camera, boats), in a
-- pcall: nil when it is absent or errors (its first error is reported).
local function ask(game: Game, name: string, fn: (() -> any)?): any
	if fn == nil then
		return nil
	end
	local ok, value = pcall(fn)
	if not ok then
		warnOnce(game.id .. name, game.id .. "'s " .. name .. " failed: " .. tostring(value))
		return nil
	end
	return value
end

-- A game's handler that is told something (begin, finish, stroke, result), in a pcall.
local function tell(game: Game, name: string, fn: ((...any) -> ())?, ...: any)
	if fn == nil then
		return
	end
	local ok, problem = pcall(fn, ...)
	if not ok then
		warnOnce(game.id .. name, game.id .. "'s " .. name .. " failed: " .. tostring(problem))
	end
end

-- Whether a yes-or-no handler allows it (absent or erroring: yes; the server decides anyway).
local function allowed(game: Game, name: string, fn: (() -> boolean)?): boolean
	return ask(game, name, fn) ~= false
end

local function markPosition(mark: Mark): Vector3
	if mark:IsA("Attachment") then
		return mark.WorldPosition
	end
	return (mark :: BasePart).Position
end

-- Drop 5.1 (241 #2): the floor under a mark, the first surface a character could stand on within
-- FLOOR_PROBE_STUDS straight down (colliding parts and Terrain; the players' characters and
-- Workspace.ClientFx left out); the mark itself when none is found or the ray cannot be cast.
local function floorUnder(mark: Mark): Vector3
	local from = markPosition(mark)
	local ok, hit = pcall(function(): RaycastResult?
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.RespectCanCollide = true
		local skip: { Instance } = {}
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if character then
				table.insert(skip, character)
			end
		end
		local clientFx = workspace:FindFirstChild("ClientFx")
		if clientFx then
			table.insert(skip, clientFx)
		end
		params.FilterDescendantsInstances = skip
		return workspace:Raycast(from, Vector3.new(0, -FLOOR_PROBE_STUDS, 0), params)
	end)
	local found: RaycastResult? = if ok then hit else nil
	return if found then found.Position else from
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(element: GuiObject?, on: boolean)
	if element and element.Visible ~= on then
		element.Visible = on
	end
end

local function hook(name: string, value: string)
	local gui = _gui
	if gui then
		ClientState.setHook(gui, name, value)
	end
end

local function resultHook(value: string)
	local result = _result
	if result then
		ClientState.setHook(result, Attr.ResultKind, value)
	end
end

-- The three round remotes once all three exist (Main makes them at the server's boot): found
-- without waiting, so nothing ever blocks; nil before, and then nothing is offered or sent.
local function fairRemotes(): FairRemotes?
	local cached = _remotes
	if cached then
		return cached
	end
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local start: RemoteEvent? = ClientState.find(folder, "Fair_Start", "RemoteEvent")
	local input: RemoteEvent? = ClientState.find(folder, "Fair_Input", "RemoteEvent")
	local leave: RemoteEvent? = ClientState.find(folder, "Fair_Leave", "RemoteEvent")
	if start and input and leave then
		_remotes = { Fair_Start = start, Fair_Input = input, Fair_Leave = leave }
	end
	return _remotes
end

-- Drop 5.1: a game's control ("Tap" unless it says "Hold" or "Slider").
local function controlOf(game: Game): string
	return game.handlers.control or CONTROL.Tap
end

-- Fair_Start(gameIndex, option): the intent to start a game's round (FairRoundService judges it).
-- Drop 5.1: the option is the game's option() (the kite's look), a whole 0..31, else 0.
local function sendStart(game: Game): boolean
	local remotes = fairRemotes()
	if remotes == nil then
		return false
	end
	local option = ClientState.whole(ask(game, "option", game.handlers.option), 0, MAX_OPTION)
	remotes.Fair_Start:FireServer(game.index, option or START_OPTION)
	return true
end

-- Fair_Input(kind, value): an input intent, never an amount: a paddle stroke (value 0), and from
-- Drop 5.1 the pedal's state (0 or 1) or the slider's notch. The one literal Fair_Input site: the
-- server stamps its time and the game's simulation judges it.
local function fireInput(kind: number, value: number): boolean
	local remotes = fairRemotes()
	if remotes == nil then
		return false
	end
	remotes.Fair_Input:FireServer(kind, value)
	return true
end

-- One paddle stroke.
local function sendStroke()
	fireInput(STROKE_KIND, STROKE_VALUE)
end

-- Drop 5.1: the Pedal or Slider state is sent at least Fair.InputGapSeconds after the last send
-- (the server's limiter is RemoteCooldowns.Fair_Input), the latest state winning, and repeated
-- every Fair.InputRepeatSeconds while Playing, so a state the limiter dropped comes back; only
-- while the round counts down or plays. The game hears each send's server time.
local function flushInput(now: number)
	local mode = _mode
	if mode == nil or mode.ending or _inputKind == 0 then
		return
	end
	local playing = mode.phase == PHASE.Playing
	if not (playing or mode.phase == PHASE.Countdown) or now - _sentAt < Fair.InputGapSeconds then
		return
	end
	local changed = _inputKind ~= _sentKind or _inputValue ~= _sentValue
	if not changed and not (playing and now - _sentAt >= Fair.InputRepeatSeconds) then
		return
	end
	if fireInput(_inputKind, _inputValue) then
		_sentKind, _sentValue, _sentAt = _inputKind, _inputValue, now
		tell(mode.game, "sent", mode.game.handlers.sent, _inputValue, ClientState.serverNow())
	end
end

local function wantInput(kind: number, value: number)
	_inputKind, _inputValue = kind, value
	flushInput(os.clock())
end

-- Fair_Leave(): the intent to leave the round (no result, no penalty).
local function sendLeave()
	local remotes = fairRemotes()
	if remotes then
		remotes.Fair_Leave:FireServer()
	end
end

-- The PlayerModule's controls (the thumbstick, the jump button and the keys), or nil.
local function controls(): any
	local cached = _controls
	if cached ~= nil then
		return cached
	end
	local scripts = localPlayer:FindFirstChildOfClass("PlayerScripts")
	local module = if scripts then scripts:FindFirstChild("PlayerModule") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, found = pcall(function(): any
		return (require(module) :: any):GetControls()
	end)
	if ok then
		_controls = found
		return found
	end
	return nil
end

local function setControls(on: boolean)
	local found = controls()
	if found == nil then
		return
	end
	local ok, problem = pcall(function()
		if on then
			found:Enable()
		else
			found:Disable()
		end
	end)
	if not ok then
		warnOnce("controls", "the controls could not be switched: " .. tostring(problem))
	end
end

-- Offers ----------------------------------------------------------------------------------------

-- The bubble's line when the game gives none: today's punch still open, else punched with the
-- kept best ("Punched today · best 41.2 s"), or punched alone for a best with no words.
local function defaultLine(game: Game, card: ClientState.Card): string
	if not FairRules.isPunched(card.punched, game.index) then
		return ClientState.copy("LineToday")
	end
	local best = ClientState.best(game.id)
	local mark = if best then FairRules.markText(game.index, best) else ""
	if mark == "" then
		return ClientState.copy("LinePunchedPlain")
	end
	return ClientState.copy("LinePunched", { mark = mark })
end

local function lineOf(game: Game, card: ClientState.Card): string
	local line = ask(game, "line", game.handlers.line)
	if typeof(line) == "string" then
		return line
	end
	return defaultLine(game, card)
end

local function startOf(mark: Instance): Start?
	if not (mark:IsA("Attachment") or mark:IsA("BasePart")) then
		return nil
	end
	local existing = _starts[mark :: Mark]
	if existing then
		return existing
	end
	local id = mark:GetAttribute(Attr.GameId)
	local game = if typeof(id) == "string" then _games[id] else nil
	if game == nil then
		return nil
	end
	local view: OfferView = {
		label = ClientState.copy(game.handlers.button or COPY_PLAY),
		status = "",
		picture = ClientState.itemKey(game.row.portrait),
		gameId = game.id,
		glow = false,
	}
	local prompt: ProximityPrompt? = ClientState.find(mark, START_PROMPT, "ProximityPrompt")
	local floor = floorUnder(mark :: Mark)
	local start: Start = {
		mark = mark :: Mark,
		game = game,
		prompt = prompt,
		camera = ClientState.find(mark.Parent, GAME_CAMERA, "Attachment"),
		view = view,
		floor = floor,
		offer = {
			distance = math.huge,
			point = floor + Vector3.new(0, OFFER_LIFT_STUDS, 0),
			mode = game.handlers.mode or MODE_GAME, -- Drop 5.1: the kite's "Kite"
			view = view,
			prompt = prompt,
			id = game.id,
			clearStuds = 0,
		},
	}
	_starts[mark :: Mark] = start
	return start
end

-- The nearest offerable start within reach, refreshed in place (the bubble reads it each frame).
local function offer(): Offer?
	if not _open or _mode ~= nil or _starting ~= nil or ClientState.busy() then
		return nil
	end
	if ClientState.fairShared().paused then
		return nil
	end
	local fx = _fxGames
	if fx and fx:GetAttribute(SEATED_HOOK) == RIDING then
		return nil -- Drop 5.1 (S3): never from the trailer ride
	end
	local root = ClientState.root()
	if root == nil then
		return nil
	end
	local rounds = fairRemotes() ~= nil
	local range = Balance.Ui.PromptDistanceStuds
	local best: Start? = nil
	local bestDistance = math.huge
	for _, mark in _marks do
		local start = startOf(mark)
		if
			start
			and FairRules.isEnabled(start.game.index)
			and (rounds or start.game.handlers.kind == KIND.Local)
		then
			local distance = (root.Position - markPosition(start.mark)).Magnitude
			if distance <= range and distance < bestDistance then
				best, bestDistance = start, distance
			end
		end
	end
	if best == nil or not allowed(best.game, "offerable", best.game.handlers.offerable) then
		return nil
	end
	local card = ClientState.card()
	local view = best.view
	view.status = lineOf(best.game, card)
	view.glow = not FairRules.isPunched(card.punched, best.game.index)
	local look = ask(best.game, "lookPicture", best.game.handlers.lookPicture) -- Drop 5.1
	view.lookPicture = if typeof(look) == "string" then look else nil
	local found = best.offer
	found.distance = bestDistance
	found.point = best.floor + Vector3.new(0, OFFER_LIFT_STUDS, 0)
	return found
end

-- The pieces ------------------------------------------------------------------------------------

local function layoutOf(game: Game): Frame?
	return ClientState.find(_panel, game.layout, "Frame")
end

-- Handoff 2.1: the panel takes the game's layout from its subframe's Panel* attributes; only that
-- subframe shows, and the header shows when the layout says so.
local function applyLayout(game: Game)
	local panel = _panel
	local layout = layoutOf(game)
	if panel == nil or layout == nil then
		return
	end
	local anchor = layout:GetAttribute("PanelAnchor")
	local position = layout:GetAttribute("PanelPosition")
	local size = layout:GetAttribute("PanelSize")
	if typeof(anchor) == "Vector2" then
		panel.AnchorPoint = anchor
	end
	if typeof(position) == "UDim2" then
		panel.Position = position
	end
	if typeof(size) == "UDim2" then
		panel.Size = size
	end
	local aspect: UIAspectRatioConstraint? =
		ClientState.find(panel, "Aspect", "UIAspectRatioConstraint")
	local ratio = layout:GetAttribute("PanelAspect")
	if aspect and typeof(ratio) == "number" then
		aspect.AspectRatio = ratio
	end
	local bounds: UISizeConstraint? = ClientState.find(panel, "Bounds", "UISizeConstraint")
	local minSize = layout:GetAttribute("PanelMinSize")
	local maxSize = layout:GetAttribute("PanelMaxSize")
	if bounds and typeof(minSize) == "Vector2" and typeof(maxSize) == "Vector2" then
		bounds.MinSize = minSize
		bounds.MaxSize = maxSize
	end
	local header = layout:GetAttribute("ShowsHeader") == true
	setVisible(_portrait, header)
	setVisible(_title, header)
	setVisible(_line, header)
	for _, child in panel:GetChildren() do
		if child:IsA("Frame") and child:GetAttribute("PanelAnchor") ~= nil then
			child.Visible = child == layout
		end
	end
	ClientState.setPicture(_portrait, ClientState.itemKey(game.row.portrait))
	setText(_title, game.row.displayName)
	setText(_line, "")
end

local function popIn(element: GuiObject?, pop: UIScale?, from: number)
	if element then
		element.Visible = true
		Fx.popIn(pop, from)
	end
end

-- A piece leaves (to POP_LEAVE_TO), then hides unless a newer round of the mode showed it again.
local function leaveOut(element: GuiObject?, pop: UIScale?, token: number)
	if element == nil or not element.Visible then
		return
	end
	if pop == nil then
		element.Visible = false
		return
	end
	Fx.tween(pop, "leave", { Scale = POP_LEAVE_TO })
	task.delay(Motion.LeaveSeconds, function()
		local mode = _mode
		if mode == nil or mode.ending or mode.token == token then
			element.Visible = false
			pop.Scale = 1
		end
	end)
end

local function hidePieces()
	for _, element in { _panel, _big, _leave, _result, _pennant, _slider, _cue } :: { GuiObject? } do
		setVisible(element, false)
	end
	for _, pop in { _panelPop, _bigPop, _leavePop, _resultPop, _cuePop } :: { UIScale? } do
		if pop then
			pop.Scale = 1
		end
	end
	resultHook("")
end

-- Drop 5.1: the round's control pops in: the big button, or for a Slider game the Slider with its
-- Cue (the Cue only until its GO words are done).
local function showControl(mode: Mode)
	if controlOf(mode.game) == CONTROL.Slider then
		setVisible(_slider, true)
		if not mode.cueLeft then
			popIn(_cue, _cuePop, BUTTON_POP_FROM)
		end
	else
		popIn(_big, _bigPop, BUTTON_POP_FROM)
	end
end

-- Drop 5.1: the round's control leaves (the result).
local function leaveControl(mode: Mode)
	if controlOf(mode.game) == CONTROL.Slider then
		leaveOut(_slider, nil, mode.token)
		leaveOut(_cue, _cuePop, mode.token)
	else
		leaveOut(_big, _bigPop, mode.token)
	end
end

-- Drop 5.1: the Thumb at the notch (its frame, the Slider, is the Thumb's travel: notch 0 at the
-- bottom, Kite.Notches at the top).
local function placeThumb()
	local thumb = _thumb
	if thumb == nil then
		return
	end
	local x = thumb.Position.X
	local position = UDim2.new(x.Scale, x.Offset, 1 - _notch / Kite.Notches, 0)
	if thumb.Position ~= position then
		thumb.Position = position
	end
end

-- The big button ----------------------------------------------------------------------------------

local function setBigWords(text: string, dim: boolean)
	setText(_bigLabel, text)
	local face = _bigFace
	local transparency = if dim then BIG_DIM else _bigFaceRest
	if face and face.BackgroundTransparency ~= transparency then
		face.BackgroundTransparency = transparency
	end
end

-- Every frame while Playing: the ring closes over Regatta.RingSeconds from its last restart and is
-- green inside the good window; a splash shows its colour first. Drop 5.1: Tap games only.
local function renderRing(mode: Mode, now: number)
	local ring = _ring
	if ring == nil then
		return
	end
	local playing = mode.phase == PHASE.Playing and controlOf(mode.game) == CONTROL.Tap
	setVisible(ring, playing)
	if not playing then
		return
	end
	local elapsed = now - mode.ringFrom
	local share = math.clamp(elapsed / Regatta.RingSeconds, 0, 1)
	local scale = _ringFromScale + (_ringToScale - _ringFromScale) * share
	local size = UDim2.fromScale(scale, scale)
	if ring.Size ~= size then
		ring.Size = size
	end
	local color = _closingColor
	if now < mode.splashUntil then
		color = _splashColor
	elseif elapsed >= Regatta.RushedBelowSeconds and elapsed <= Regatta.GoodUpToSeconds then
		color = _goodColor
	end
	local stroke = _ringStroke
	if stroke and stroke.Color ~= color then
		stroke.Color = color
	end
end

-- Drop 5.1 (handoff 243b 2.4): a Slider game's countdown and GO words on GameGui.Slider.Cue, with
-- no dim and no play word: the countdown's 3, 2, 1 (each a bump and WeighTick), the GO word for
-- Fair.GoWordsSeconds, then the Cue leaves.
local function renderCue(mode: Mode, now: number)
	local cue = _cue
	if cue == nil then
		return
	end
	local words = mode.game.handlers.words or {}
	if mode.phase == PHASE.Gathering then
		setText(_cueLabel, ClientState.copy(words.ready or COPY_READY))
	elseif mode.phase == PHASE.Countdown then
		local left = math.max(1, math.ceil(mode.goAt - ClientState.serverNow()))
		if left ~= mode.countdown then
			mode.countdown = left
			setText(_cueLabel, string.format("%d", left))
			Fx.bump(_cuePop, BIG_PEAK)
			Sfx.play("WeighTick")
		end
	elseif mode.phase == PHASE.Playing and not mode.cueLeft then
		if now - mode.goClock < Fair.GoWordsSeconds then
			setText(_cueLabel, ClientState.copy(words.go or COPY_GO))
		else
			mode.cueLeft = true
			leaveOut(cue, _cuePop, mode.token)
		end
	end
end

-- The big button's words for the phase (handoff 2.4), each frame while it shows.
local function renderBig(mode: Mode, now: number)
	if controlOf(mode.game) == CONTROL.Slider then
		renderCue(mode, now) -- Drop 5.1: the Slider's Cue words instead
		return
	end
	local words = mode.game.handlers.words or {}
	if mode.phase == PHASE.Gathering then
		setBigWords(ClientState.copy(words.ready or COPY_READY), true)
	elseif mode.phase == PHASE.Countdown then
		local left = math.max(1, math.ceil(mode.goAt - ClientState.serverNow()))
		if left ~= mode.countdown then
			mode.countdown = left
			setBigWords(string.format("%d", left), false)
			Fx.bump(_bigPop, BIG_PEAK)
			Sfx.play("WeighTick")
		end
	elseif mode.phase == PHASE.Playing then
		local go = now - mode.goClock < Fair.GoWordsSeconds
		local key = if go then words.go or COPY_GO else words.play or COPY_PADDLE
		setBigWords(ClientState.copy(key), false)
	end
	renderRing(mode, now)
end

-- A press: one Stroke while Playing (never faster than the server's Fair_Input gap); the ring
-- restarts, a splash shows its colour, the button bumps, and the game hears the stroke's kind.
local function press()
	local mode = _mode
	if mode == nil or mode.ending or mode.phase ~= PHASE.Playing then
		return
	end
	if mode.game.handlers.kind ~= KIND.Round or controlOf(mode.game) ~= CONTROL.Tap then
		return
	end
	local now = os.clock()
	if mode.strokes > 0 and now - mode.lastStroke < Balance.RemoteCooldowns.Fair_Input then
		return
	end
	local dt: number? = if mode.strokes > 0 then now - mode.lastStroke else nil
	mode.strokes += 1
	mode.lastStroke = now
	mode.ringFrom = now
	sendStroke()
	local _, kind = FairRules.strokeQuality(dt)
	if kind == FairRules.StrokeKinds.Splash then
		mode.splashUntil = now + Fair.SplashFlashSeconds
	end
	local pop = _bigPop
	if pop then
		local down = Fx.tween(pop, "pop", { Scale = Fair.PressScale }, Fair.PressSeconds)
		down.Completed:Once(function(state: Enum.PlaybackState)
			if state == Enum.PlaybackState.Completed then
				Fx.tween(pop, "pop", { Scale = 1 })
			end
		end)
	end
	tell(mode.game, "stroke", mode.game.handlers.stroke, kind, dt)
end

-- Drop 5.1: the Hold control (the pull's pedal). source holds it (a touch, MOUSE_HOLD, a key or
-- TEST_HOLD) or lets go; the pedal is down while anything holds it, taken only while a Hold game's
-- round counts down or plays. A change dips the button (or pops it back), tells the game and sends
-- the state.
local function setHold(source: any, on: boolean)
	local mode = _mode
	if mode == nil then
		return
	end
	local live = not mode.ending
		and controlOf(mode.game) == CONTROL.Hold
		and (mode.phase == PHASE.Countdown or mode.phase == PHASE.Playing)
	if on and not live then
		return
	end
	_holds[source] = if on then true else nil
	local down = next(_holds) ~= nil
	if down == _holdDown then
		return
	end
	_holdDown = down
	local pop = _bigPop
	if pop then
		if down then
			Fx.tween(pop, "pop", { Scale = Fair.PressScale }, Fair.PressSeconds)
		else
			Fx.tween(pop, "pop", { Scale = 1 })
		end
	end
	tell(mode.game, "held", mode.game.handlers.held, down)
	wantInput(PEDAL_KIND, if down then PEDAL_DOWN else PEDAL_UP)
end

-- Drop 5.1: every hold and drag lets go (the round's result, the mode's end), sending nothing.
local function clearControls(mode: Mode?)
	table.clear(_holds)
	_drag, _keyStep, _stickY = nil, 0, 0
	if not _holdDown then
		return
	end
	_holdDown = false
	local pop = _bigPop
	if pop then
		Fx.tween(pop, "pop", { Scale = 1 })
	end
	if mode then
		tell(mode.game, "held", mode.game.handlers.held, false)
	end
end

-- Drop 5.1: the Slider's notch (0..Kite.Notches), taken only while a Slider game's round counts
-- down or plays: the Thumb moves to it, the game hears it and the state is sent.
local function setNotch(value: number)
	local mode = _mode
	if mode == nil or mode.ending or controlOf(mode.game) ~= CONTROL.Slider then
		return
	end
	if not (mode.phase == PHASE.Countdown or mode.phase == PHASE.Playing) then
		return
	end
	local notch = math.clamp(math.round(value), 0, Kite.Notches)
	if notch == _notch then
		return
	end
	_notch = notch
	placeThumb()
	tell(mode.game, "notch", mode.game.handlers.notch, notch)
	wantInput(SLIDER_KIND, notch)
end

-- Drop 5.1 (handoff 243b 2.4): the notch under a screen point on the Slider (a touch's or the
-- mouse's Position, in the GUI's space as AbsolutePosition is).
local function dragTo(position: Vector3)
	local slider = _slider
	if slider == nil or slider.AbsoluteSize.Y <= 0 then
		return
	end
	local share = 1 - (position.Y - slider.AbsolutePosition.Y) / slider.AbsoluteSize.Y
	setNotch(share * Kite.Notches)
end

-- A press on the Thumb or the Track starts a drag (a touch, or the mouse) at its notch.
local function beginDrag(input: InputObject)
	local mode = _mode
	if mode == nil or controlOf(mode.game) ~= CONTROL.Slider then
		return
	end
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Touch then
		_drag = input
	elseif kind == Enum.UserInputType.MouseButton1 then
		_drag = MOUSE_HOLD
	else
		return
	end
	dragTo(input.Position)
end

-- Every frame of a Slider game: a held key, or the right stick past Kite.StickDeadzone, steps a
-- notch every Kite.SliderStepSeconds.
local function stepSlider(now: number)
	local step = _keyStep
	if step == 0 and math.abs(_stickY) > Kite.StickDeadzone then
		step = if _stickY > 0 then 1 else -1
	end
	if step ~= 0 and now >= _stepAt then
		_stepAt = now + Kite.SliderStepSeconds
		setNotch(_notch + step)
	end
end

-- A press on the big button or in the world (a touch or the mouse): a Tap game's stroke, a Hold
-- game's pedal down.
local function pressDown(input: InputObject)
	local mode = _mode
	if mode and controlOf(mode.game) == CONTROL.Hold then
		local touch = input.UserInputType == Enum.UserInputType.Touch
		setHold(if touch then input else MOUSE_HOLD, true)
	else
		press()
	end
end

-- The character -----------------------------------------------------------------------------------

local function pin(cframe: CFrame)
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	if humanoid == nil or root == nil then
		return
	end
	if not humanoid.Sit then
		humanoid.Sit = true
	end
	root.CFrame = cframe
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- The pin ends: the character stands on the game's exit floor point (its root its hip height and
-- half its height above it), or where it is.
local function release(mode: Mode)
	if not mode.pinned then
		return
	end
	mode.pinned = false
	local humanoid, root = ClientState.humanoid(), ClientState.root()
	if humanoid == nil or root == nil then
		return
	end
	humanoid.Sit = false
	local floor = ask(mode.game, "exit", mode.game.handlers.exit)
	local character = localPlayer.Character
	if typeof(floor) == "CFrame" and character then
		character:PivotTo(floor + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0))
	end
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- The pin each frame: the game's pose (Drop 5.1, 234b #10: the pull and the regatta keep posing
-- the rider on its own copy or boat while the result card shows), released onto the game's exit
-- once the game gives none (review 248 #2); after Again (review 244), nothing until the next round
-- begins.
local function renderPin(mode: Mode)
	if mode.againAt > 0 then
		if mode.pinned then
			release(mode)
		end
		return
	end
	local pose = ask(mode.game, "pose", mode.game.handlers.pose)
	if typeof(pose) == "CFrame" then
		mode.pinned = true
		pin(pose)
	elseif mode.pinned then
		release(mode)
	end
end

-- The camera --------------------------------------------------------------------------------------

local function sineInOut(alpha: number): number
	return (1 - math.cos(math.pi * alpha)) / 2
end

local function gameCamera(mode: Mode): CFrame?
	local own = ask(mode.game, "camera", mode.game.handlers.camera)
	if typeof(own) == "CFrame" then
		return own
	end
	local start = mode.start
	local attachment = if start then start.camera else nil
	return if attachment then attachment.WorldCFrame else nil
end

local function renderCamera(mode: Mode, now: number)
	local camera = workspace.CurrentCamera
	if mode.ending then
		if mode.scripted then
			local share = (now - (mode.endAt - Motion.EaseCamSeconds)) / Motion.EaseCamSeconds
			camera.CFrame = mode.camFrom:Lerp(mode.returnTo, sineInOut(math.clamp(share, 0, 1)))
		end
		return
	end
	local target = gameCamera(mode)
	if target == nil then
		return
	end
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	mode.scripted = true
	local share = math.clamp((now - mode.camAt) / Motion.EaseCamSeconds, 0, 1)
	camera.CFrame = mode.camFrom:Lerp(target, sineInOut(share))
end

-- Inputs ------------------------------------------------------------------------------------------

local leave: () -> ()

local function onStrokeAction(
	_name: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		press()
	end
	return Enum.ContextActionResult.Sink
end

local function onLeaveAction(
	_name: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		leave()
	end
	return Enum.ContextActionResult.Sink
end

-- Drop 5.1: Space or ButtonA holds the pedal while down.
local function onHoldAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		setHold(input.KeyCode, true)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		setHold(input.KeyCode, false)
	end
	return Enum.ContextActionResult.Sink
end

-- Drop 5.1: W/S and Up/Down step the slider a notch now and every Kite.SliderStepSeconds held.
local function onSliderAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	local step = SLIDER_STEP[input.KeyCode] or 0
	if state == Enum.UserInputState.Begin and step ~= 0 then
		_keyStep = step
		_stepAt = os.clock() + Kite.SliderStepSeconds
		setNotch(_notch + step)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		if _keyStep == step then
			_keyStep = 0
		end
	end
	return Enum.ContextActionResult.Sink
end

local function bindInputs(game: Game)
	local priority = Enum.ContextActionPriority.High.Value
	local control = controlOf(game)
	if game.handlers.kind == KIND.Round and control == CONTROL.Tap then
		ContextActionService:BindActionAtPriority(
			STROKE_ACTION,
			onStrokeAction,
			false,
			priority,
			Enum.KeyCode.Space,
			Enum.KeyCode.ButtonA
		)
	elseif control == CONTROL.Hold then
		ContextActionService:BindActionAtPriority(
			HOLD_ACTION,
			onHoldAction,
			false,
			priority,
			Enum.KeyCode.Space,
			Enum.KeyCode.ButtonA
		)
	elseif control == CONTROL.Slider then
		ContextActionService:BindActionAtPriority(
			SLIDER_ACTION,
			onSliderAction,
			false,
			priority,
			Enum.KeyCode.W,
			Enum.KeyCode.S,
			Enum.KeyCode.Up,
			Enum.KeyCode.Down
		)
	end
	ContextActionService:BindActionAtPriority(
		LEAVE_ACTION,
		onLeaveAction,
		false,
		priority,
		Enum.KeyCode.Backspace,
		Enum.KeyCode.ButtonB
	)
end

local function unbindInputs()
	for _, action in { STROKE_ACTION, HOLD_ACTION, SLIDER_ACTION, LEAVE_ACTION } do
		ContextActionService:UnbindAction(action)
	end
end

-- The result card ---------------------------------------------------------------------------------

-- This session's best mark today in the game, with mark counted (the card's "Best today").
local function noteBestToday(gameIndex: number, mark: number): number
	local day = ClientState.fairShared().day
	if day ~= _bestDay then
		_bestDay = day
		table.clear(_bestToday)
	end
	local better = FairRules.betterBest(gameIndex, _bestToday[gameIndex], mark) or mark
	_bestToday[gameIndex] = better
	return better
end

local function placeWords(place: number, game: Game): string
	local word = ClientState.copy(PLACE_PREFIX .. place)
	local boats = ask(game, "boats", game.handlers.boats)
	if typeof(boats) == "number" and boats >= place then
		return ClientState.copy("ResultPlace", { place = word, boats = boats })
	end
	return word
end

local function live(mode: Mode, token: number): boolean
	return _mode == mode and mode.token == token and not mode.ending
end

-- The punch line once the count and the pennant are done: this round's punch (the card's first
-- ever says so), "Already punched today" for a clearing mark with no punch, else nothing.
local function renderPunchLine(mode: Mode, pending: Pending, token: number)
	local label = _resultPunch
	if label == nil or not live(mode, token) then
		return
	end
	local text = ""
	if pending.punchAdded > 0 then
		local key = if mode.introBefore == 0 then "FairCardFirst" else "ResultPunchCount"
		text = ClientState.copy(key, { n = pending.punchHoles, total = Balance.FairCard.Holes })
	elseif
		FairRules.cleared(pending.gameIndex, pending.mark)
		and FairRules.isPunched(ClientState.card().punched, pending.gameIndex)
	then
		text = ClientState.copy("ResultPunched")
	end
	label.Text = text
	label.Visible = text ~= ""
	if text ~= "" then
		Fx.popIn(ClientState.find(label, "PopScale", "UIScale"), MIN_POP)
		Sfx.play("PunchClack")
	end
end

-- Handoff 2.6: a new pennant drops in after the count, in the game's colour, its stars by tier
-- popping Fair.StarGapSeconds apart; PennantFlap, then PennantBell (never Ribbon: A2).
local function dropPennant(mode: Mode, pending: Pending, token: number)
	local pennant = _pennant
	local tier = math.clamp(pending.pennant, 0, PENNANT_TIERS)
	if pennant == nil or tier == 0 then
		renderPunchLine(mode, pending, token)
		return
	end
	local flag = _flag
	if flag then
		flag.ImageColor3 = Color3.fromHex(mode.game.row.colorHex)
	end
	local xs = STAR_X[tier]
	for index, star in _stars do
		local x = xs[index]
		star.Visible = x ~= nil
		if x then
			star.Position = UDim2.new(x, 0, star.Position.Y.Scale, star.Position.Y.Offset)
			local pop: UIScale? = ClientState.find(star, "PopScale", "UIScale")
			if pop then
				pop.Scale = MIN_POP
			end
		end
	end
	pennant.Position = _pennantHome - UDim2.fromScale(0, PENNANT_DROP_SCALE)
	pennant.Visible = true
	Fx.tween(pennant, "settle", { Position = _pennantHome })
	Sfx.play("PennantFlap")
	task.delay(Fair.BellAfterFlapSeconds, function()
		if live(mode, token) then
			Sfx.play("PennantBell")
		end
	end)
	for index = 1, tier do
		task.delay(Motion.SettleSeconds + (index - 1) * Fair.StarGapSeconds, function()
			local star = _stars[index]
			if star and live(mode, token) then
				Fx.popIn(ClientState.find(star, "PopScale", "UIScale"), MIN_POP)
			end
		end)
	end
	local after = Motion.SettleSeconds + tier * Fair.StarGapSeconds
	task.delay(after, renderPunchLine, mode, pending, token)
end

-- The count is done: the best line shows, then the pennant and the punch line.
local function afterCount(mode: Mode, pending: Pending, token: number)
	if not live(mode, token) then
		return
	end
	local best = _resultBest
	if best then
		local today = noteBestToday(pending.gameIndex, pending.mark)
		best.Text = if pending.newBest
			then ClientState.copy("ResultBest")
			else ClientState.copy(
				"ResultBestToday",
				{ mark = FairRules.markText(pending.gameIndex, today) }
			)
		best.Visible = true
	end
	dropPennant(mode, pending, token)
end

local function showResult(mode: Mode, pending: Pending)
	local result = _result
	if result == nil then
		return
	end
	pending.shown = true
	mode.resultUntil = os.clock() + Fair.ResultTimeoutSeconds
	local spec = pending.spec
	local row = mode.game.row
	setText(_resultTitle, row.displayName)
	for _, element in { _resultBest, _resultPlace, _resultPunch, _pennant } :: { GuiObject? } do
		setVisible(element, false)
	end
	setVisible(_againButton, if spec then spec.again == true else true)
	setVisible(_doneButton, true)
	local kind = RESULT_FINISH
	if spec then
		kind = spec.kind
		setText(_resultMark, spec.mark)
		setText(_resultBest, spec.best or "")
		setVisible(_resultBest, (spec.best or "") ~= "")
	elseif pending.mark <= 0 and row.better == LOWER then
		kind = RESULT_DNF
		setText(_resultMark, ClientState.copy("ResultOut"))
	else
		setText(_resultMark, FairRules.markText(pending.gameIndex, 0))
		if pending.place > 0 then
			setText(_resultPlace, placeWords(pending.place, mode.game))
			setVisible(_resultPlace, true)
		end
		local share = math.clamp(pending.mark / math.max(row.clearMark, 1), 0, 1)
		local span = Motion.CountMaxSeconds - Motion.CountMinSeconds
		_count = {
			gameIndex = pending.gameIndex,
			mark = pending.mark,
			startAt = os.clock(),
			seconds = Motion.CountMinSeconds + span * share,
			shown = "",
			tickAt = 0,
			token = mode.token,
		}
	end
	resultHook(kind)
	result.Visible = true
	local pop = _resultPop
	if pop then
		pop.Scale = RESULT_POP_FROM
		Fx.tween(pop, "settle", { Scale = 1 })
	end
end

-- Every frame: the result's count-up (Quad Out), WeighTick on a new number at most every
-- Fair.ResultTickSeconds, then afterCount.
local function renderCount(mode: Mode, now: number)
	local count = _count
	if count == nil or count.token ~= mode.token then
		return
	end
	local share = math.clamp((now - count.startAt) / count.seconds, 0, 1)
	local eased = 1 - (1 - share) * (1 - share)
	local text = FairRules.markText(count.gameIndex, math.floor(count.mark * eased))
	if text ~= count.shown then
		count.shown = text
		setText(_resultMark, text)
		if now - count.tickAt >= Fair.ResultTickSeconds then
			count.tickAt = now
			Sfx.play("WeighTick")
		end
	end
	if share >= 1 then
		_count = nil
		local pending = mode.result
		if pending then
			afterCount(mode, pending, mode.token)
		end
	end
end

-- The mode ----------------------------------------------------------------------------------------

local function finishEnd(mode: Mode)
	if _mode ~= mode then
		return
	end
	_mode = nil
	if mode.scripted then
		local camera = workspace.CurrentCamera
		camera.CFrame = mode.returnTo
		camera.CameraType = Enum.CameraType.Custom
	end
	setControls(true)
	Hud.stepBack()
	ClientState.endMoment(MOMENT)
	hook(Attr.GameId, "")
	hook(Attr.RoundPhase, PHASE.None)
end

-- The end (A3): the pieces leave and the game hears finish; the character is released; the camera
-- eases back over Motion.EaseCamSeconds to the view it left, moved with the character; then the
-- controls, the chip and the moment return. immediate (a respawn) skips the ease.
local function endMode(mode: Mode, immediate: boolean)
	if mode.ending then
		if immediate then
			finishEnd(mode)
		end
		return
	end
	mode.ending = true
	_count = nil
	unbindInputs()
	clearControls(mode)
	_inputKind = 0
	release(mode)
	if not immediate then
		for _, pop in { _panelPop, _bigPop, _leavePop, _resultPop, _cuePop } :: { UIScale? } do
			if pop then
				Fx.tween(pop, "leave", { Scale = POP_LEAVE_TO })
			end
		end
	end
	task.delay(if immediate then 0 else Motion.LeaveSeconds, function()
		local now = _mode
		if now == nil or now == mode then
			hidePieces()
		end
	end)
	tell(mode.game, "finish", mode.game.handlers.finish, mode.round)
	local root = ClientState.root()
	local from = mode.rootAt
	mode.returnTo = if root and from then mode.saved + (root.Position - from) else mode.saved
	mode.camFrom = workspace.CurrentCamera.CFrame
	mode.endAt = os.clock() + Motion.EaseCamSeconds
	if immediate then
		finishEnd(mode)
	else
		task.delay(Motion.EaseCamSeconds, finishEnd, mode)
	end
end

-- The pieces come in Fair.PanelInSeconds after the camera starts its ease (handoff 2.1).
local function showPieces(mode: Mode, token: number)
	if not live(mode, token) then
		return
	end
	popIn(_panel, _panelPop, PANEL_POP_FROM)
	if mode.game.handlers.kind == KIND.Round and mode.phase ~= PHASE.Result then
		showControl(mode) -- Drop 5.1: the big button, or the Slider and its Cue
	end
	popIn(_leave, _leavePop, BUTTON_POP_FROM)
end

local function newPending(gameIndex: number): Pending
	return {
		gameIndex = gameIndex,
		mark = 0,
		newBest = false,
		place = 0,
		pennant = 0,
		punchHoles = 0,
		punchAdded = 0,
		showAt = math.huge,
		shown = false,
		spec = nil,
	}
end

local function roundOf(game: Game, roundId: number): Round
	return {
		gameId = game.id,
		gameIndex = game.index,
		roundId = roundId,
		kind = game.handlers.kind,
	}
end

-- A round begins in the mode: the mode's first, or Again's next.
local function beginRound(mode: Mode, round: Round)
	_token += 1
	mode.token = _token
	mode.round = round
	_lastRoundId = math.max(_lastRoundId, round.roundId)
	mode.phase = PHASE.None
	mode.goAt, mode.goClock, mode.strokes, mode.countdown = 0, 0, 0, 0
	mode.result = nil
	mode.resultUntil = 0
	mode.againAt, mode.againSent, mode.againFrom, mode.endedAt = 0, 0, 0, 0
	mode.againReadyAt, mode.cueLeft = 0, false
	mode.introBefore = ClientState.card().introDay
	_count = nil
	setVisible(_result, false)
	setVisible(_pennant, false)
	resultHook("")
	applyLayout(mode.game)
	-- Drop 5.1: the round's control starts fresh: the pedal up or the slider at Kite.StartNotch,
	-- which the first send repeats to the server, and the big button's face in the game's colour
	clearControls(mode)
	local control = controlOf(mode.game)
	_notch = Kite.StartNotch
	placeThumb()
	_inputKind, _inputValue = 0, 0
	_sentKind, _sentValue, _sentAt = 0, -1, -math.huge
	if control == CONTROL.Hold then
		_inputKind, _inputValue = PEDAL_KIND, PEDAL_UP
	elseif control == CONTROL.Slider then
		_inputKind, _inputValue = SLIDER_KIND, _notch
	end
	local face = _bigFace
	if face then
		face.BackgroundColor3 = Color3.fromHex(mode.game.row.colorHex)
	end
	hook(Attr.GameId, mode.game.id)
	hook(Attr.RoundPhase, PHASE.None)
	tell(mode.game, "begin", mode.game.handlers.begin, round)
end

local function enterMode(game: Game, start: Start?, round: Round)
	if _mode ~= nil then
		return
	end
	local camera = workspace.CurrentCamera
	local root = ClientState.root()
	local mode: Mode = {
		game = game,
		start = start,
		round = round,
		phase = PHASE.None,
		goAt = 0,
		goClock = 0,
		strokes = 0,
		lastStroke = 0,
		ringFrom = 0,
		splashUntil = 0,
		countdown = 0,
		cueLeft = false,
		scripted = false,
		camFrom = camera.CFrame,
		camAt = os.clock(),
		saved = camera.CFrame,
		rootAt = if root then root.Position else nil,
		pinned = false,
		introBefore = 0,
		result = nil,
		resultUntil = 0,
		againAt = 0,
		againReadyAt = 0,
		againSent = 0,
		againFrom = 0,
		endedAt = 0,
		ending = false,
		endAt = 0,
		returnTo = camera.CFrame,
		token = 0,
	}
	_mode = mode
	ClientState.beginMoment(MOMENT)
	Hud.stepAside()
	setControls(false)
	local humanoid = ClientState.humanoid()
	if humanoid then
		humanoid:Move(Vector3.zero)
	end
	bindInputs(game)
	Sfx.play("GameStart")
	beginRound(mode, round)
	task.delay(Fair.PanelInSeconds, showPieces, mode, mode.token)
end

-- A tap on the bubble's GameButton, E on the StartPrompt, or the test transport's "start".
local function startGame(game: Game, start: Start?)
	if _mode ~= nil or _starting ~= nil or not _open or ClientState.busy() then
		return
	end
	if not allowed(game, "canStart", game.handlers.canStart) then
		local button = _gameButton
		if button then
			Fx.wiggle(button, WIGGLE_DEGREES)
		end
		return
	end
	if game.handlers.kind == KIND.Local then
		enterMode(game, start, roundOf(game, 0))
		return
	end
	local current = ClientState.round()
	if current.gameId ~= "" then
		return -- the server still holds a round for this player: it ends first
	end
	if sendStart(game) then
		_starting = { game = game, start = start, sentAt = os.clock(), roundId = current.roundId }
	end
end

-- The bubble took an offer: the GameButton (and E, the mode's first button) starts the game; a
-- press on another of its buttons (Drop 5.1: the kite's LookButton) is the game's extra, after
-- which the bubble renders the offer's view again.
local function activate(taken: Offer, button: string)
	for _, start in _starts do
		if start.offer == taken then
			if button ~= "" and button ~= GAME_BUTTON then
				tell(start.game, "extra", start.game.handlers.extra, button)
				ActionBubble.refresh()
			else
				startGame(start.game, start)
			end
			return
		end
	end
end

-- Leave (x, Backspace, ButtonB): the round ends at once with no result; its DNF row is ignored
-- when it arrives (Fair_Leave's abandon).
function leave()
	local mode = _mode
	if mode == nil or mode.ending then
		return
	end
	if mode.game.handlers.kind == KIND.Round and ClientState.round().gameId == mode.game.id then
		sendLeave()
		_left[mode.game.index] = os.clock()
	end
	Sfx.play("UiClose")
	endMode(mode, false)
end

local function done()
	local mode = _mode
	if mode and not mode.ending then
		endMode(mode, false)
	end
end

-- The round trip to the server in seconds (0 when it cannot be read).
local function networkPing(): number
	local ok, ping = pcall(function(): number
		return localPlayer:GetNetworkPing()
	end)
	return if ok and ping == ping and ping >= 0 then ping else 0
end

-- Again: the result card leaves, and the next round is asked for once the game can start one and
-- the server holds no round for this player; the start's wait then holds as for a first start.
-- Drop 5.1 (review 244): a pinned rider is released onto the game's exit first, and the next
-- Fair_Start waits Fair.AgainAfterReleaseSeconds plus the round trip, so the server's reach check,
-- on its own copy of the root, finds the rider by the game's start (the pull's sled ends 50 studs
-- down its lane).
local function again()
	local mode = _mode
	if mode == nil or mode.ending or mode.game.handlers.kind ~= KIND.Round then
		return
	end
	local pending = mode.result
	if pending == nil or not pending.shown or mode.againAt > 0 then
		return
	end
	mode.againAt = os.clock()
	mode.resultUntil = 0
	_count = nil
	leaveOut(_result, _resultPop, mode.token)
	hook(Attr.RoundPhase, PHASE.None)
	if mode.pinned then
		release(mode)
		mode.againReadyAt = mode.againAt + Fair.AgainAfterReleaseSeconds + networkPing()
	end
end

local function tryAgain(mode: Mode, now: number)
	if mode.againAt == 0 or mode.ending then
		return
	end
	if mode.againSent > 0 then
		if now - mode.againSent > Fair.StartWaitSeconds then
			endMode(mode, false) -- not taken: the player starts again at the start
		end
		return
	end
	if now - mode.againAt > Fair.ResultTimeoutSeconds then
		endMode(mode, false)
		return
	end
	if now < mode.againReadyAt then
		return -- Drop 5.1 (review 244): the release onto the exit reaches the server first
	end
	local current = ClientState.round()
	if current.gameId ~= "" or not allowed(mode.game, "canStart", mode.game.handlers.canStart) then
		return
	end
	if sendStart(mode.game) then
		mode.againSent = now
		mode.againFrom = current.roundId
	end
end

-- FairRound and FairRoundId (section Fair): a start taken, a round the server ended, Again's next.
local function onRound()
	local current = ClientState.round()
	local mode = _mode
	if mode then
		if mode.ending or mode.game.handlers.kind ~= KIND.Round then
			return
		end
		local same = current.gameId == mode.game.id
		if same and mode.againSent > 0 and current.roundId > mode.againFrom then
			beginRound(mode, roundOf(mode.game, current.roundId))
			showControl(mode) -- Drop 5.1: the big button, or the Slider and its Cue
		elseif not same and mode.result == nil and mode.endedAt == 0 then
			mode.endedAt = os.clock() -- the server ended it: its result row may still be coming
		end
		return
	end
	local game = _games[current.gameId]
	if game == nil or game.handlers.kind ~= KIND.Round or current.roundId <= _lastRoundId then
		return
	end
	local starting = _starting
	if starting and starting.game == game and current.roundId > starting.roundId then
		_starting = nil
		enterMode(game, starting.start, roundOf(game, current.roundId))
	elseif ClientState.momentRunning() then
		-- a round taken after this client stopped waiting, while another moment runs: left
		_lastRoundId = current.roundId
		sendLeave()
		_left[game.index] = os.clock()
	else
		local found: Start? = nil
		for _, start in _starts do
			if start.game == game then
				found = start
			end
		end
		enterMode(game, found, roundOf(game, current.roundId))
	end
end

-- The shell's API for the game modules (step 3b) --------------------------------------------------

-- A game module registers its game once, at its init (FairClient starts FairPlay first). gameId is
-- a Content.FairGames id; a game that is not enabled is never offered.
function FairPlay.register(gameId: string, handlers: Handlers)
	local index = FairRules.gameIndex(gameId)
	assert(index > 0, "FairPlay: no Content.FairGames row " .. gameId)
	assert(_games[gameId] == nil, "FairPlay: " .. gameId .. " is registered twice")
	assert(
		handlers.kind == KIND.Round or handlers.kind == KIND.Local,
		"FairPlay: " .. gameId .. "'s kind is not Round or Local"
	)
	local layout = handlers.layout
		or (string.upper(string.sub(gameId, 1, 1)) .. string.sub(gameId, 2))
	_games[gameId] = {
		id = gameId,
		index = index,
		row = Content.FairGames[index],
		handlers = handlers,
		layout = layout,
	}
end

-- The game's phase (the RoundPhase hook): "Gathering", "Countdown" and "Playing" with goAt (GO's
-- server time), "Result" (the big button leaves; row 34 sets it too), "" between.
function FairPlay.setPhase(phase: string, goAt: number?)
	local mode = _mode
	if mode == nil or mode.ending then
		return
	end
	if goAt then
		mode.goAt = goAt
	end
	if mode.phase == phase then
		return
	end
	mode.phase = phase
	hook(Attr.RoundPhase, phase)
	if phase == PHASE.Playing then
		local since = if mode.goAt > 0 then math.max(0, ClientState.serverNow() - mode.goAt) else 0
		mode.goClock = os.clock() - since
		mode.ringFrom = mode.goClock
		mode.strokes = 0
	elseif phase == PHASE.Result then
		leaveControl(mode) -- Drop 5.1: the big button, or the Slider and its Cue
		clearControls(mode)
	elseif phase == PHASE.Gathering or phase == PHASE.Countdown then
		mode.countdown = 0
		local control = if controlOf(mode.game) == CONTROL.Slider then _slider else _big
		local inYet = os.clock() - mode.camAt >= Fair.PanelInSeconds
		if control and not control.Visible and inYet and mode.game.handlers.kind == KIND.Round then
			showControl(mode)
		end
	end
end

-- The panel header's Line: the round's goal ("Finish for a punch", the next pennant's mark).
function FairPlay.setLine(text: string)
	setText(_line, text)
end

-- A Local game's result card (GuessStand's "Guessed"), shown at once.
function FairPlay.showResult(spec: ResultSpec)
	local mode = _mode
	if mode == nil or mode.ending then
		return
	end
	local pending = mode.result
	if pending and pending.spec and pending.shown then
		pending.spec = spec
		setText(_resultMark, spec.mark)
		setText(_resultBest, spec.best or "")
		setVisible(_resultBest, (spec.best or "") ~= "")
		return
	end
	local fresh = newPending(mode.game.index)
	fresh.spec = spec
	mode.result = fresh
	FairPlay.setPhase(PHASE.Result)
	showResult(mode, fresh)
end

-- A Local game ends its mode (as Done does).
function FairPlay.finish()
	done()
end

-- The round the mode shows now, or nil.
function FairPlay.round(): Round?
	local mode = _mode
	return if mode and not mode.ending then mode.round else nil
end

-- The phase the game set ("" with no round).
function FairPlay.phase(): string
	local mode = _mode
	return if mode and not mode.ending then mode.phase else PHASE.None
end

-- GameGui, its Panel and a registered game's layout subframe (Panel.Regatta, Panel.Guess).
function FairPlay.gui(): ScreenGui?
	return _gui
end
function FairPlay.panel(): Frame?
	return _panel
end
function FairPlay.layout(gameId: string): Frame?
	local game = _games[gameId]
	return if game then layoutOf(game) else nil
end

-- Notify's rows ------------------------------------------------------------------------------------

-- Row 34 FairResult (a game index, b the mark, c 1 for a personal best, d the place).
function FairPlay.noteResult(gameIndex: number, mark: number, best: number, place: number)
	local leftAt = _left[gameIndex]
	if leftAt and os.clock() - leftAt < LEFT_IGNORE_SECONDS then
		_left[gameIndex] = nil
		return -- the DNF of a round left with x (the Game Master's step-2b note 6)
	end
	local mode = _mode
	if mode == nil or mode.ending or mode.game.index ~= gameIndex or mode.result ~= nil then
		return
	end
	if mode.game.handlers.kind ~= KIND.Round then
		return
	end
	local pending = newPending(gameIndex)
	pending.mark = math.max(0, math.floor(mark))
	pending.newBest = best == 1
	pending.place = ClientState.whole(place, 0, Regatta.Lanes) or 0
	pending.showAt = os.clock() + Fair.ResultAfterSeconds
	mode.result = pending
	mode.endedAt = 0
	FairPlay.setPhase(PHASE.Result)
	tell(
		mode.game,
		"result",
		mode.game.handlers.result,
		pending.mark,
		pending.newBest,
		pending.place
	)
end

-- Row 33 FairPennant (a game index, b tier 1-3, c coins): the result card's new pennant.
function FairPlay.notePennant(gameIndex: number, tier: number, _coins: number)
	local mode = _mode
	local pending = if mode then mode.result else nil
	if pending and pending.gameIndex == gameIndex and pending.spec == nil then
		local clamped = math.clamp(math.floor(tier), 0, PENNANT_TIERS)
		pending.pennant = math.max(pending.pennant, clamped)
	end
end

-- Row 31 FairPunch (a game index, b holes after, c holes added, d 1 when full): the punch line.
function FairPlay.notePunch(gameIndex: number, holes: number, added: number, _full: number)
	local mode = _mode
	local pending = if mode then mode.result else nil
	if pending and pending.gameIndex == gameIndex and pending.spec == nil then
		pending.punchHoles = math.max(0, math.floor(holes))
		pending.punchAdded = math.max(0, math.floor(added))
	end
end

-- Loop ----------------------------------------------------------------------------------------

local function setOpen(open: boolean)
	_open = open
	local gui = _gui
	if gui and gui.Enabled ~= open then
		gui.Enabled = open
	end
	if not open then
		_starting = nil
		local mode = _mode
		if mode then
			endMode(mode, false)
		end
	end
end

-- Every frame (FairClient's render steps, after the game modules, before Hud): the camera, the
-- pin, the big button and its ring (or the Slider's Cue and its key and stick steps), the Pedal or
-- Slider state's send, the result card's arrival and its count.
function FairPlay.onRender(_dt: number)
	local mode = _mode
	if mode == nil then
		return
	end
	local now = os.clock()
	renderCamera(mode, now)
	if mode.ending then
		return
	end
	renderPin(mode)
	if mode.game.handlers.kind == KIND.Round then
		renderBig(mode, now)
		if controlOf(mode.game) == CONTROL.Slider then
			stepSlider(now)
		end
		flushInput(now)
	end
	local pending = mode.result
	if pending and not pending.shown and now >= pending.showAt then
		showResult(mode, pending)
	end
	renderCount(mode, now)
end

-- Once per server second: the GameStart marks, a start the server did not take, a round it ended
-- with no result, the result's timeout and Again's start.
function FairPlay.onSecond()
	_marks = CollectionService:GetTagged(Content.Tags.GameStart)
	local now = os.clock()
	local starting = _starting
	if starting and now - starting.sentAt > Fair.StartWaitSeconds then
		_starting = nil
	end
	for index, at in _left do
		if now - at > LEFT_IGNORE_SECONDS then
			_left[index] = nil
		end
	end
	local mode = _mode
	if mode == nil or mode.ending then
		return
	end
	local orphaned = mode.endedAt > 0
		and mode.result == nil
		and now - mode.endedAt > Fair.ResultGraceSeconds
	local unanswered = mode.resultUntil > 0 and now > mode.resultUntil and mode.againAt == 0
	if orphaned or unanswered then
		endMode(mode, false) -- a round the server ended with no result, or a card nobody answered
	else
		tryAgain(mode, now)
	end
end

local function onTest(verb: unknown, value: unknown)
	if verb == TEST_VERBS.Tap then
		press()
	elseif verb == TEST_VERBS.Leave then
		leave()
	elseif verb == TEST_VERBS.Again then
		again()
	elseif verb == TEST_VERBS.Done then
		done()
	elseif verb == TEST_VERBS.Start then
		local found = offer()
		if found then
			activate(found, GAME_BUTTON)
		end
	elseif verb == TEST_VERBS.Down then
		setHold(TEST_HOLD, true) -- Drop 5.1: the pedal, as the BigButton holds it
	elseif verb == TEST_VERBS.Up then
		setHold(TEST_HOLD, false)
	elseif verb == TEST_VERBS.Slider then
		local notch = ClientState.whole(value, 0, Kite.Notches)
		if notch then
			setNotch(notch) -- Drop 5.1: the slider, as a drag sets it
		end
	end
end

local function readRing(ring: GuiObject)
	local function colorOf(name: string, fallback: Color3): Color3
		local value = ring:GetAttribute(name)
		return if typeof(value) == "Color3" then value else fallback
	end
	_ringFromScale = ClientState.finite(ring:GetAttribute("FromScale")) or ring.Size.X.Scale
	_ringToScale = ClientState.finite(ring:GetAttribute("ToScale")) or 1
	local stroke = _ringStroke
	local rest = if stroke then stroke.Color else Color3.new(1, 1, 1)
	_closingColor = colorOf("ClosingColor", rest)
	_goodColor = colorOf("GoodColor", rest)
	_splashColor = colorOf("SplashColor", rest)
end

function FairPlay.init(gui: ScreenGui, games: Folder)
	_gui = gui
	_fxGames = games
	local panel: Frame = ClientState.need(gui, "Panel", "Frame")
	_panel = panel
	_panelPop = ClientState.find(panel, "PopScale", "UIScale")
	_portrait = ClientState.find(panel, "Portrait", "ImageLabel")
	_title = ClientState.find(panel, "Title", "TextLabel")
	_line = ClientState.find(panel, "Line", "TextLabel")
	local big: GuiButton = ClientState.need(gui, "BigButton", "GuiButton")
	_big = big
	_bigPop = ClientState.find(big, "PopScale", "UIScale")
	_bigLabel = ClientState.find(big, "Label", "TextLabel")
	local face: GuiObject? = ClientState.find(big, "Face", "GuiObject")
	_bigFace = face
	_bigFaceRest = if face then face.BackgroundTransparency else 0
	local ring: GuiObject? = ClientState.find(big, "Ring", "GuiObject")
	_ring = ring
	_ringStroke = ClientState.find(ring, "Stroke", "UIStroke")
	if ring then
		readRing(ring)
	end
	local leaveButton: GuiButton = ClientState.need(gui, "LeaveButton", "GuiButton")
	_leave = leaveButton
	-- 243 #3: its PopScale, else ButtonFeel's PressScale (the engine applies one UIScale only)
	_leavePop = ClientState.find(leaveButton, "PopScale", "UIScale")
		or ClientState.find(leaveButton, "PressScale", "UIScale")
	-- Drop 5.1 (handoff 243b 2.4): the kite's Slider, its Thumb and Track, and its Cue
	local slider: GuiObject? = ClientState.find(gui, "Slider", "GuiObject")
	_slider = slider
	_thumb = ClientState.find(slider, "Thumb", "GuiObject")
	local track: GuiObject? = ClientState.find(slider, "Track", "GuiObject")
	local cue: GuiObject? = ClientState.find(slider, "Cue", "GuiObject")
	_cue = cue
	_cuePop = ClientState.find(cue, "PopScale", "UIScale")
	_cueLabel = ClientState.find(cue, "Label", "TextLabel")
	for _, piece in { _thumb, track } :: { GuiObject? } do
		if piece then
			piece.InputBegan:Connect(beginDrag)
		end
	end
	local result: Frame = ClientState.need(gui, "Result", "Frame")
	_result = result
	_resultPop = ClientState.find(result, "PopScale", "UIScale")
	_resultTitle = ClientState.find(result, "Title", "TextLabel")
	_resultMark = ClientState.find(result, "MarkLabel", "TextLabel")
	_resultBest = ClientState.find(result, "BestLabel", "TextLabel")
	_resultPlace = ClientState.find(result, "PlaceLabel", "TextLabel")
	_resultPunch = ClientState.find(result, "PunchLine", "TextLabel")
	local againButton: GuiButton? = ClientState.find(result, "AgainButton", "GuiButton")
	local doneButton: GuiButton? = ClientState.find(result, "DoneButton", "GuiButton")
	_againButton, _doneButton = againButton, doneButton
	local pennant: GuiObject? = ClientState.find(result, "Pennant", "GuiObject")
	_pennant = pennant
	_flag = ClientState.find(pennant, "Flag", "ImageLabel")
	for index = 1, PENNANT_TIERS do
		local star: GuiObject? = ClientState.find(pennant, "Star" .. index, "GuiObject")
		if star then
			table.insert(_stars, star)
		end
	end
	if pennant then
		_pennantHome = pennant.Position
	end
	for _, pair in { { againButton, "ResultAgain" }, { doneButton, "ResultDone" } } :: { { any } } do
		local words: TextLabel? = ClientState.find(pair[1], "Label", "TextLabel")
		if words then
			words.Text = ClientState.copy(pair[2])
		end
	end
	local bubble = ClientState.find(ClientState.guis().ActionGui, "Bubble", "Frame")
	local holder = ClientState.find(bubble, "Buttons", "Frame")
	_gameButton = ClientState.find(holder, "GameButton", "GuiObject")
	hidePieces()
	hook(Attr.GameId, "")
	hook(Attr.RoundPhase, PHASE.None)
	big.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
			pressDown(input) -- on the press, not the release: the stroke's timing is the tap's
		end
	end)
	leaveButton.Activated:Connect(leave)
	if againButton then
		againButton.Activated:Connect(again)
	end
	if doneButton then
		doneButton.Activated:Connect(done)
	end
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
			pressDown(input) -- a click in the world strokes (or holds the pedal) too (A3)
		end
	end)
	-- Drop 5.1: a touch or click that holds the pedal or drags the Thumb lets go wherever it ends;
	-- a drag follows its touch or the mouse; the right stick's Y steps the slider
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local kind = input.UserInputType
		local source: any = nil
		if kind == Enum.UserInputType.MouseButton1 then
			source = MOUSE_HOLD
		elseif kind == Enum.UserInputType.Touch then
			source = input
		end
		if source == nil then
			return
		end
		if _holds[source] then
			setHold(source, false)
		end
		if _drag == source then
			_drag = nil
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		local drag = _drag
		local mouseMove = input.UserInputType == Enum.UserInputType.MouseMovement
		if drag ~= nil and (input == drag or (drag == MOUSE_HOLD and mouseMove)) then
			dragTo(input.Position)
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			_stickY = input.Position.Y
		end
	end)
	localPlayer.CharacterAdded:Connect(function()
		local mode = _mode
		if mode == nil then
			return
		end
		if
			not mode.ending
			and mode.result == nil
			and ClientState.round().gameId == mode.game.id
		then
			sendLeave()
			_left[mode.game.index] = os.clock()
		end
		mode.pinned = false -- the new character stands where it spawned
		endMode(mode, true)
	end)
	ActionBubble.addProvider({
		offer = offer,
		activate = activate,
	})
	_marks = CollectionService:GetTagged(Content.Tags.GameStart)
	_lastRoundId = ClientState.round().roundId
	local Section = ClientState.Section
	ClientState.on(Section.Fair, onRound)
	ClientState.on(Section.FairShared, function()
		setOpen(ClientState.fairOpen())
	end)
	setOpen(ClientState.fairOpen())
	if RunService:IsStudio() then
		local event = Instance.new("BindableEvent")
		event.Name = TEST_EVENT
		event.Event:Connect(onTest)
		event.Parent = games
	end
end

return FairPlay
