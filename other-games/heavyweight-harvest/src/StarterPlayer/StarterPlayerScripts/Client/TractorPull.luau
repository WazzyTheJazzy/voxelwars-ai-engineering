--!strict
-- TractorPull: the Tractor Pull on this client (architecture-v2-drop5 A3, A5; Drop 5.1: report 239
-- sections 4.2 and 6.6, report 239b ruling 1, review 244; experience handoff 243b sections 2.2,
-- 2.3, 2.5-2.7, 5 and 7). It decides nothing: TractorPullService owns the lanes, the pedal's
-- simulation, each pull's feet and wheel spins and the round's marks; this module draws them.
-- - FairPlay (kind "Round", control "Hold", layout "Pull"): offered while a lane is free
--   (Workspace.Map.Countryside.Near.PullLanes' Lane<k>UserId 0), worded "Pull", then "Ready",
--   "Pull!" and "Hold" on the big button; the phases from the own PullStartsAt (Countdown to each
--   pull's GO, Playing from it; FairPlay sets Result with row 34, and no phase follows); the pin
--   (pose: the rider on the own tractor copy's RiderSeat), the release (exit: the own lane's
--   Lane<k>Exit, facing away from the lane, the server's backup release's pose) and FairPlay's
--   camera (ChalkLines' GameCamera). The own lane is PullLane, since a start at a taken lane's
--   mark is moved to the nearest free lane. One rider release (review 244): the rider stays on the
--   own copy while the result card shows, and FairPlay releases it onto the exit at Done, Again or
--   the card's timeout; the server's backup release covers a client that never does.
-- - The dial (GameGui.Dial, report 239b ruling 1): the needle is the server's last sample
--   (PullNeedle at PullNeedleAt, with PullFt and PullStallUntil; before a pull's first sample, rest
--   at its GO) carried forward over this client's own pedal sends after it, each taking effect at
--   its send's server time plus half the round trip, on the pull's grid with FairRules.pullAdvance
--   (the server's rule and Pull.GraceShare), clamped to 0..1; the shown needle eases toward it over
--   Pull.NeedleEaseSeconds, the ease taking up only each new sample's jump (the carried motion
--   shows at once, so the dial never lags its own pedal), and the shown feet follow the same
--   carried pull, never backward. The wheel spin shows from PullStallUntil (the server's): the
--   Stall swirl sways at 2 Hz and its tyre spins, and WheelSpin and DirtPuff come from the rear
--   wheels. In the red the needle shakes a little (never a flash). The ticks: green inside
--   FairRules.greenBand(load, shown feet, 0), red from Pull.RedFrom, lit up to the needle.
-- - The lanes (Workspace.ClientFx.Games.TractorPull, client-local; within Fair.RenderWithinStuds
--   of the lanes, or in a round): for each busy lane its idle Tractor<k> and Sled<k> hide locally
--   (LocalTransparencyModifier) and a copy of Assets.Games PedalTractor and PullSled with the
--   pull's SledPumpkins in the rider's heaviest pumpkin's look (another rider's as one part, its
--   Body: report 243 #7) moves down the lane ft x Pull.StudsPerFt along the tractor's nose: the own
--   copy by the carried feet; another's under its rider while the rider sits in the lane, else at
--   its PullFt, smoothed. A pull's copy keeps its feet and load through the reset and comes back to
--   the line with the next pull's pumpkins at that pull's GO. A lane that frees keeps its copy
--   while its rider still sits on it (the result card holds the rider: review 234b #10), unless
--   another round takes the lane. On a stall the tractor sways (Motion.SwayDegrees, 2 Hz). Every
--   moving part goes in one BulkMoveTo a frame.
-- - The own pull's life: PedalCreak loops at the tractor while the pedal is held in a pull,
--   CartDust trails the moving sled, WeighOffBell rings at each GO, and a full pull (the server's
--   PullFt at Pull.FullPullFt) plays Ribbon with Confetti at the bunting's cord and bumps the card.
-- - The panel (GameGui.Panel.Pull): FeetLabel (the shown feet), PullLabel (PullCount: the pull, the
--   total and its pumpkins in words, report 243 #8) and GoalLabel (the punch while today's is open
--   and not yet pulled, else the next pennant's load, else the best).
-- Everything is dark while the pull's FairGames row is not enabled (Drop 5.1's switch): init
-- registers nothing and the steps return at once. Test hook: Pulls (the copies drawn) on
-- Workspace.ClientFx.Games.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local ClientState = require(script.Parent.ClientState)
local FairPlay = require(script.Parent.FairPlay)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Round = FairPlay.Round
type PullRun = FairRules.PullRun
type PedalEvent = FairRules.PedalEvent
type PullState = ClientState.PullState
type Crop = Content.Crop
type Mutation = Content.Mutation

-- A lane as the world-builder marked it: its GameStart mark, its exit, the idle tractor's and
-- sled's parts the copies stand in for, the frame the copies move from (the idle tractor's pivot,
-- its nose down the lane) and the idle sled's pivot.
type Lane = {
	start: Attachment,
	exit: Attachment?,
	idle: { BasePart },
	home: CFrame,
	sledHome: CFrame,
	hidden: boolean,
}

-- A copy drawn for a lane: its rider, the load and look it was built with, its parts and their
-- places on the lane's frame (the tractor's sway on a stall), and the feet shown for its pull.
type Copy = {
	userId: number,
	load: number,
	cropId: string,
	mutationId: string,
	own: boolean,
	model: Model,
	parts: { BasePart },
	offsets: { CFrame },
	sways: { boolean },
	body: BasePart?,
	sled: BasePart?,
	shown: number, -- feet drawn, never backward within a pull
	pullAt: number, -- the GO of the pull the shown feet and load belong to
}

-- The own round from FairPlay's begin to its finish.
type RoundState = {
	token: number,
	lane: number, -- the own lane (0 until known; kept after the round for the exit)
	phase: string, -- the phase this module set last
	locked: boolean, -- the result shows: no other phase this round
	bellAt: number, -- the GO the bell rang for
	fullAt: number, -- the GO whose full pull played its moment
	stallUntil: number, -- the wheel spin the effects played for
	achieved: number, -- the heaviest load pulled the whole way this round
	needle: number, -- the shown needle
	sample: Sample?, -- the server's sample the shown pull was carried from last frame
	offset: number, -- the shown needle's easing offset: a new sample's jump, decaying
	feetOffset: number, -- the same for the feet
	lastMoveAt: number, -- os.clock() the own copy last moved
}

-- A pedal change as the server takes it: its send's server time plus half the round trip.
type Change = { at: number, held: boolean }

-- The server's last word on the own pull (report 239b): the needle and the feet at a grid step's
-- server time, and the wheel spin's end; before the pull's first sample, rest at its GO.
type Sample = { at: number, needle: number, ft: number, stallUntil: number }

type Tick = { gui: GuiObject, value: number }

local Attr = Content.Attributes
local Fair = Balance.Fair
local Motion = Balance.Motion
local Pull = Balance.Pull

local GAME_ID = "pull"
local ROUND_KIND = "Round" -- FairPlay's kind for a game whose round is the server's
local CONTROL = "Hold" -- FairPlay's Hold control: the pedal
local LAYOUT = "Pull" -- GameGui.Panel.Pull
local PHASE = table.freeze({
	None = "",
	Countdown = "Countdown",
	Playing = "Playing",
	Result = "Result",
})
local LANES_PATH = { "Countryside", "Near", "PullLanes" } -- under Workspace.Map
local CHALK_NAME, BUNTING_NAME, CORD_NAME = "ChalkLines", "FullPullBunting", "Pennants"
local START_NAME, EXIT_NAME = "Lane%dStart", "Lane%dExit" -- ChalkLines' marks
local TRACTOR_NAME, SLED_NAME = "Tractor%d", "Sled%d" -- the idle tractor and sled of each lane
local ASSETS, GAMES_FOLDER = "Assets", "Games"
local TRACTOR_TEMPLATE, SLED_TEMPLATE, PUMPKIN_TEMPLATE = "PedalTractor", "PullSled", "SledPumpkin"
local BODY_NAME, WHEELS_NAME, RIBS_NAME, SLED_PART = "Body", "Wheels", "Ribs", "Sled"
local SEAT_NAME, SLOT_PREFIX = "RiderSeat", "Slot"
local FOLDER_NAME, COPY_NAME = "TractorPull", "Lane%d" -- under Workspace.ClientFx.Games
local ROOT_NAME = "HumanoidRootPart"
local LOWER_TORSO, HIP_RIG = "LowerTorso", "LeftHipRigAttachment" -- an R15 rider's hips
local VALUE_ATTRIBUTE = "Value" -- a dial tick's needle value at its centre (handoff 243b 2.3)
local POP_NAME = "PopScale"
local PEDAL_HELD = 1 -- Fair_Input's Pedal value while held
local NO_USER = 0
local HALF = 0.5
local MAX_SHARE = 1
local FEET_EPSILON = 1e-6 -- feet that are whole in decimals floor to it
local TAU = 2 * math.pi
-- The pull's presentation (handoff 243b 2.3, 2.5, 5 and 7; facts of the dial and its moments):
local NEEDLE_FROM_DEGREES, NEEDLE_SPAN_DEGREES = -90, 180 -- needle 0 points left, 1 right
local RED_SHAKE_DEGREES, RED_SHAKE_HZ = 1.5, 4 -- in the red the needle shakes, never flashes
local STALL_SWAY_DEGREES, STALL_SWAY_HZ = 8, 2 -- the wheel-spin swirl's sway
local TYRE_DEGREES_PER_SECOND = 540
local TRACTOR_SWAY_HZ = 2 -- the tractor's stall sway, Motion.SwayDegrees either way
local DIRT_PUFF = 8 -- DirtPuff at the rear wheels on a wheel spin
local FULL_CONFETTI = 12 -- a full pull's confetti at the bunting
local CARD_BUMP = 1.06 -- the card bumps on a full pull
local DUST_LINGER_SECONDS = 0.3 -- CartDust stays this long after the sled stops
local PREDICT_MAX_SECONDS = 1 -- the pull is carried at most this far past the server's sample
local ALONG_SLACK_STUDS = 2 -- a rider counts as in its lane this far before the line or past it

local localPlayer = Players.LocalPlayer

local TractorPull = {}

local _initialized = false
local _enabled = false -- the pull's FairGames row is enabled (Drop 5.1 open)
local _gameIndex = 0
local _games: Folder? = nil
local _folder: Folder? = nil
local _lanesFolder: Instance? = nil
local _centre: Vector3? = nil -- ChalkLines' centre: the render distance's
local _cord: BasePart? = nil -- the bunting's pennant cord (the full pull's confetti)
local _lanes: { [number]: Lane } = {}
local _halfSpacing = 0 -- half the nearest spacing of two lane starts
local _tractorTemplate: Model? = nil
local _sledTemplate: Model? = nil
local _pumpkinTemplate: Model? = nil
local _seat = CFrame.identity -- the RiderSeat (the rider's hips) from the tractor's pivot
local _rear = CFrame.identity -- the rear wheels' end from the tractor's pivot
local _copies: { [number]: Copy } = {}
local _round: RoundState? = nil
local _changes: { Change } = {}
local _heldDown = false
local _ping = 0 -- the round trip to the server, seconds
local _token = 0
local _pose: CFrame? = nil
local _creak: Sound? = nil
local _dust: Attachment? = nil
local _feetLabel: TextLabel? = nil
local _pullLabel: TextLabel? = nil
local _goalLabel: TextLabel? = nil
local _panelPop: UIScale? = nil
local _dial: GuiObject? = nil
local _needle: GuiObject? = nil
local _stall: GuiObject? = nil
local _tyre: GuiObject? = nil
local _ticks: { Tick } = {}
local _green, _red, _off = Color3.new(), Color3.new(), Color3.new()
local _unlit = 0
local _moveParts: { BasePart } = {}
local _moveFrames: { CFrame } = {}
local _pullsHook = -1
local _warned: { [string]: boolean } = {}

-- Small helpers -----------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("TractorPull: " .. message)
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

-- The share of a frame's step toward a target for a smoothing of seconds.
local function follow(dt: number, seconds: number): number
	return 1 - math.exp(-dt / seconds)
end

local function assetFolder(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	return if assets then assets:FindFirstChild(name) else nil
end

local function quiet(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
end

-- A rider's look from their Player attributes ("" for none).
local function lookIds(userId: number): (string, string)
	local player = Players:GetPlayerByUserId(userId)
	local cropId = if player then player:GetAttribute(Attr.HeaviestCrop) else nil
	local mutationId = if player then player:GetAttribute(Attr.HeaviestMutation) else nil
	return if typeof(cropId) == "string" then cropId else "",
		if typeof(mutationId) == "string" then mutationId else ""
end

-- Studs from the rider's HumanoidRootPart down to its hips (the R15 rig's hip attachment; else
-- half the root's height), so the hips sit on the tractor's RiderSeat whatever the avatar's size.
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

-- "1 pumpkin", "2 pumpkins" (the signs' words, report 243 #8).
local function pumpkinWords(load: number): string
	if load == 1 then
		return Content.Text.SignMarkLoad
	end
	return string.format(Content.Text.SignMarkLoads, ClientState.formatWhole(load))
end

-- The world and the templates ---------------------------------------------------------------------

-- The templates (ReplicatedStorage.Assets.Games), once they are there, with the tractor's seat
-- and rear wheels on its pivot.
local function templates(): boolean
	if _tractorTemplate and _sledTemplate and _pumpkinTemplate then
		return true
	end
	local games = assetFolder(GAMES_FOLDER)
	local tractor: Model? = ClientState.find(games, TRACTOR_TEMPLATE, "Model")
	local sled: Model? = ClientState.find(games, SLED_TEMPLATE, "Model")
	local pumpkin: Model? = ClientState.find(games, PUMPKIN_TEMPLATE, "Model")
	if tractor == nil or sled == nil or pumpkin == nil then
		warnOnce(
			"templates",
			"ReplicatedStorage.Assets.Games lacks PedalTractor, PullSled or SledPumpkin: no copies"
		)
		return false
	end
	local pivot = tractor:GetPivot()
	local body = tractor:FindFirstChild(BODY_NAME)
	local seat = if body then body:FindFirstChild(SEAT_NAME) else nil
	if seat and seat:IsA("Attachment") then
		_seat = pivot:ToObjectSpace(seat.WorldCFrame)
	else
		warnOnce("seat", "PedalTractor.Body.RiderSeat is missing: the rider sits at the pivot")
	end
	local wheels = tractor:FindFirstChild(WHEELS_NAME)
	if wheels and wheels:IsA("BasePart") then
		-- the wheels' back end (the nose is the pivot's front, -Z)
		_rear = pivot:ToObjectSpace(wheels.CFrame) * CFrame.new(0, 0, wheels.Size.Z * HALF)
	end
	_tractorTemplate, _sledTemplate, _pumpkinTemplate = tractor, sled, pumpkin
	return true
end

-- The lanes and their marks (once they are there; the world may still stream in).
local function resolveLanes()
	local known = _lanesFolder
	if known and known.Parent then
		return
	end
	local folder = ClientState.mapChild(LANES_PATH)
	_lanesFolder = folder
	table.clear(_lanes)
	if folder == nil then
		return
	end
	local chalk = folder:FindFirstChild(CHALK_NAME)
	_centre = if chalk and chalk:IsA("BasePart") then chalk.Position else nil
	local bunting = folder:FindFirstChild(BUNTING_NAME)
	_cord = ClientState.find(bunting, CORD_NAME, "BasePart")
	local missing: { string } = {}
	for lane = 1, Pull.Lanes do
		local start: Attachment? =
			ClientState.find(chalk, string.format(START_NAME, lane), "Attachment")
		local exit: Attachment? =
			ClientState.find(chalk, string.format(EXIT_NAME, lane), "Attachment")
		local tractor: Model? = ClientState.find(folder, string.format(TRACTOR_NAME, lane), "Model")
		local sled: Model? = ClientState.find(folder, string.format(SLED_NAME, lane), "Model")
		if start and tractor and sled then
			local idle: { BasePart } = {}
			for _, model in { tractor, sled } do
				for _, part in model:GetDescendants() do
					if part:IsA("BasePart") then
						table.insert(idle, part)
					end
				end
			end
			_lanes[lane] = {
				start = start,
				exit = exit,
				idle = idle,
				home = tractor:GetPivot(),
				sledHome = sled:GetPivot(),
				hidden = false,
			}
		else
			table.insert(missing, tostring(lane))
		end
	end
	if #missing > 0 then
		warnOnce(
			"lanes",
			"PullLanes lacks the marks or the idle tractor and sled of lane "
				.. table.concat(missing, "/")
		)
	end
	local spacing = math.huge
	for lane, mark in _lanes do
		for other, otherMark in _lanes do
			if other ~= lane then
				local gap = (mark.start.WorldPosition - otherMark.start.WorldPosition).Magnitude
				spacing = math.min(spacing, gap)
			end
		end
	end
	_halfSpacing = if spacing < math.huge then spacing * HALF else 0
end

-- The lane's frame with its copy's tractor ft feet down the lane, along the idle tractor's nose.
local function laneFrame(mark: Lane, feet: number): CFrame
	return mark.home + mark.home.LookVector * (feet * Pull.StudsPerFt)
end

-- The idle tractor and sled hide while a copy stands in for them.
local function hideIdle(mark: Lane, hidden: boolean)
	if mark.hidden == hidden then
		return
	end
	mark.hidden = hidden
	for _, part in mark.idle do
		part.LocalTransparencyModifier = if hidden then 1 else 0
	end
end

-- The copies --------------------------------------------------------------------------------------

local function stopCreak()
	local creak = _creak
	if creak then
		_creak = nil
		Sfx.stop(creak)
	end
end

local function stopDust()
	local dust = _dust
	if dust then
		_dust = nil
		Fx.release(dust)
	end
end

local function releaseCopy(lane: number)
	local copy = _copies[lane]
	if copy == nil then
		return
	end
	_copies[lane] = nil
	if copy.own then
		stopCreak()
		stopDust()
	end
	copy.model:Destroy()
end

-- A copy for lane: the tractor and the sled at the lane's homes and load pumpkins on the sled's
-- slots in the rider's heaviest pumpkin's look (another rider's as their Body alone, report 243
-- #7), every part quiet, each part's place kept on the lane's frame.
local function buildCopy(
	lane: number,
	mark: Lane,
	userId: number,
	load: number,
	own: boolean
): Copy?
	local tractorTemplate, sledTemplate = _tractorTemplate, _sledTemplate
	local pumpkinTemplate, folder = _pumpkinTemplate, _folder
	if tractorTemplate == nil or sledTemplate == nil or pumpkinTemplate == nil or folder == nil then
		return nil
	end
	local cropId, mutationId = lookIds(userId)
	local crop: Crop? = Content.CropById[cropId] or Content.Crops[1]
	local mutation: Mutation? = Content.MutationById[mutationId]
	local model = Instance.new("Model")
	model.Name = string.format(COPY_NAME, lane)
	local tractor = tractorTemplate:Clone()
	tractor:PivotTo(mark.home)
	tractor.Parent = model
	local sled = sledTemplate:Clone()
	sled:PivotTo(mark.sledHome)
	sled.Parent = model
	local sledPart = sled:FindFirstChild(SLED_PART)
	for slot = 1, math.clamp(load, 0, Pull.Pulls) do
		local mount = if sledPart then sledPart:FindFirstChild(SLOT_PREFIX .. slot) else nil
		if mount and mount:IsA("Attachment") then
			local pumpkin = pumpkinTemplate:Clone()
			local ribs = pumpkin:FindFirstChild(RIBS_NAME)
			if ribs and not own then
				ribs:Destroy()
			end
			if crop then
				PumpkinLook.apply(pumpkin, crop, mutation)
			end
			pumpkin:PivotTo(mount.WorldCFrame)
			pumpkin.Parent = model
		end
	end
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	local sways: { boolean } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			quiet(item)
			table.insert(parts, item)
			table.insert(offsets, mark.home:ToObjectSpace(item.CFrame))
			table.insert(sways, item:IsDescendantOf(tractor))
		end
	end
	local body = tractor:FindFirstChild(BODY_NAME)
	model.Parent = folder
	return {
		userId = userId,
		load = load,
		cropId = cropId,
		mutationId = mutationId,
		own = own,
		model = model,
		parts = parts,
		offsets = offsets,
		sways = sways,
		body = if body and body:IsA("BasePart") then body else nil,
		sled = if sledPart and sledPart:IsA("BasePart") then sledPart else nil,
		shown = 0,
		pullAt = 0,
	}
end

-- Lane's copy for its rider and load now: kept while the rider, the load and the look hold, else
-- built anew.
local function ensureCopy(lane: number, mark: Lane, userId: number, load: number): Copy?
	local kept = _copies[lane]
	if kept and kept.userId == userId and kept.load == load then
		local cropId, mutationId = lookIds(userId)
		if kept.cropId == cropId and kept.mutationId == mutationId then
			return kept
		end
	end
	releaseCopy(lane)
	local copy = buildCopy(lane, mark, userId, load, userId == localPlayer.UserId)
	_copies[lane] = copy
	return copy
end

local function releaseAll()
	for lane in _copies do
		releaseCopy(lane)
	end
	for _, mark in _lanes do
		hideIdle(mark, false)
	end
end

-- The copy's parts this frame: the lane's frame at its feet, the tractor's parts sway on a stall.
local function push(copy: Copy, frame: CFrame, sway: CFrame)
	local swayed = frame * sway
	for index, part in copy.parts do
		table.insert(_moveParts, part)
		table.insert(
			_moveFrames,
			(if copy.sways[index] then swayed else frame) * copy.offsets[index]
		)
	end
end

-- The lanes' rounds -------------------------------------------------------------------------------

-- The lane's round as published: its player and their pull, when PullLanes names a player whose
-- PullLane is that lane (a Studio ghost and a free lane have none).
local function occupant(lane: number): (Player?, PullState?)
	local folder = _lanesFolder
	local userId = if folder
		then folder:GetAttribute(Attr.LanePrefix .. lane .. Attr.UserId)
		else nil
	if typeof(userId) ~= "number" or userId <= NO_USER then
		return nil, nil
	end
	local player = Players:GetPlayerByUserId(userId)
	if player == nil then
		return nil, nil
	end
	local pull = ClientState.pull(player)
	if pull.lane ~= lane then
		return nil, nil
	end
	return player, pull
end

-- Feet down the lane under a rider sitting in it (its root along the lane from the seat's place at
-- the line, flat), or nil when the rider is not in the lane.
local function riderFeet(player: Player, mark: Lane): number?
	local character = player.Character
	local root = if character then character:FindFirstChild(ROOT_NAME) else nil
	if root == nil or not root:IsA("BasePart") or _halfSpacing <= 0 then
		return nil
	end
	local look = mark.home.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z).Unit
	local offset = root.Position - (mark.home * _seat).Position
	local flat = Vector3.new(offset.X, 0, offset.Z)
	local along = flat:Dot(flatLook)
	local across = (flat - flatLook * along).Magnitude
	local studs = Pull.FullPullFt * Pull.StudsPerFt
	if across > _halfSpacing or along < -ALONG_SLACK_STUDS or along > studs + ALONG_SLACK_STUDS then
		return nil
	end
	return math.clamp(along, 0, studs) / Pull.StudsPerFt
end

-- The pedal as the server had it at server time t (the own sends' changes; up before the first).
local function heldAt(t: number): boolean
	local held = false
	for _, change in _changes do
		if change.at > t then
			break
		end
		held = change.held
	end
	return held
end

-- Report 239b ruling 1: the server's last sample of the own pull (PullNeedle and PullFt at
-- PullNeedleAt, the wheel spin from PullStallUntil; before its first sample, rest at its GO).
local function sampleOf(pull: PullState): Sample
	if pull.needleAt >= pull.startsAt then
		return {
			at = pull.needleAt,
			needle = pull.needle,
			ft = pull.ft,
			stallUntil = pull.stallUntil,
		}
	end
	return { at = pull.startsAt, needle = 0, ft = 0, stallUntil = pull.stallUntil }
end

-- Report 239b ruling 1: the own pull now (its needle and feet), carried from a sample over this
-- client's own pedal changes after it, on the pull's grid with FairRules.pullAdvance, at most
-- PREDICT_MAX_SECONDS past the sample; the needle carried on to now with needleAfter and clamped
-- to 0..1.
local function carry(sample: Sample, pull: PullState, serverNow: number): (number, number)
	local fromAt, needle, feet = sample.at, sample.needle, sample.ft
	local events: { PedalEvent } = {}
	for _, change in _changes do
		if change.at > fromAt then
			table.insert(events, { at = change.at - pull.startsAt, held = change.held })
		end
	end
	local untilAt = math.min(serverNow, fromAt + PREDICT_MAX_SECONDS)
	local toStep =
		math.min(FairRules.pullSteps(), math.floor((untilAt - pull.startsAt) / Pull.StepSeconds))
	local run: PullRun = {
		state = {
			load = math.max(pull.load, 1),
			needle = needle,
			ft = feet,
			redFor = 0,
			stallLeft = math.max(0, sample.stallUntil - fromAt),
			full = feet >= Pull.FullPullFt,
		},
		step = math.max(0, math.floor((fromAt - pull.startsAt) / Pull.StepSeconds + HALF)),
		held = heldAt(fromAt),
		cursor = 1,
		spins = 0,
		stallUntil = 0,
	}
	local after = FairRules.pullAdvance(run, events, toStep, Pull.GraceShare)
	local stepAt = pull.startsAt + after.step * Pull.StepSeconds
	local now = FairRules.needleAfter(after.state.needle, heldAt(untilAt), untilAt - stepAt)
	return math.clamp(now, 0, MAX_SHARE), after.state.ft
end

-- The own panel and dial --------------------------------------------------------------------------

-- The round's goal (handoff 243b 2.2): the punch while today's is open and not yet pulled in this
-- round, else the next pennant's load, else the best.
local function goalLine(achieved: number): string
	local punched = FairRules.isPunched(ClientState.card().punched, _gameIndex)
	if not punched and achieved < 1 then
		return ClientState.copy("PullGoalPunch")
	end
	local tier = math.max(ClientState.pennant(GAME_ID), achieved)
	if tier < Pull.Pulls then
		return ClientState.copy("PullGoalPennant", { n = tier + 1 })
	end
	local best = ClientState.best(GAME_ID)
	local words = if best then FairRules.markText(_gameIndex, best) else ""
	if words == "" then
		return ClientState.copy("LinePunchedPlain")
	end
	return ClientState.copy("LinePunched", { mark = words })
end

-- Every frame of the own round: the needle (with its shake in the red), the ticks (on change), the
-- stall's swirl and tyre, and the panel's words.
local function renderDial(
	state: RoundState,
	copy: Copy,
	stallUntil: number,
	serverNow: number,
	dt: number
)
	local now = os.clock()
	local needle = _needle
	if needle then
		local rotation = NEEDLE_FROM_DEGREES + NEEDLE_SPAN_DEGREES * state.needle
		if state.needle >= Pull.RedFrom then
			rotation += RED_SHAKE_DEGREES * math.sin(now * TAU * RED_SHAKE_HZ)
		end
		needle.Rotation = rotation
	end
	local low, high = FairRules.greenBand(math.max(copy.load, 1), copy.shown, 0)
	for _, tick in _ticks do
		local value = tick.value
		local color = if value >= Pull.RedFrom
			then _red
			elseif value >= low and value <= high then _green
			else _off
		local transparency = if value <= state.needle then 0 else _unlit
		if tick.gui.BackgroundColor3 ~= color then
			tick.gui.BackgroundColor3 = color
		end
		if tick.gui.BackgroundTransparency ~= transparency then
			tick.gui.BackgroundTransparency = transparency
		end
	end
	local stall = _stall
	local spinning = serverNow < stallUntil
	setVisible(stall, spinning)
	if stall and spinning then
		stall.Rotation = STALL_SWAY_DEGREES * math.sin(now * TAU * STALL_SWAY_HZ)
		local tyre = _tyre
		if tyre then
			tyre.Rotation = (tyre.Rotation + TYRE_DEGREES_PER_SECOND * dt) % 360
		end
	end
	setText(_feetLabel, FairRules.markText(_gameIndex, math.floor(copy.shown + FEET_EPSILON)))
	setText(
		_pullLabel,
		ClientState.copy(
			"PullCount",
			{ n = copy.load, total = Pull.Pulls, pumpkins = pumpkinWords(copy.load) }
		)
	)
end

-- The own pull's moments: the bell at each GO, a wheel spin's sound and dust, a full pull's ribbon,
-- confetti and the card's bump, the creak while the pedal is held in a pull, the dust behind a
-- moving sled.
local function ownMoments(
	state: RoundState,
	mark: Lane,
	copy: Copy,
	pull: PullState,
	serverNow: number
)
	local now = os.clock()
	local going = serverNow >= pull.startsAt and copy.pullAt == pull.startsAt
	if going and state.bellAt ~= pull.startsAt then
		state.bellAt = pull.startsAt
		if serverNow - pull.startsAt <= Fair.GoWordsSeconds then
			Sfx.playAt(
				"WeighOffBell",
				mark.start.WorldPosition,
				{ rollOff = Balance.Sfx.BellRollOffMaxStuds }
			)
		end
	end
	if pull.stallUntil ~= state.stallUntil then
		state.stallUntil = pull.stallUntil
		if pull.stallUntil > serverNow then
			local rear = (laneFrame(mark, copy.shown) * _rear).Position
			Sfx.playAt("WheelSpin", rear)
			Fx.burst("DirtPuff", rear, DIRT_PUFF)
		end
	end
	local full = pull.ft >= Pull.FullPullFt and pull.needleAt >= copy.pullAt
	if full and state.fullAt ~= copy.pullAt then
		state.fullAt = copy.pullAt
		state.achieved = math.max(state.achieved, copy.load)
		Sfx.play("Ribbon")
		local cord = _cord
		if cord then
			local over = Vector3.new(cord.Position.X, cord.Position.Y, mark.start.WorldPosition.Z)
			Fx.burst("Confetti", over, FULL_CONFETTI)
		end
		Fx.bump(_panelPop, CARD_BUMP)
		setText(_goalLabel, goalLine(state.achieved))
	end
	local body = copy.body
	local creaking = _heldDown and going and state.phase == PHASE.Playing and body ~= nil
	if creaking and _creak == nil then
		_creak = Sfx.loop("PedalCreak", body)
	elseif not creaking then
		stopCreak()
	end
	local sled = copy.sled
	local dusting = sled ~= nil and now - state.lastMoveAt < DUST_LINGER_SECONDS
	if dusting and _dust == nil and sled then
		-- the sled's back (its front is the pivot's -Z)
		_dust = Fx.attach("CartDust", sled, CFrame.new(0, -sled.Size.Y * HALF, sled.Size.Z * HALF))
	elseif not dusting then
		stopDust()
	end
end

-- The phase of the own round for FairPlay: the Countdown to each pull's GO, Playing from it. Once
-- the result shows (FairPlay's Result, row 34), no other phase this round.
local function updatePhase(state: RoundState, pull: PullState, serverNow: number)
	if FairPlay.phase() == PHASE.Result then
		state.locked = true
	end
	if state.locked or pull.lane == 0 or pull.startsAt <= 0 then
		return
	end
	local phase = if serverNow >= pull.startsAt then PHASE.Playing else PHASE.Countdown
	if phase ~= state.phase then
		state.phase = phase
		FairPlay.setPhase(phase, pull.startsAt)
	end
end

local function setPullsHook(count: number)
	local games = _games
	if games and count ~= _pullsHook then
		_pullsHook = count
		ClientState.setHook(games, Attr.Pulls, count)
	end
end

-- Every frame: each lane's round, its copy, its feet and its frame (one BulkMoveTo), the own
-- round's dial, panel, moments and the rider's pose.
local function drawLanes(serverNow: number, dt: number)
	local state = _round
	local centre = _centre
	local camera = workspace.CurrentCamera
	local near = centre ~= nil
		and (camera.CFrame.Position - centre).Magnitude <= Fair.RenderWithinStuds
	if not ClientState.fairOpen() or not (near or state ~= nil) or not templates() then
		releaseAll()
		_pose = nil
		setPullsHook(0)
		return
	end
	table.clear(_moveParts)
	table.clear(_moveFrames)
	_pose = nil
	local count = 0
	local now = os.clock()
	local swayAngle = math.rad(Motion.SwayDegrees) * math.sin(now * TAU * TRACTOR_SWAY_HZ)
	for lane, mark in _lanes do
		local player, pull = occupant(lane)
		local copy = _copies[lane]
		local feet: number? = nil
		local stallUntil = 0
		if player and pull then
			-- a busy lane: the copy for its rider and the shown pull's load (the next one's at GO)
			local fresh = copy == nil or copy.userId ~= player.UserId
			local going = pull.startsAt > 0 and serverNow >= pull.startsAt
			local load = if fresh then math.max(pull.load, 1) else (copy :: Copy).load
			local pullAt = if fresh then pull.startsAt else (copy :: Copy).pullAt
			if going and pullAt ~= pull.startsAt then
				load, pullAt = math.max(pull.load, 1), pull.startsAt
			end
			copy = ensureCopy(lane, mark, player.UserId, load)
			if copy then
				if copy.pullAt ~= pullAt then
					copy.pullAt, copy.shown = pullAt, 0
				end
				stallUntil = pull.stallUntil
				if copy.own and state then
					state.lane = lane
					if going and copy.pullAt == pull.startsAt then
						-- 239b: carried from the server's sample, a new sample's jump easing out
						-- over Pull.NeedleEaseSeconds (the carried motion itself shows at once)
						local sample = sampleOf(pull)
						local needle, carried = carry(sample, pull, serverNow)
						local last = state.sample
						if last and last.at ~= sample.at then
							local lastNeedle, lastFeet = carry(last, pull, serverNow)
							state.offset += lastNeedle - needle
							state.feetOffset += lastFeet - carried
						end
						state.sample = sample
						local keep = 1 - follow(dt, Pull.NeedleEaseSeconds)
						state.offset *= keep
						state.feetOffset *= keep
						if sample.ft >= Pull.FullPullFt then
							state.feetOffset = 0 -- review 248 #1: a full pull's 50 ft show at once
						end
						state.needle = math.clamp(needle + state.offset, 0, MAX_SHARE)
						feet = carried + state.feetOffset
					else
						-- the countdown, or the reset: the needle rests and the feet stay, at least
						-- the server's final feet for that pull (PullFt holds them until the GO)
						state.sample, state.offset, state.feetOffset = nil, 0, 0
						state.needle += (0 - state.needle) * follow(dt, Pull.NeedleEaseSeconds)
						feet = if pull.needleAt >= copy.pullAt then pull.ft else copy.shown
					end
				elseif not copy.own then
					local smoothed = copy.shown
						+ (pull.ft - copy.shown) * follow(dt, Fair.PublishSeconds)
					feet = riderFeet(player, mark)
						or (if copy.pullAt == pull.startsAt then smoothed else copy.shown)
				else
					feet = copy.shown
				end
			end
		elseif copy then
			-- the lane freed: its copy stays while its rider still sits in the lane
			local rider = Players:GetPlayerByUserId(copy.userId)
			if rider and riderFeet(rider, mark) then
				feet = copy.shown
			else
				releaseCopy(lane)
				copy = nil
			end
		end
		if copy and feet then
			local shown = math.clamp(math.max(copy.shown, feet), 0, Pull.FullPullFt)
			if shown > copy.shown and copy.own and state then
				state.lastMoveAt = now
			end
			copy.shown = shown
			local frame = laneFrame(mark, shown)
			local sway = if serverNow < stallUntil
				then CFrame.Angles(0, swayAngle, 0)
				else CFrame.identity
			push(copy, frame, sway)
			count += 1
			if copy.own and state then
				_pose = frame * sway * _seat * CFrame.new(0, rootAboveHips(), 0)
			end
		end
		hideIdle(mark, _copies[lane] ~= nil)
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	setPullsHook(count)
end

-- FairPlay's handlers -----------------------------------------------------------------------------

-- A lane is free to start on: PullLanes publishes 0 for it (the fair open; a ghost or a round is
-- not 0).
local function laneFree(): boolean
	local folder = _lanesFolder
	if folder == nil then
		return false
	end
	for lane = 1, Pull.Lanes do
		if folder:GetAttribute(Attr.LanePrefix .. lane .. Attr.UserId) == NO_USER then
			return true
		end
	end
	return false
end

local function onBegin(_begun: Round)
	_token += 1
	local token = _token
	_round = {
		token = token,
		lane = 0,
		phase = PHASE.None,
		locked = false,
		bellAt = 0,
		fullAt = 0,
		stallUntil = 0,
		achieved = 0,
		needle = 0,
		sample = nil,
		offset = 0,
		feetOffset = 0,
		lastMoveAt = -math.huge,
	}
	table.clear(_changes)
	_heldDown = false
	setText(_feetLabel, FairRules.markText(_gameIndex, 0))
	setText(_pullLabel, "")
	setText(_goalLabel, goalLine(0))
	setVisible(_stall, false)
	task.delay(Fair.PanelInSeconds, function()
		local state = _round
		if state and state.token == token then
			setVisible(_dial, true) -- with FairPlay's pieces (handoff 243b 7)
		end
	end)
end

local function onFinish(_ended: Round)
	_round = nil
	_pose = nil
	_heldDown = false
	table.clear(_changes)
	setVisible(_dial, false)
	setVisible(_stall, false)
	stopCreak()
	stopDust()
end

-- The Hold control went down or up (the creak follows it while a pull runs).
local function onHeld(down: boolean)
	_heldDown = down
end

-- A Pedal state FairPlay sent at server time at: a change takes effect on the server at about
-- at plus half the round trip (report 239b ruling 1); a repeat changes nothing there.
local function onSent(value: number, at: number)
	if _round == nil then
		return
	end
	local held = value == PEDAL_HELD
	local last = _changes[#_changes]
	if (last and last.held == held) or (last == nil and not held) then
		return
	end
	local effect = at + _ping * HALF
	if last and effect < last.at then
		effect = last.at -- the changes stay in order, as the server keeps them
	end
	table.insert(_changes, { at = effect, held = held })
end

-- Row 34 for the round (a full round or none): the result shows; no other phase.
local function onResult(_mark: number, _newBest: boolean, _place: number)
	local state = _round
	if state then
		state.locked = true
	end
end

-- The pin: the rider on the own copy's RiderSeat while it is drawn.
local function pose(): CFrame?
	return _pose
end

-- The release: the own lane's exit, facing away from the lane (the server's backup release faces
-- +X, the lane running -X).
local function exitPoint(): CFrame?
	local state = _round
	local mark = if state then _lanes[state.lane] else nil
	local exit = if mark then mark.exit else nil
	if mark == nil or exit == nil then
		return nil
	end
	local at = exit.WorldPosition
	return CFrame.lookAt(at, at - mark.home.LookVector)
end

-- The panel's and the dial's pieces (GameGui.Panel.Pull, GameGui.Dial); a missing piece is not
-- drawn.
local function bindPanel()
	local layout: Frame? = FairPlay.layout(GAME_ID)
	if layout == nil then
		warnOnce("panel", "GameGui.Panel." .. LAYOUT .. " is missing: no pull panel")
	end
	_feetLabel = ClientState.find(layout, "FeetLabel", "TextLabel")
	_pullLabel = ClientState.find(layout, "PullLabel", "TextLabel")
	_goalLabel = ClientState.find(layout, "GoalLabel", "TextLabel")
	_panelPop = ClientState.find(FairPlay.panel(), POP_NAME, "UIScale")
	local dial: GuiObject? = ClientState.find(FairPlay.gui(), "Dial", "GuiObject")
	if dial == nil then
		warnOnce("dial", "GameGui.Dial is missing: no rev dial")
		return
	end
	_dial = dial
	_needle = ClientState.find(dial, "Needle", "GuiObject")
	local stall: GuiObject? = ClientState.find(dial, "Stall", "GuiObject")
	_stall = stall
	_tyre = ClientState.find(stall, "Tyre", "GuiObject")
	local ticks = dial:FindFirstChild("Ticks")
	for _, tick in if ticks then ticks:GetChildren() else {} do
		local value = ClientState.finite(tick:GetAttribute(VALUE_ATTRIBUTE))
		if tick:IsA("GuiObject") and value then
			table.insert(_ticks, { gui = tick, value = value })
		end
	end
	local function colorOf(name: string): Color3
		local value = dial:GetAttribute(name)
		if typeof(value) == "Color3" then
			return value
		end
		warnOnce(name, "GameGui.Dial has no " .. name .. " colour")
		return Color3.new()
	end
	_green, _red, _off = colorOf("GreenColor"), colorOf("RedColor"), colorOf("OffColor")
	_unlit = ClientState.finite(dial:GetAttribute("UnlitTransparency")) or _unlit
	dial.Visible = false
	setVisible(stall, false)
end

-- FairClient's slot -------------------------------------------------------------------------------

-- Every frame (FairClient's render steps, before FairPlay, which asks pose after it).
function TractorPull.onRender(dt: number)
	if not _initialized or not _enabled then
		return
	end
	local serverNow = ClientState.serverNow()
	drawLanes(serverNow, dt)
	local state = _round
	if state == nil then
		return
	end
	local mark = _lanes[state.lane]
	local copy = _copies[state.lane]
	local pull = ClientState.pull()
	updatePhase(state, pull, serverNow)
	if mark and copy and copy.own then
		renderDial(state, copy, pull.stallUntil, serverNow, dt)
		if pull.lane == state.lane then
			ownMoments(state, mark, copy, pull, serverNow)
		else
			stopCreak()
			stopDust()
		end
	end
end

-- Once a server second: the lanes (they may stream in), the round trip, the goal's words.
function TractorPull.onSecond(_dt: number)
	if not _initialized or not _enabled then
		return
	end
	resolveLanes()
	local ok, ping = pcall(function(): number
		return localPlayer:GetNetworkPing()
	end)
	_ping = if ok and ping == ping and ping >= 0 then ping else 0
	local state = _round
	if state and not state.locked then
		setText(_goalLabel, goalLine(state.achieved))
	end
end

-- Registers the pull with FairPlay and finds its pieces (FairClient starts it after Regatta, only
-- with FairPlay running; games is Workspace.ClientFx.Games). Dark (the pull's row not enabled), it
-- does nothing at all.
function TractorPull.init(games: Folder)
	if _initialized then
		return
	end
	_initialized = true
	_gameIndex = FairRules.gameIndex(GAME_ID)
	_enabled = FairRules.isEnabled(_gameIndex)
	if not _enabled then
		return
	end
	_games = games
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	folder.Parent = games
	_folder = folder
	FairPlay.register(GAME_ID, {
		kind = ROUND_KIND,
		control = CONTROL,
		button = "ButtonPull",
		words = { ready = "BigReady", go = "PullGo", play = "BigHold" },
		layout = LAYOUT,
		offerable = laneFree,
		canStart = laneFree,
		begin = onBegin,
		finish = onFinish,
		held = onHeld,
		sent = onSent,
		pose = pose,
		exit = exitPoint,
		result = onResult,
	})
	bindPanel()
	templates()
	resolveLanes()
end

return TractorPull
