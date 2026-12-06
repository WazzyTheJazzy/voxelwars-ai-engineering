--!strict
-- Regatta: the Pumpkin Regatta on this client (architecture-v2-drop5 A3, A4, Scripts Detail
-- "Client.Regatta", Data Flow; rebase 185 A4: the racers are the fair's named growers and people;
-- experience handoff 228b sections 2.2, 6, 8, 9 and 11; report 231a's SHELL API; reports 229b and
-- 229c, the server). It decides nothing: RegattaService owns the race, the lanes, the judge of
-- every stroke, the progress, the finish, the place and the mark; this module only draws them.
-- - FairPlay (kind "Round"): the offer while a start can be taken (the race Idle, or gathering
--   before GO with a free lane; rebase 185: no offer that cannot start, the dock board says why),
--   the bubble's "Next race in 0:05" while one gathers, the phases from GatherEndsAt and
--   RaceStartsAt (Gathering, Countdown with GO, Playing from GO, Result at the own finish or once
--   the race is done), the panel's line (LineBoats while gathering, then RaceGoalPunch, else the
--   next pennant's RaceGoalPennant), the pin (pose: the rider on its boat's RiderSeat while its
--   lane is in the race, nil once RaceState leaves Done), the release (exit: the lane's
--   Lane<k>Exit on the dock, facing the land, as RegattaService's backup release), the camera (the
--   dock's GameCamera, carried along the course with the own boat) and the boats for "2nd of 6".
-- - The boats (Workspace.ClientFx.Games.Regatta, client-local; within Fair.RenderWithinStuds of
--   the pond, or in a round): one per filled lane while a race gathers, runs or is done. The own
--   boat is a PumpkinBoat in the heaviest pumpkin's look (HeaviestCrop, HeaviestMutation, and the
--   look's FX on the hull), predicted from the strokes this client sent (FairRules.progressAt) and
--   eased toward the server's 5-Hz Lane<k>Progress; a racer's is its RacerBoat_<id>, drawn with
--   FairRules.racerProgress from RaceStartsAt; another player's is a PumpkinBoat in their look,
--   under their character while it rides its lane, else at their Lane<k>Progress. Every boat
--   floats at its draft and bobs, never goes backward, and stops with its centre on the course's
--   end; racers paddle at their pace's rhythm, riders on the beat while their boat moves. Every
--   moving part goes in one BulkMoveTo a frame.
-- - The judge's display (FairRules.strokeQuality of the sent gaps, display only; FairPlay draws
--   the ring): each stroke swings the own paddle by its kind, with PaddleSplash and WaterSplash at
--   the blade and, on a good one, the surge (the nose up, WaterSplash at the bow); a splash is a
--   short flick and a soft plop. "Steady!" pops after Regatta.SteadyStrokes good strokes in a row
--   and leaves after STEADY_SECONDS or at the next stroke that is not good. GO rings WeighOffBell
--   at the dock; the own finish plays Claps with Confetti at the banner, and the big button leaves.
-- - The panel (GameGui.Panel.Regatta): TimeLabel (the gather countdown, 3-2-1, the race clock, the
--   finish), PlaceLabel (the own place, popping on a change), Standings (a dot per filled lane at
--   its progress, in the racer's shirt or the player's pumpkin colour, the own one ringed) and
--   Steady.
-- - The dock board (Assets.Ui.DockBoard, cloned onto the dock's DockBoardAnchor): DockIdle, the
--   gathering's LineNextRace and LineBoats, DockRacing while a race runs; written when the race
--   state changes and once a second.
-- Everything shows only while ReplicatedStorage FairOpen is true and the Mill Pond carries the race
-- (RegattaService publishes RaceState), so a build published before the live switch draws and
-- offers nothing. Test hook: Boats (the boats drawn) on Workspace.ClientFx.Games.
-- Drop 5.1 (S4, report 239 sections 4.3-4.5; handoff 243b sections 1, 6 and 7): the cheer, only
-- while Balance.Fair.Drop51Open. An ActionBubble provider (mode Cheer, Bubble.OfferRank.Cheer)
-- offers the CheerButton to a spectator while the fair is open, the race is Racing after GO, and
-- the player holds a patch, has no lane and no round and stands within Regatta.CheerStuds of
-- PondCentre: Fair_Cheer's rules, mirrored for display (RegattaService judges). A press (the
-- button, or E and ButtonX on a client-local CheerPrompt that rides on the player, which
-- ActionBubble turns on only while the offer has the focus) is the one literal Fair_Cheer
-- FireServer site, the remote found without waiting; the button's Disc then dims for
-- RemoteCooldowns.Fair_Cheer plus the round trip (the server's limiter times arrivals), and a
-- press meanwhile sends nothing. Row 38 FairCheer
-- (Notify.register: a the cheerer's UserId, b this game's index) bursts CheerPuff over that
-- player's head with soft Claps there, within Fair.RenderWithinStuds of the camera. No words, no
-- name, nothing granted.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local ActionBubble = require(script.Parent.ActionBubble)
local ClientState = require(script.Parent.ClientState)
local FairPlay = require(script.Parent.FairPlay)
local Fx = require(script.Parent.Fx)
local Notify = require(script.Parent.Notify)
local Sfx = require(script.Parent.Sfx)

type Offer = ActionBubble.Offer
type OfferView = ActionBubble.OfferView
type Round = FairPlay.Round
type Stroke = FairRules.Stroke
type Crop = Content.Crop
type Mutation = Content.Mutation
type FairRacer = Content.FairRacer

-- A lane as the world-builder marked it on the dock.
type LaneMark = {
	start: Attachment, -- Lane<k>Start: the boat's centre at progress 0
	exit: Attachment?, -- Lane<k>Exit: where its rider is released on the dock
}

-- A lane of the race as the Mill Pond's attributes give it now.
type LaneView = { userId: number, racer: number, progress: number, finishDs: number }

-- The race as the Mill Pond's attributes give it now (published: RegattaService writes them).
type RaceView = {
	published: boolean,
	state: string,
	id: number,
	gatherEndsAt: number,
	startsAt: number,
	lanes: { LaneView },
}

-- How a lane's boat moves: the progress drawn, the paddle's swing and the surge.
type LaneMotion = {
	raceId: number, -- the race whose progress shown holds
	shown: number, -- studs along the course, never backward within a race
	risenAt: number, -- os.clock() its shown progress last rose
	swingAt: number, -- os.clock() of the paddle's last swing (-math.huge: at rest)
	swingShare: number, -- that swing's share of the full sweep
	swingFrom: number, -- the angle it started from, in degrees
	surgeAt: number, -- os.clock() of the last surge (-math.huge: none)
}

-- A boat model drawn for a lane, with its parts' places on its pivot.
type Boat = {
	occupant: number, -- the rider's UserId, or minus the racer's FairRacers index
	cropId: string, -- a player's look when the boat was painted ("" for a racer)
	mutationId: string,
	model: Model,
	parts: { BasePart },
	offsets: { CFrame },
	paddle: BasePart?,
	paddleOffset: CFrame, -- the paddle part from its grip (the template's pivot)
	grip: CFrame, -- the paddle's grip from the boat's pivot
	bow: Attachment?,
	blade: Attachment?,
}

-- The regatta round FairPlay's mode shows, from its begin to its finish.
type RoundState = {
	lane: number, -- the own lane (0 until it shows; kept after the race for exit)
	phase: string, -- the phase this module set last
	locked: boolean, -- the result shows: no other phase this round
	finished: boolean, -- the finish moment played
	boats: number, -- the boats in the race, for "2nd of 6"
	place: number, -- row 34's place (0 until it comes)
	streak: number, -- good strokes in a row
	camProgress: number, -- the camera's progress along the course, eased
	timeText: string,
}

-- Drop 5.1 (S4): the cheer's remote, once Main has made it.
type CheerRemote = { Fair_Cheer: RemoteEvent }

local Attr = Content.Attributes
local Fair = Balance.Fair
local Motion = Balance.Motion
local Tuning = Balance.Regatta
local StrokeKinds = FairRules.StrokeKinds

local GAME_ID = "regatta"
local ROUND_KIND = "Round" -- FairPlay's kind for a game whose round is the server's
local LAYOUT = "Regatta" -- GameGui.Panel.Regatta
local POND_PATH = { "GlasshouseGarden", "MillPond" }
local LANE_START_NAME, LANE_EXIT_NAME = "Lane%dStart", "Lane%dExit" -- the dock's lane marks
local CENTRE_NAME, CAMERA_NAME = "PondCentre", "GameCamera"
local START_NAME, BOARD_ANCHOR_NAME = "StartPromptAnchor", "DockBoardAnchor"
local BANNER_NAME, BANNER_PART = "FinishBanner", "Banner"
local ROOT_NAME = "HumanoidRootPart"
local LOWER_TORSO, HIP_RIG = "LowerTorso", "LeftHipRigAttachment" -- an R15 rider's hips
local STATE = table.freeze({
	Idle = "Idle",
	Gathering = "Gathering",
	Racing = "Racing",
	Done = "Done",
})
local PHASE = table.freeze({
	None = "",
	Gathering = "Gathering",
	Countdown = "Countdown",
	Playing = "Playing",
	Result = "Result",
})
local NO_USER, NO_RACER, NO_TIME = 0, 0, 0
local DS_PER_SECOND = 10 -- a regatta mark is in deciseconds (FairRules)
local PLACE_PREFIX = "Place" -- Copy.Place1 .. Place6
local FOLDER_NAME, BOAT_NAME = "Regatta", "Boat_Lane%d" -- under Workspace.ClientFx.Games
local ASSETS, GAMES_FOLDER, UI_FOLDER = "Assets", "Games", "Ui"
local BOAT_TEMPLATE, RACER_TEMPLATE, PADDLE_TEMPLATE = "PumpkinBoat", "RacerBoat_%s", "Paddle"
local BOARD_TEMPLATE = "DockBoard"
local BODY_NAME, FITTINGS_NAME = "Body", "Fittings"
local SEAT_NAME, GRIP_NAME, BOW_NAME, BLADE_NAME = "RiderSeat", "PaddleGrip", "Bow", "BladeTip"
local POP_NAME = "PopScale"
local HALF = 0.5
local BACK_OVERSHOOT = 1.70158 -- the standard Back easing (Fx's pop token is Back Out)
-- The boats (handoff 228b section 6; facts of the templates and their motion, not tunables):
local DRAFT_STUDS = 0.25 -- the base pivot under the surface (190 #1)
local BOB_STUDS = 0.15 -- the idle bob either way, a float token each way (never under -0.4)
local BOB_LANE_RADIANS = 1.1 -- between neighbouring lanes, so the boats never bob as one
local SURGE_DEGREES = 2 -- a good stroke lifts the nose (pop, then settle)
local LEAN_DEGREES = 25 -- the blade out over the side
local SWEEP_FROM_DEGREES, SWEEP_TO_DEGREES = 30, -40 -- a stroke sweeps from forward to back
local SWEEP_SECONDS, RECOVER_SECONDS = 0.35, 0.3
local SWING_SHARE: { [string]: number } = table.freeze({
	[StrokeKinds.Good] = 1,
	[StrokeKinds.Late] = 1,
	[StrokeKinds.Rushed] = 0.6, -- a rushed stroke's shorter swing
	[StrokeKinds.Splash] = 0.2, -- a splash's short flick
})
local BLADE_BURST: { [string]: number } = table.freeze({
	[StrokeKinds.Good] = 10,
	[StrokeKinds.Late] = 10,
	[StrokeKinds.Rushed] = 6,
})
local BOW_BURST = 8 -- the surge's WaterSplash at the bow
local FINISH_CONFETTI = 40 -- at the banner (A13: 40 at most)
local PLOP: Sfx.PlayOptions = { volume = 0.5, speed = 0.8 } -- a splash's soft plop
local LOOK_FX_PER_SECOND = 2 -- a look's FX on the hull, at most
-- The panel (handoff 228b section 2.2):
local STEADY_SECONDS = 1.5 -- "Steady!" holds this long
local STEADY_POP_FROM, POP_LEAVE_TO, PLACE_PEAK = 0.7, 0.9, 1.15
local OWN_DOT_HEIGHT, DOT_HEIGHT = 1.55, 1.15 -- a dot's height on the Standings strip
local OWN_DOT_Z, DOT_Z = 7, 5
-- Drop 5.1 (S4): the cheer (handoff 243b sections 1, 6 and 7)
local MODE_CHEER = "Cheer" -- ActionBubble's mode for the offer (Bubble.OfferRank.Cheer)
local MESSAGE_CHEER = "FairCheer" -- Ui_Notify row 38, registered with Notify
local CHEER_COPY = "ButtonCheer"
local CHEER_BUTTON, CHEER_DISC = "CheerButton", "Disc" -- ActionGui.Bubble.Buttons.CheerButton
local CHEER_SPOT, CHEER_PROMPT = "RegattaCheerSpot", "CheerPrompt" -- E's client-local prompt
local CHEER_DIM = 0.35 -- the Disc while a press waits out RemoteCooldowns.Fair_Cheer
local CHEER_LIFT = Vector3.new(0, 1.5, 0) -- the bubble beside the cheerer's head (from the root)
local CHEER_CLEAR_STUDS = 1.5 -- ... and clear of the avatar
local CHEER_PUFF = 12 -- CheerPuff's burst ...
local CHEER_PUFF_LIFT = Vector3.new(0, 2, 0) -- ... 2 studs over the cheerer's head
local CHEER_CLAPS: Sfx.PlayOptions = { volume = 0.5, minGap = Balance.Sfx.ClapsMinGapSeconds }
local HEAD_NAME = "Head"

local LEAN = CFrame.Angles(0, 0, math.rad(LEAN_DEGREES))
local STROKES_PER_COURSE = Tuning.CourseStuds / Tuning.StrokeStuds -- a racer strokes at pace / this

local localPlayer = Players.LocalPlayer

local Regatta = {}

local _initialized = false
local _open = false
local _games: Folder? = nil
local _folder: Folder? = nil
local _pond: Instance? = nil
local _lanes: { [number]: LaneMark } = {}
local _centre: Attachment? = nil
local _cameraMark: Attachment? = nil
local _startMark: Attachment? = nil
local _banner: BasePart? = nil
local _forward = Vector3.xAxis -- the course's way, flat (the lane starts face it)
local _halfSpacing = 0 -- half the nearest spacing of two lane starts
local _waterY = 0 -- the pond's surface (PondCentre)
local _boatTemplate: Model? = nil
local _paddleTemplate: BasePart? = nil
local _seat = CFrame.identity -- the PumpkinBoat's RiderSeat (the rider's hips) from its pivot
local _board: BillboardGui? = nil
local _boardTitle: TextLabel? = nil
local _boardCount: TextLabel? = nil
local _boardState = "" -- the race state the dock board was written for last
local _timeLabel: TextLabel? = nil
local _placeLabel: TextLabel? = nil
local _placePop: UIScale? = nil
local _dots: { [number]: GuiObject } = {}
local _rings: { [number]: GuiObject } = {}
local _steady: GuiObject? = nil
local _steadyPop: UIScale? = nil
local _steadyShown = false
local _steadyUntil = 0
local _steadyToken = 0
local _race: RaceView = {
	published = false,
	state = STATE.Idle,
	id = 0,
	gatherEndsAt = NO_TIME,
	startsAt = NO_TIME,
	lanes = {},
}
local _motion: { LaneMotion } = {}
local _boats: { [number]: Boat } = {}
local _round: RoundState? = nil
local _pose: CFrame? = nil
local _strokes: { Stroke } = {} -- the own strokes with headway, on the race clock
local _strokeRace = 0 -- the race they belong to
local _offset, _offsetTarget = 0, 0 -- the own boat's drift toward the server's progress
local _lastSample = -1 -- the own Lane<k>Progress seen last
local _ping = 0 -- the round trip to the server, seconds
local _bellRace = 0 -- the race whose GO rang here
local _boatsHook = -1
local _gameIndex = 0
local _moveParts: { BasePart } = {}
local _moveFrames: { CFrame } = {}
local _warned: { [string]: boolean } = {}
local _cheerOffer: Offer? = nil -- Drop 5.1 (S4): the reused offer and E's prompt on its spot
local _cheerSpot: Attachment? = nil
local _cheerRemote: CheerRemote? = nil
local _cheerDisc: GuiObject? = nil -- the CheerButton's Disc, dimmed while a press waits ...
local _cheerDiscRest = 0 -- ... from its own transparency
local _cheerReadyAt = 0 -- os.clock() a press sends again
local _cheerToken = 0

-- Small helpers -----------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("Regatta: " .. message)
	end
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

local function laneName(index: number, suffix: string): string
	return Attr.LanePrefix .. index .. suffix
end

local function flat(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- Seconds in words as the signs write them: "50" for a whole number, else one decimal.
local function secondsWords(seconds: number): string
	return if seconds % 1 == 0 then string.format("%d", seconds) else string.format("%.1f", seconds)
end

local function sineInOut(alpha: number): number
	return (1 - math.cos(math.pi * alpha)) / 2
end

local function quadOut(alpha: number): number
	return 1 - (1 - alpha) * (1 - alpha)
end

local function backOut(alpha: number): number
	local t = alpha - 1
	return t * t * ((BACK_OVERSHOOT + 1) * t + BACK_OVERSHOOT) + 1
end

-- The share of a frame's step toward a target for a smoothing of seconds.
local function follow(dt: number, seconds: number): number
	return 1 - math.exp(-dt / seconds)
end

local function assetFolder(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	return if assets then assets:FindFirstChild(name) else nil
end

-- The race ----------------------------------------------------------------------------------------

-- The Mill Pond's race attributes into _race (absent reads as no race: the fair closed, or the
-- regatta shut on the server).
local function readRace()
	local race = _race
	local pond = _pond
	local state = if pond then pond:GetAttribute(Attr.RaceState) else nil
	race.published = pond ~= nil and typeof(state) == "string"
	race.state = if typeof(state) == "string" then state else STATE.Idle
	for index = 1, Tuning.Lanes do
		local view = race.lanes[index]
		if pond and race.published then
			view.userId = ClientState.num(pond, laneName(index, Attr.UserId))
			view.racer = ClientState.num(pond, laneName(index, Attr.Racer))
			view.progress = ClientState.num(pond, laneName(index, Attr.Progress))
			view.finishDs = ClientState.num(pond, laneName(index, Attr.FinishDs))
		else
			view.userId, view.racer, view.progress, view.finishDs = NO_USER, NO_RACER, 0, 0
		end
	end
	if pond and race.published then
		race.id = ClientState.num(pond, Attr.RaceId)
		race.gatherEndsAt = ClientState.num(pond, Attr.GatherEndsAt)
		race.startsAt = ClientState.num(pond, Attr.RaceStartsAt)
	else
		race.id, race.gatherEndsAt, race.startsAt = 0, NO_TIME, NO_TIME
	end
end

-- A race with lanes: gathering, racing or done.
local function running(race: RaceView): boolean
	return race.published
		and (
			race.state == STATE.Gathering
			or race.state == STATE.Racing
			or race.state == STATE.Done
		)
end

local function filled(view: LaneView): boolean
	return view.userId ~= NO_USER or view.racer ~= NO_RACER
end

-- The local player's lane in the race now, 0 for none.
local function ownLane(race: RaceView): number
	if not running(race) then
		return 0
	end
	local me = localPlayer.UserId
	for index, view in race.lanes do
		if view.userId == me then
			return index
		end
	end
	return 0
end

local function boatsIn(race: RaceView): number
	local count = 0
	for _, view in race.lanes do
		if filled(view) then
			count += 1
		end
	end
	return count
end

local function playersIn(race: RaceView): number
	local count = 0
	for _, view in race.lanes do
		if view.userId ~= NO_USER then
			count += 1
		end
	end
	return count
end

-- Seconds since GO (0 before GO, or with no GO yet).
local function raceClock(race: RaceView, serverNow: number): number
	if race.startsAt <= NO_TIME then
		return 0
	end
	return math.max(0, serverNow - race.startsAt)
end

local function racerOf(view: LaneView): FairRacer?
	return ClientState.rowAt(Content.FairRacers, view.racer)
end

-- When a lane finished on the race clock (a racer at its published pace), or nil.
local function finishedAt(view: LaneView, clock: number): number?
	if view.finishDs > 0 then
		return view.finishDs / DS_PER_SECOND
	end
	local racer = racerOf(view)
	if racer and clock >= racer.paceSeconds then
		return racer.paceSeconds
	end
	return nil
end

-- Whether a start would be taken now (RegattaService.canStart's view, display only): no race, or
-- a gathering before GO with a free lane that this player has not joined.
local function startable(): boolean
	local race = _race
	if not _open or not race.published then
		return false
	elseif race.state == STATE.Idle then
		return true
	elseif race.state ~= STATE.Gathering then
		return false
	elseif race.startsAt > NO_TIME and ClientState.serverNow() >= race.startsAt then
		return false
	end
	return ownLane(race) == 0 and playersIn(race) < Tuning.Lanes
end

-- The bubble's line: the next race's start while one gathers; nil: FairPlay's (the punch or best).
local function offerLine(): string?
	local race = _race
	if not race.published or race.state ~= STATE.Gathering then
		return nil
	end
	local left = race.gatherEndsAt - ClientState.serverNow()
	if left <= 0 then
		return nil
	end
	return ClientState.copy("LineNextRace", { time = ClientState.formatClock(left) })
end

-- The panel's line (handoff 2.1): the boats while gathering, then the round's goal: the punch
-- while today's is open, else the next pennant's mark, else the best.
local function goalLine(race: RaceView): string
	if race.state == STATE.Gathering and race.startsAt <= NO_TIME then
		return ClientState.copy("LineBoats", { n = boatsIn(race) })
	end
	if not FairRules.isPunched(ClientState.card().punched, _gameIndex) then
		return ClientState.copy("RaceGoalPunch")
	end
	local fairGame = Content.FairGames[_gameIndex]
	local mark = if fairGame then fairGame.marks[ClientState.pennant(GAME_ID) + 1] else nil
	if mark then
		local words =
			string.format(Content.Text.MarkSeconds, secondsWords((mark + 1) / DS_PER_SECOND))
		return ClientState.copy("RaceGoalPennant", { time = words })
	end
	local best = ClientState.best(GAME_ID)
	local words = if best then FairRules.markText(_gameIndex, best) else ""
	if words == "" then
		return ClientState.copy("LinePunchedPlain")
	end
	return ClientState.copy("LinePunched", { mark = words })
end

-- The own boat's prediction ------------------------------------------------------------------------

local function resetPrediction(raceId: number)
	table.clear(_strokes)
	_strokeRace = raceId
	_offset, _offsetTarget = 0, 0
	_lastSample = -1
end

-- The own boat on the race clock: the strokes this client sent, judged on their sent gaps (the
-- server judges the same gaps on its arrival stamps, and a constant latency cancels out), plus
-- the drift toward the server's progress.
local function predicted(clock: number): number
	return FairRules.progressAt(_strokes, clock) + _offset
end

-- A new 5-Hz sample of the own Lane<k>Progress: the server's boat a round trip behind this
-- client's strokes. The drift eases toward the difference over one stroke's glide.
local function correct(sample: number, clock: number, dt: number)
	if sample ~= _lastSample then
		_lastSample = sample
		_offsetTarget = sample - FairRules.progressAt(_strokes, clock - _ping)
	end
	_offset += (_offsetTarget - _offset) * follow(dt, Tuning.StrokeGlideSeconds)
end

-- The rider and the paddles ------------------------------------------------------------------------

-- Studs from the rider's HumanoidRootPart down to its hips (the R15 rig's hip attachment; else
-- half the root's height), so the hips sit on the boat's RiderSeat whatever the avatar's size.
local function rootAboveHips(): number
	local root = ClientState.root()
	local character = localPlayer.Character
	if root == nil or character == nil then
		return 0
	end
	local lower = character:FindFirstChild(LOWER_TORSO)
	local hip = if lower then lower:FindFirstChild(HIP_RIG) else nil
	if hip and hip:IsA("Attachment") then
		return -root.CFrame:PointToObjectSpace(hip.WorldPosition).Y
	end
	return root.Size.Y * HALF
end

-- Another player's boat under its character: the boat's progress from the rider's place while the
-- rider is on its lane's water (within half the lanes' spacing of the course), else nil.
local function riderProgress(userId: number, mark: LaneMark): number?
	local player = Players:GetPlayerByUserId(userId)
	local character = if player then player.Character else nil
	local root = if character then character:FindFirstChild(ROOT_NAME) else nil
	if root == nil or not root:IsA("BasePart") or _halfSpacing <= 0 then
		return nil
	end
	local offset = flat(root.Position - mark.start.WorldPosition)
	local along = offset:Dot(_forward)
	local across = (offset - _forward * along).Magnitude
	if across > _halfSpacing or along < -_halfSpacing then
		return nil
	elseif along > Tuning.CourseStuds + _halfSpacing then
		return nil
	end
	return along + _seat.Position.Z -- the boat's centre is the seat's depth ahead of its rider
end

-- The paddle's sweep now (degrees about the boat's side axis; forward is positive).
local function sweepAngle(motion: LaneMotion, now: number): number
	local since = now - motion.swingAt
	local to = SWEEP_FROM_DEGREES + (SWEEP_TO_DEGREES - SWEEP_FROM_DEGREES) * motion.swingShare
	if since < 0 then
		return SWEEP_FROM_DEGREES
	elseif since < SWEEP_SECONDS then
		return motion.swingFrom + (to - motion.swingFrom) * sineInOut(since / SWEEP_SECONDS)
	end
	local back = since - SWEEP_SECONDS
	if back < RECOVER_SECONDS then
		return to + (SWEEP_FROM_DEGREES - to) * quadOut(back / RECOVER_SECONDS)
	end
	return SWEEP_FROM_DEGREES
end

local function swing(motion: LaneMotion, share: number, now: number)
	motion.swingFrom = sweepAngle(motion, now)
	motion.swingAt = now
	motion.swingShare = share
end

-- The nose's lift after a surge: up with pop, down with settle (0..1).
local function surgeShare(since: number): number
	if since < 0 then
		return 0
	elseif since < Motion.PopSeconds then
		return backOut(since / Motion.PopSeconds)
	end
	local down = since - Motion.PopSeconds
	if down < Motion.SettleSeconds then
		return 1 - quadOut(down / Motion.SettleSeconds)
	end
	return 0
end

-- A racer paddles at its pace's rhythm while it races; another rider on the beat while its boat
-- moves. The own paddle swings on the strokes this client sends (onStroke).
local function paddleRhythm(motion: LaneMotion, view: LaneView, clock: number, now: number)
	if motion.shown >= Tuning.CourseStuds then
		return
	end
	local racer = racerOf(view)
	local period, phase = 0, 0
	if racer then
		if clock <= 0 then
			return
		end
		period = racer.paceSeconds / STROKES_PER_COURSE
		phase = clock % period
	elseif now - motion.risenAt < Tuning.RingSeconds then
		period = Tuning.RingSeconds
		phase = now % period
	else
		return
	end
	motion.swingAt = now - phase
	motion.swingShare = 1
	motion.swingFrom = SWEEP_FROM_DEGREES
end

-- The boats ---------------------------------------------------------------------------------------

local function newMotion(): LaneMotion
	return {
		raceId = 0,
		shown = 0,
		risenAt = -math.huge,
		swingAt = -math.huge,
		swingShare = 1,
		swingFrom = SWEEP_FROM_DEGREES,
		surgeAt = -math.huge,
	}
end

-- The templates (ReplicatedStorage.Assets.Games), once they are there.
local function templates(): boolean
	if _boatTemplate and _paddleTemplate then
		return true
	end
	local games = assetFolder(GAMES_FOLDER)
	local boat: Model? = ClientState.find(games, BOAT_TEMPLATE, "Model")
	local paddle: BasePart? = ClientState.find(games, PADDLE_TEMPLATE, "BasePart")
	if boat == nil or paddle == nil then
		warnOnce(
			"templates",
			"ReplicatedStorage.Assets.Games has no PumpkinBoat or Paddle: no boats"
		)
		return false
	end
	local fittings = boat:FindFirstChild(FITTINGS_NAME)
	local seat = if fittings then fittings:FindFirstChild(SEAT_NAME) else nil
	if seat and seat:IsA("Attachment") then
		_seat = boat:GetPivot():ToObjectSpace(seat.WorldCFrame)
	else
		warnOnce("seat", "PumpkinBoat.Fittings.RiderSeat is missing: the rider sits at the pivot")
	end
	_boatTemplate, _paddleTemplate = boat, paddle
	return true
end

local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
end

-- A player's look from their Player attributes ("" for none).
local function lookIds(userId: number): (string, string)
	local player = Players:GetPlayerByUserId(userId)
	local cropId = if player then player:GetAttribute(Attr.HeaviestCrop) else nil
	local mutationId = if player then player:GetAttribute(Attr.HeaviestMutation) else nil
	return if typeof(cropId) == "string" then cropId else "",
		if typeof(mutationId) == "string" then mutationId else ""
end

local function releaseBoat(index: number)
	local boat = _boats[index]
	if boat then
		_boats[index] = nil
		boat.model:Destroy()
	end
end

local function releaseAll()
	for index in _boats do
		releaseBoat(index)
	end
end

-- A clone of template for lane index, its parts quiet and anchored, with a paddle at its grip.
local function cloneBoat(template: Model, index: number): Boat
	local model = template:Clone()
	model.Name = string.format(BOAT_NAME, index)
	local pivot = model:GetPivot()
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			quiet(item)
			table.insert(parts, item)
			table.insert(offsets, pivot:ToObjectSpace(item.CFrame))
		end
	end
	local fittings = model:FindFirstChild(FITTINGS_NAME)
	local grip = if fittings then fittings:FindFirstChild(GRIP_NAME) else nil
	local body = model:FindFirstChild(BODY_NAME)
	local bow = if body then body:FindFirstChild(BOW_NAME) else nil
	local boat: Boat = {
		occupant = 0,
		cropId = "",
		mutationId = "",
		model = model,
		parts = parts,
		offsets = offsets,
		paddle = nil,
		paddleOffset = CFrame.identity,
		grip = if grip and grip:IsA("Attachment")
			then pivot:ToObjectSpace(grip.WorldCFrame)
			else CFrame.identity,
		bow = if bow and bow:IsA("Attachment") then bow else nil,
		blade = nil,
	}
	local paddleTemplate = _paddleTemplate
	if paddleTemplate then
		local paddle = paddleTemplate:Clone()
		paddle.Name = PADDLE_TEMPLATE
		quiet(paddle)
		paddle.Parent = model
		local blade = paddle:FindFirstChild(BLADE_NAME)
		boat.paddle = paddle
		boat.paddleOffset = paddleTemplate:GetPivot():ToObjectSpace(paddleTemplate.CFrame)
		boat.blade = if blade and blade:IsA("Attachment") then blade else nil
	end
	return boat
end

-- The Standings dot's colour: the racer's shirt (FairFolk), or the player's pumpkin body.
local function paintDot(index: number, color: Color3?)
	local dot = _dots[index]
	if dot and color and dot.BackgroundColor3 ~= color then
		dot.BackgroundColor3 = color
	end
end

-- Lane index's boat for its occupant now: kept while the occupant and look hold, else made anew
-- (a racer's own RacerBoat, never repainted; a player's PumpkinBoat in their heaviest's look).
local function ensureBoat(index: number, view: LaneView): Boat?
	local cropId, mutationId = "", ""
	if view.racer == NO_RACER then
		cropId, mutationId = lookIds(view.userId)
	end
	local occupant = if view.racer ~= NO_RACER then -view.racer else view.userId
	local kept = _boats[index]
	if kept and kept.occupant == occupant then
		if kept.cropId == cropId and kept.mutationId == mutationId then
			return kept
		end
	end
	releaseBoat(index)
	local base = _boatTemplate
	local folder = _folder
	if base == nil or folder == nil then
		return nil
	end
	local racer = racerOf(view)
	local template: Model = base
	local crop: Crop? = Content.CropById[cropId]
	local mutation: Mutation? = Content.MutationById[mutationId]
	local dotColor: Color3? = nil
	if racer then
		local own: Model? = ClientState.find(
			assetFolder(GAMES_FOLDER),
			string.format(RACER_TEMPLATE, racer.id),
			"Model"
		)
		mutation = nil
		if own then
			template, crop = own, nil -- baked in the racer's crop, with the racer seated
		else
			crop = Content.CropById[racer.cropId]
		end
		local person = Content.FairFolkById[racer.id]
		local shirt = if person then person.shirtHex else nil
		dotColor = if shirt then Color3.fromHex(shirt) else nil
	elseif crop == nil then
		crop = Content.Crops[1]
	end
	local boat = cloneBoat(template, index)
	boat.occupant, boat.cropId, boat.mutationId = occupant, cropId, mutationId
	if crop then
		PumpkinLook.apply(boat.model, crop, mutation)
		if racer == nil then
			dotColor = PumpkinLook.colors(crop, mutation).body
		end
	end
	local body = boat.model:FindFirstChild(BODY_NAME)
	if mutation and mutation.fxKey ~= "" and body then
		Fx.attach(mutation.fxKey, body, nil, LOOK_FX_PER_SECOND)
	end
	paintDot(index, dotColor)
	boat.model.Parent = folder
	_boats[index] = boat
	return boat
end

-- The boat's pivot on lane mark at progress studs: at its draft on the surface, bow along the
-- course.
local function laneFrame(mark: LaneMark, studs: number): CFrame
	local origin = mark.start.WorldPosition
	local at = Vector3.new(origin.X, _waterY - DRAFT_STUDS, origin.Z) + _forward * studs
	return CFrame.lookAt(at, at + _forward)
end

-- The boat's frame now: its lane and progress, the bob on the server's clock (so a rider's own
-- client and every other draw the same bob) and the own surge.
local function boatFrame(
	index: number,
	motion: LaneMotion,
	mark: LaneMark,
	now: number,
	serverNow: number
): CFrame
	local phase = math.pi * serverNow / Motion.FloatSeconds + index * BOB_LANE_RADIANS
	local bob = BOB_STUDS * math.sin(phase)
	local lift = math.rad(SURGE_DEGREES) * surgeShare(now - motion.surgeAt)
	return laneFrame(mark, motion.shown) * CFrame.new(0, bob, 0) * CFrame.Angles(lift, 0, 0)
end

local function push(boat: Boat, frame: CFrame, sweepDegrees: number)
	for i, part in boat.parts do
		table.insert(_moveParts, part)
		table.insert(_moveFrames, frame * boat.offsets[i])
	end
	local paddle = boat.paddle
	if paddle then
		local turn = CFrame.Angles(math.rad(sweepDegrees), 0, 0) * LEAN
		table.insert(_moveParts, paddle)
		table.insert(_moveFrames, frame * boat.grip * turn * boat.paddleOffset)
	end
end

-- Where lane index's boat is drawn this frame, in studs along the course (before the never-back
-- rule): a finished lane at the course's end; a racer by its published pace; the own boat while
-- this client races it, predicted; any other player's under its rider, else at its Progress.
local function targetOf(
	index: number,
	view: LaneView,
	motion: LaneMotion,
	race: RaceView,
	own: number,
	clock: number,
	dt: number
): number
	local racer = racerOf(view)
	if racer then
		return FairRules.racerProgress(racer.paceSeconds, clock) -- to the end at its pace, no snap
	end
	if view.finishDs > 0 then
		return Tuning.CourseStuds
	end
	if _round and index == own and clock > 0 and race.state ~= STATE.Done then
		correct(view.progress, clock, dt)
		return predicted(clock)
	end
	local mark = _lanes[index]
	local rider = if mark then riderProgress(view.userId, mark) else nil
	if rider then
		return rider
	end
	return motion.shown + (view.progress - motion.shown) * follow(dt, Fair.PublishSeconds)
end

local function setBoatsHook(count: number)
	local games = _games
	if games and count ~= _boatsHook then
		_boatsHook = count
		ClientState.setHook(games, Attr.Boats, count)
	end
end

-- Every frame: each filled lane's progress, its boat and paddle (one BulkMoveTo), and the rider's
-- pin on the own boat's seat.
local function drawBoats(race: RaceView, serverNow: number, now: number, dt: number)
	local state = _round
	local own = ownLane(race)
	local clock = raceClock(race, serverNow)
	local centre = _centre
	local camera = workspace.CurrentCamera
	local near = centre ~= nil
		and (camera.CFrame.Position - centre.WorldPosition).Magnitude <= Fair.RenderWithinStuds
	local live = running(race)
	-- Drop 5.1 (review 234b #10, report 238): while the round's result shows after the race has
	-- left the pond, the own boat stays where it stopped, its rider on it and the race camera on it
	-- (unless a new race fills that lane)
	local kept = if state
			and state.locked
			and state.lane > 0
			and own ~= state.lane
		then state.lane
		else 0
	if kept > 0 and live and filled(race.lanes[kept]) then
		kept = 0
	end
	local drawing = (live and (near or state ~= nil) or kept > 0) and templates()
	table.clear(_moveParts)
	table.clear(_moveFrames)
	_pose = nil
	local count = 0
	for index = 1, Tuning.Lanes do
		local view = race.lanes[index]
		local mark = _lanes[index]
		local motion = _motion[index]
		if index == kept and mark then
			local frame = boatFrame(index, motion, mark, now, serverNow)
			_pose = frame * _seat * CFrame.new(0, rootAboveHips(), 0)
			local keptView: LaneView = {
				userId = localPlayer.UserId,
				racer = NO_RACER,
				progress = motion.shown,
				finishDs = 0,
			}
			local boat = if drawing then ensureBoat(index, keptView) else nil
			if boat then
				count += 1
				push(boat, frame, sweepAngle(motion, now))
			else
				releaseBoat(index)
			end
		elseif mark == nil or not live or not filled(view) then
			releaseBoat(index)
		else
			if motion.raceId ~= race.id then
				_motion[index] = newMotion()
				motion = _motion[index]
				motion.raceId = race.id
			end
			local target = targetOf(index, view, motion, race, own, clock, dt)
			local shown = math.clamp(math.max(motion.shown, target), 0, Tuning.CourseStuds)
			if shown > motion.shown then
				motion.risenAt = now
			end
			motion.shown = shown
			local frame = boatFrame(index, motion, mark, now, serverNow)
			if state and index == own then
				_pose = frame * _seat * CFrame.new(0, rootAboveHips(), 0)
			end
			local boat = if drawing then ensureBoat(index, view) else nil
			if boat then
				count += 1
				if not (state and index == own) then
					paddleRhythm(motion, view, clock, now)
				end
				push(boat, frame, sweepAngle(motion, now))
			else
				releaseBoat(index)
			end
		end
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	if state then
		local goal = if own > 0
			then _motion[own].shown
			elseif kept > 0 then _motion[kept].shown -- Drop 5.1 (234b #10): the camera stays
			else 0
		state.camProgress += (goal - state.camProgress) * follow(dt, Motion.EaseCamSeconds)
	end
	setBoatsHook(count)
end

-- GO rings the weigh-off bell at the dock, once a race, heard near the pond (never late).
local function ringGo(race: RaceView, serverNow: number, heard: boolean)
	if race.startsAt <= NO_TIME or race.id == _bellRace or serverNow < race.startsAt then
		return
	end
	_bellRace = race.id
	local mark = _startMark
	if heard and mark and serverNow - race.startsAt <= Fair.GoWordsSeconds then
		Sfx.playAt(
			"WeighOffBell",
			mark.WorldPosition,
			{ rollOff = Balance.Sfx.BellRollOffMaxStuds }
		)
	end
end

-- The panel's Steady --------------------------------------------------------------------------------

local function showSteady()
	local steady = _steady
	if steady == nil then
		return
	end
	_steadyToken += 1
	_steadyShown = true
	_steadyUntil = os.clock() + STEADY_SECONDS
	steady.Visible = true
	Fx.popIn(_steadyPop, STEADY_POP_FROM)
end

local function hideSteady(immediate: boolean)
	local steady = _steady
	if steady == nil or not _steadyShown then
		return
	end
	_steadyShown = false
	_steadyToken += 1
	local token = _steadyToken
	local pop = _steadyPop
	if immediate or pop == nil then
		steady.Visible = false
		if pop then
			pop.Scale = 1
		end
		return
	end
	Fx.tween(pop, "leave", { Scale = POP_LEAVE_TO })
	task.delay(Motion.LeaveSeconds, function()
		if _steadyToken == token then
			steady.Visible = false
			pop.Scale = 1
		end
	end)
end

-- The round ---------------------------------------------------------------------------------------

-- The own finish (A4, handoff 8): Claps, Confetti at the banner over the lane.
local function finishMoment(index: number)
	Sfx.play("Claps", { minGap = Balance.Sfx.ClapsMinGapSeconds })
	local mark = _lanes[index]
	if mark == nil then
		return
	end
	local finish = mark.start.WorldPosition + _forward * Tuning.CourseStuds
	local banner = _banner
	local height = if banner then banner.Position.Y else _waterY
	Fx.burst("Confetti", Vector3.new(finish.X, height, finish.Z), FINISH_CONFETTI)
end

-- The phase of the round's race for FairPlay (its big button and RoundPhase hook): Gathering, the
-- Countdown to GO, Playing from GO, and Result at the own finish or once the race is done. Once
-- Result shows (here or from row 34), no other phase is set this round.
local function updateRound(race: RaceView, serverNow: number)
	local state = _round
	if state == nil then
		return
	end
	local own = ownLane(race)
	if own > 0 then
		state.lane = own
		state.boats = math.max(state.boats, boatsIn(race))
		if _strokeRace ~= race.id then
			resetPrediction(race.id)
		end
		if race.lanes[own].finishDs > 0 and not state.finished then
			state.finished = true -- before the lock: row 34 may come first
			finishMoment(own)
		end
	end
	if FairPlay.phase() == PHASE.Result then
		state.locked = true
	end
	if state.locked or own == 0 then
		return
	end
	local view = race.lanes[own]
	local phase = PHASE.Gathering
	if view.finishDs > 0 or race.state == STATE.Done then
		phase = PHASE.Result
	elseif race.state == STATE.Racing then
		phase = PHASE.Playing
	elseif race.startsAt > NO_TIME then
		phase = if serverNow >= race.startsAt then PHASE.Playing else PHASE.Countdown
	end
	if phase ~= state.phase then
		state.phase = phase
		FairPlay.setPhase(phase, if race.startsAt > NO_TIME then race.startsAt else nil)
		FairPlay.setLine(goalLine(race))
		if phase == PHASE.Result then
			state.locked = true
			hideSteady(false)
		end
	end
end

-- The own place among the lanes now (display only; the server's place comes with row 34): every
-- lane that finished earlier, and before the own finish every lane finished or ahead.
local function ownPlace(race: RaceView, own: number, clock: number): number
	local mineAt = finishedAt(race.lanes[own], clock)
	local mine = _motion[own].shown
	local place = 1
	for index, view in race.lanes do
		if index ~= own and filled(view) then
			local theirs = finishedAt(view, clock)
			if mineAt then
				if theirs and theirs < mineAt then
					place += 1
				end
			elseif theirs or _motion[index].shown > mine then
				place += 1
			end
		end
	end
	return place
end

-- Every frame of the round: the panel's time, place, standings and Steady's hold.
local function drawPanel(race: RaceView, serverNow: number, now: number)
	local state = _round
	if state == nil then
		return
	end
	local own = ownLane(race)
	local view = if own > 0 then race.lanes[own] else nil
	local going = race.startsAt > NO_TIME and serverNow >= race.startsAt
	if view then
		if view.finishDs > 0 then
			state.timeText = FairRules.markText(_gameIndex, view.finishDs)
		elseif going then
			local seconds = math.min(serverNow - race.startsAt, Tuning.RaceMaxSeconds)
			state.timeText = ClientState.formatClock(math.floor(seconds))
		elseif race.startsAt > NO_TIME then
			state.timeText = string.format("%d", math.max(1, math.ceil(race.startsAt - serverNow)))
		else
			state.timeText = ClientState.formatClock(math.max(0, race.gatherEndsAt - serverNow))
		end
	end
	setText(_timeLabel, state.timeText)
	local place = state.place
	if view and going and place == 0 then
		place = ownPlace(race, own, raceClock(race, serverNow))
	end
	local placeText = if place > 0 and (going or state.place > 0)
		then ClientState.copy(PLACE_PREFIX .. place)
		else ""
	local label = _placeLabel
	if label and label.Text ~= placeText then
		label.Text = placeText
		if placeText ~= "" then
			Fx.bump(_placePop, PLACE_PEAK)
		end
	end
	for index = 1, Tuning.Lanes do
		local dot = _dots[index]
		local laneView = race.lanes[index]
		local on = filled(laneView)
		if view then
			setVisible(dot, on) -- after the race the strip keeps its last standings
		end
		if dot and view and on then
			local share = math.clamp(_motion[index].shown / Tuning.CourseStuds, 0, 1)
			local position = UDim2.new(share, 0, dot.Position.Y.Scale, dot.Position.Y.Offset)
			if dot.Position ~= position then
				dot.Position = position
			end
			local mine = index == own
			local size = UDim2.fromScale(0, if mine then OWN_DOT_HEIGHT else DOT_HEIGHT)
			if dot.Size ~= size then
				dot.Size = size
			end
			local z = if mine then OWN_DOT_Z else DOT_Z
			if dot.ZIndex ~= z then
				dot.ZIndex = z
			end
			setVisible(_rings[index], mine)
		end
	end
	if _steadyShown and now >= _steadyUntil then
		hideSteady(false)
	end
end

-- FairPlay's handlers -----------------------------------------------------------------------------

local function onBegin(_begun: Round)
	_round = {
		lane = 0,
		phase = PHASE.None,
		locked = false,
		finished = false,
		boats = 0,
		place = 0,
		streak = 0,
		camProgress = 0,
		timeText = "",
	}
	resetPrediction(0)
	hideSteady(true)
	setText(_timeLabel, "")
	setText(_placeLabel, "")
	for _, dot in _dots do
		setVisible(dot, false)
	end
end

local function onFinish(_ended: Round)
	_round = nil
	_pose = nil
	hideSteady(true)
end

-- A stroke FairPlay sent (its kind from FairRules.strokeQuality of the sent gap): kept for the
-- prediction when it has headway, and shown: the swing, the splash, the surge and Steady.
local function onStroke(kind: string, dt: number?)
	local state = _round
	local race = _race
	local own = ownLane(race)
	if state == nil or own == 0 or race.startsAt <= NO_TIME then
		return
	end
	local at = ClientState.serverNow() - race.startsAt
	if at < 0 then
		return
	end
	if _strokeRace ~= race.id then
		resetPrediction(race.id)
	end
	local quality = FairRules.strokeQuality(dt)
	if quality > 0 then
		table.insert(_strokes, { at = at, quality = quality })
	end
	local now = os.clock()
	local motion = _motion[own]
	swing(motion, SWING_SHARE[kind] or 1, now)
	local boat = _boats[own]
	local blade = if boat then boat.blade else nil
	local mark = _lanes[own]
	local tip = if blade
		then blade.WorldPosition
		elseif mark then laneFrame(mark, motion.shown).Position
		else nil
	local point = if tip then Vector3.new(tip.X, _waterY, tip.Z) else nil
	if kind == StrokeKinds.Splash then
		if point then
			Sfx.playAt("PaddleSplash", point, PLOP)
		end
		state.streak = 0
		hideSteady(false)
		return
	end
	if point then
		Sfx.playAt("PaddleSplash", point)
		Fx.burst("WaterSplash", point, BLADE_BURST[kind])
	end
	if kind ~= StrokeKinds.Good then
		state.streak = 0
		hideSteady(false)
		return
	end
	motion.surgeAt = now
	local bow = if boat then boat.bow else nil
	if bow then
		Fx.burst("WaterSplash", bow.WorldPosition, BOW_BURST)
	end
	state.streak += 1
	if state.streak % Tuning.SteadyStrokes == 0 then
		showSteady()
	end
end

-- Row 34 for the round (a DNF included): its place stands on the panel.
local function onResult(_mark: number, _newBest: boolean, place: number)
	local state = _round
	if state then
		state.place = place
		state.locked = true
	end
end

-- The pin: the rider on its boat's seat while its lane is in the race (nil releases it).
local function pose(): CFrame?
	return _pose
end

-- The release: the lane's exit on the dock, facing the land.
local function exitPoint(): CFrame?
	local state = _round
	local mark = if state then _lanes[state.lane] else nil
	local exit = if mark then mark.exit else nil
	if exit == nil then
		return nil
	end
	local at = exit.WorldPosition
	return CFrame.lookAt(at, at - _forward)
end

-- The race's camera: the dock's GameCamera, carried along the course with the own boat.
local function cameraNow(): CFrame?
	local state = _round
	local mark = _cameraMark
	if state == nil or mark == nil then
		return nil
	end
	return mark.WorldCFrame + _forward * state.camProgress
end

local function boatCount(): number
	local state = _round
	return if state then state.boats else 0
end

-- The world -----------------------------------------------------------------------------------------

local function find(root: Instance, name: string, className: string): any
	local found = root:FindFirstChild(name, true)
	return if found and found:IsA(className) then found else nil
end

-- The Mill Pond and its marks (once they are there; the world may still stream in).
local function resolvePond()
	local known = _pond
	if known and known.Parent then
		return
	end
	local pond = ClientState.mapChild(POND_PATH)
	_pond = pond
	if pond == nil then
		return
	end
	table.clear(_lanes)
	local missing: { string } = {}
	for index = 1, Tuning.Lanes do
		local start: Attachment? = find(pond, string.format(LANE_START_NAME, index), "Attachment")
		local exit: Attachment? = find(pond, string.format(LANE_EXIT_NAME, index), "Attachment")
		if start then
			_lanes[index] = { start = start, exit = exit }
		else
			table.insert(missing, tostring(index))
		end
	end
	if #missing > 0 then
		warnOnce("lanes", "the Mill Pond has no Lane" .. table.concat(missing, "/") .. "Start mark")
	end
	local spacing = math.huge
	for index, mark in _lanes do
		local look = flat(mark.start.WorldCFrame.LookVector)
		if look.Magnitude > 0 then
			_forward = look.Unit
		end
		for other, otherMark in _lanes do
			if other ~= index then
				local gap = (mark.start.WorldPosition - otherMark.start.WorldPosition).Magnitude
				spacing = math.min(spacing, gap)
			end
		end
	end
	_halfSpacing = if spacing < math.huge then spacing * HALF else 0
	_centre = find(pond, CENTRE_NAME, "Attachment")
	_cameraMark = find(pond, CAMERA_NAME, "Attachment")
	_startMark = find(pond, START_NAME, "Attachment")
	local banner = pond:FindFirstChild(BANNER_NAME)
	_banner = if banner then find(banner, BANNER_PART, "BasePart") else nil
	local centre = _centre
	if centre then
		_waterY = centre.WorldPosition.Y
	else
		warnOnce("centre", "the Mill Pond has no PondCentre mark: no boats")
	end
end

-- The dock board, cloned onto its anchor once both are there.
local function ensureBoard(): BillboardGui?
	local board = _board
	if board and board.Parent then
		return board
	end
	local pond = _pond
	local anchor = if pond then find(pond, BOARD_ANCHOR_NAME, "Attachment") else nil
	local template: BillboardGui? =
		ClientState.find(assetFolder(UI_FOLDER), BOARD_TEMPLATE, "BillboardGui")
	if anchor == nil or template == nil then
		return nil
	end
	local clone = template:Clone()
	clone.Name = BOARD_TEMPLATE
	clone.Enabled = false
	clone.Parent = anchor
	_board = clone
	_boardTitle = ClientState.find(clone, "TitleLabel", "TextLabel")
	_boardCount = ClientState.find(clone, "CountLabel", "TextLabel")
	return clone
end

-- The dock board's words (handoff 11): the next race and its boats while one gathers, "Race on!"
-- while one runs, "Race any time" with none; shown only while the fair is open and the race
-- published.
local function writeBoard(race: RaceView, serverNow: number)
	_boardState = race.state
	local board = ensureBoard()
	if board == nil then
		return
	end
	local on = _open and race.published
	if board.Enabled ~= on then
		board.Enabled = on
	end
	if not on then
		return
	end
	local paused = ClientState.fairShared().paused -- A9: no race starts in the finale's pause
	local title, count = ClientState.copy(if paused then "LinePaused" else "DockIdle"), ""
	if race.state == STATE.Gathering then
		local left = ClientState.formatClock(math.max(0, race.gatherEndsAt - serverNow))
		title = ClientState.copy("LineNextRace", { time = left })
		count = ClientState.copy("LineBoats", { n = boatsIn(race) })
	elseif race.state == STATE.Racing or race.state == STATE.Done then
		title = ClientState.copy("DockRacing")
		count = ClientState.copy("LineBoats", { n = boatsIn(race) })
	end
	setText(_boardTitle, title)
	setText(_boardCount, count)
	setVisible(_boardCount, count ~= "")
end

local function setOpen(open: boolean)
	_open = open
	if not open then
		releaseAll()
		_pose = nil
		hideSteady(true)
		setBoatsHook(0)
	end
	writeBoard(_race, ClientState.serverNow())
end

-- The panel's pieces (GameGui.Panel.Regatta); a missing piece is not drawn.
local function bindPanel()
	local layout: Frame? = FairPlay.layout(GAME_ID)
	if layout == nil then
		warnOnce("panel", "GameGui.Panel." .. LAYOUT .. " is missing: no regatta panel")
		return
	end
	_timeLabel = ClientState.find(layout, "TimeLabel", "TextLabel")
	local placeLabel: TextLabel? = ClientState.find(layout, "PlaceLabel", "TextLabel")
	_placeLabel = placeLabel
	if placeLabel then
		local pop: UIScale? = ClientState.find(placeLabel, POP_NAME, "UIScale")
		if pop == nil then
			local made = Instance.new("UIScale")
			made.Name = POP_NAME
			made.Parent = placeLabel
			pop = made
		end
		_placePop = pop
	end
	local standings = ClientState.find(layout, "Standings", "Frame")
	for index = 1, Tuning.Lanes do
		local dot: GuiObject? = ClientState.find(standings, "Lane" .. index, "GuiObject")
		if dot then
			_dots[index] = dot
			local ring: GuiObject? = ClientState.find(dot, "You", "GuiObject")
			if ring then
				_rings[index] = ring
			end
		end
	end
	local steady: GuiObject? = ClientState.find(layout, "Steady", "GuiObject")
	_steady = steady
	_steadyPop = ClientState.find(steady, POP_NAME, "UIScale")
	setText(ClientState.find(steady, "Label", "TextLabel"), ClientState.copy("RaceSteady"))
	setVisible(steady, false)
	setText(_timeLabel, "")
	setText(_placeLabel, "")
end

-- The cheer (Drop 5.1, S4) --------------------------------------------------------------------------

-- Fair_Cheer once Main has made it, found without waiting (ClientState.Remotes never lists a Fair_*
-- remote); nil before, and then nothing is sent.
local function cheerRemote(): CheerRemote?
	local cached = _cheerRemote
	if cached then
		return cached
	end
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote: RemoteEvent? = ClientState.find(folder, "Fair_Cheer", "RemoteEvent")
	if remote then
		_cheerRemote = { Fair_Cheer = remote }
	end
	return _cheerRemote
end

-- Whether a cheer would be taken now (Fair_Cheer's rules for display; RegattaService judges): the
-- fair open, the race Racing after GO, a patch held, no lane and no round, and the root within
-- Regatta.CheerStuds of PondCentre.
local function cheerable(root: BasePart): boolean
	local race, centre = _race, _centre
	if not _open or not race.published or centre == nil then
		return false
	elseif race.state ~= STATE.Racing or race.startsAt <= NO_TIME then
		return false
	elseif ClientState.serverNow() < race.startsAt or ownLane(race) ~= 0 then
		return false
	elseif ClientState.round().gameId ~= "" or ClientState.patchIndex() == 0 then
		return false
	end
	return (root.Position - centre.WorldPosition).Magnitude <= Tuning.CheerStuds
end

-- The cheer's offer while a cheer would be taken: the bubble beside the cheerer, and E's prompt
-- riding on them, so the engine always shows it while ActionBubble has it on (the offer's focus).
local function cheerOffer(): Offer?
	local offer, root, centre = _cheerOffer, ClientState.root(), _centre
	if
		offer == nil
		or root == nil
		or centre == nil
		or ClientState.busy()
		or not cheerable(root)
	then
		return nil
	end
	offer.distance = (root.Position - centre.WorldPosition).Magnitude
	offer.point = root.Position + CHEER_LIFT
	local spot = _cheerSpot
	if spot then
		spot.WorldPosition = root.Position
	end
	return offer
end

-- The CheerButton's Disc waits out a press's cooldown dimmed, then comes back.
local function dimCheer(seconds: number)
	local found = _cheerDisc
	if found == nil then
		return
	end
	local disc: GuiObject = found
	_cheerToken += 1
	local token = _cheerToken
	disc.BackgroundTransparency = CHEER_DIM
	task.delay(seconds, function()
		if _cheerToken == token then
			disc.BackgroundTransparency = _cheerDiscRest
		end
	end)
end

-- A press of the CheerButton, or E (ActionBubble's activate): the one Fair_Cheer FireServer site, at
-- most once per RemoteCooldowns.Fair_Cheer and only while a cheer would be taken.
local function cheer(_taken: Offer, _button: string)
	local remotes, root = cheerRemote(), ClientState.root()
	local now = os.clock()
	if remotes == nil or root == nil or now < _cheerReadyAt or not cheerable(root) then
		return
	end
	local cooldown = Balance.RemoteCooldowns.Fair_Cheer or Balance.RemoteCooldowns.Default
	-- the server's limiter times each press from its arrival, so the next one also waits the round
	-- trip: a press the frame the Disc comes back could otherwise land inside the 2 s and be lost
	cooldown += _ping
	_cheerReadyAt = now + cooldown
	remotes.Fair_Cheer:FireServer()
	dimCheer(cooldown)
end

-- Row 38 FairCheer (a the cheerer's UserId, b this game's index): CheerPuff over the cheerer's
-- head and soft Claps there, while that player is here and within Fair.RenderWithinStuds.
local function onCheer(a: number?, b: number?, _c: number?, _d: number?)
	local userId = ClientState.whole(a, -math.huge, math.huge)
	if userId == nil or b ~= _gameIndex or not _open then
		return
	end
	local player = Players:GetPlayerByUserId(userId)
	local character = if player then player.Character else nil
	local head = if character then character:FindFirstChild(HEAD_NAME) else nil
	if head == nil or not head:IsA("BasePart") then
		return
	end
	local at = head.Position
	if (workspace.CurrentCamera.CFrame.Position - at).Magnitude > Fair.RenderWithinStuds then
		return
	end
	Fx.burst("CheerPuff", at + CHEER_PUFF_LIFT, CHEER_PUFF)
	Sfx.playAt("Claps", at, CHEER_CLAPS)
end

-- The cheer's pieces (only while Drop 5.1 is open): E's client-local prompt (Style Custom, the
-- bubble its face; Enabled only by ActionBubble while the offer has the focus; never replicated)
-- on a spot that rides on the player, the reused offer, the CheerButton's Disc, the provider and
-- row 38.
local function bindCheer()
	local spot = Instance.new("Attachment")
	spot.Name = CHEER_SPOT
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = CHEER_PROMPT
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.HoldDuration = 0
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = Balance.Ui.PromptDistanceStuds
	prompt.ActionText = ClientState.copy(CHEER_COPY)
	prompt.Enabled = false
	prompt.Parent = spot
	spot.Parent = workspace.Terrain
	_cheerSpot = spot
	local view: OfferView = { label = ClientState.copy(CHEER_COPY) }
	_cheerOffer = {
		distance = math.huge,
		point = Vector3.zero,
		mode = MODE_CHEER,
		view = view,
		clearStuds = CHEER_CLEAR_STUDS,
		prompt = prompt,
	}
	local bubble = ClientState.find(ClientState.guis().ActionGui, "Bubble", "Frame")
	local button =
		ClientState.find(ClientState.find(bubble, "Buttons", "Frame"), CHEER_BUTTON, "GuiButton")
	local disc: GuiObject? = ClientState.find(button, CHEER_DISC, "GuiObject")
	_cheerDisc = disc
	_cheerDiscRest = if disc then disc.BackgroundTransparency else 0
	ActionBubble.addProvider({ offer = cheerOffer, activate = cheer })
	Notify.register(MESSAGE_CHEER, onCheer)
end

-- FairClient's slot ---------------------------------------------------------------------------------

-- Every frame (FairClient's render steps, before FairPlay, which asks pose and camera after it).
function Regatta.onRender(dt: number)
	if not _initialized then
		return
	end
	if not _open then
		_pose = nil
		return
	end
	local now = os.clock()
	local serverNow = ClientState.serverNow()
	readRace()
	local race = _race
	if race.state ~= _boardState then
		writeBoard(race, serverNow)
	end
	updateRound(race, serverNow)
	drawBoats(race, serverNow, now, dt)
	ringGo(race, serverNow, _round ~= nil or next(_boats) ~= nil)
	drawPanel(race, serverNow, now)
end

-- Once a server second: the pond (it may stream in), the round trip, the dock board, the line.
function Regatta.onSecond(_dt: number)
	if not _initialized then
		return
	end
	resolvePond()
	local ok, ping = pcall(function(): number
		return localPlayer:GetNetworkPing()
	end)
	_ping = if ok and ping == ping and ping >= 0 then ping else 0
	local race = _race
	writeBoard(race, ClientState.serverNow())
	local state = _round
	if state and not state.locked and state.phase ~= PHASE.None then
		FairPlay.setLine(goalLine(race))
	end
end

-- Registers the regatta with FairPlay and finds its pieces (FairClient starts it after FairPlay;
-- games is Workspace.ClientFx.Games).
function Regatta.init(games: Folder)
	if _initialized then
		return
	end
	_games = games
	_gameIndex = FairRules.gameIndex(GAME_ID)
	for index = 1, Tuning.Lanes do
		_race.lanes[index] = { userId = NO_USER, racer = NO_RACER, progress = 0, finishDs = 0 }
		_motion[index] = newMotion()
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = games
	_folder = folder
	FairPlay.register(GAME_ID, {
		kind = ROUND_KIND,
		button = "ButtonRace",
		words = { ready = "BigReady", go = "RaceGo", play = "BigPaddle" },
		layout = LAYOUT,
		offerable = startable,
		canStart = startable,
		line = offerLine,
		begin = onBegin,
		finish = onFinish,
		stroke = onStroke,
		pose = pose,
		exit = exitPoint,
		camera = cameraNow,
		boats = boatCount,
		result = onResult,
	})
	bindPanel()
	resolvePond()
	if Balance.Fair.Drop51Open == true then
		-- Drop 5.1 (S4): a missing piece leaves the cheer out with one warning, never the regatta
		local bound, problem = pcall(bindCheer)
		if not bound then
			warnOnce("cheer", "the cheer is left out: " .. tostring(problem))
		end
	end
	_initialized = true
	ClientState.on(ClientState.Section.FairShared, function()
		setOpen(ClientState.fairOpen())
	end)
	setOpen(ClientState.fairOpen())
end

return Regatta
