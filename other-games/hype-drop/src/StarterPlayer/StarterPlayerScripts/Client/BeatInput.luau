--!strict
-- BeatInput: every tap (architecture.md A:484-491, Data Flow A:597-604). Taps come from
-- TapGui.TapZone (MouseButton1, Touch), the ContextActionService action DropTap (Space, ButtonA,
-- ButtonR2; no touch button; high priority, sinking Space so the avatar never jumps) and, while
-- Panels calibrates, CalibratePanel.CalibratePad. G asks Panels for the Gear panel. A tap on a
-- visible, Active DropGui object (a button, an open panel) never counts as a beat.
-- Each tap's time is workspace:GetServerTimeNow(), kept strictly increasing. It is judged here at
-- once with the shared RhythmMath exactly as RhythmService will judge it (the audio offset, the
-- server's Difficulty, DevWindow "slot", rests, one score per beat slot) and published through
-- ClientState.publishPrediction for Hud; the tap sound plays now; the server's verdict is never
-- awaited. The tap then joins Rhythm_TapBatch: sent at once when the last batch left
-- Rhythm.BatchSeconds ago, else when that gap ends, at most Rhythm.MaxTapsPerBatch per batch (the
-- rest dropped). A tap with no booth, before the profile is Ready, outside the track or on a rest
-- during the tutorial (None) is not sent. While a calibration sink is set every tap goes to it
-- instead (Panels.calibrateTap).
-- The payload is a time, never an outcome: the server bounds it, scores at most one tap per beat and
-- judges it itself.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type Prediction = ClientState.Prediction

local Rhythm = Balance.Rhythm
local Judgements = ClientState.Judgements

local ACTION_TAP = "DropTap"
local ACTION_GEAR = "DropGear"
local GEAR_PANEL = "GearPanel"
local CALIBRATE_PANEL = "CalibratePanel"
local CALIBRATE_PAD = "CalibratePad"
local TAP_ZONE = "TapZone"
local MONOTONIC_STEP = 0.001 -- a tap time never repeats (the server drops t <= its last tap)
local HOOK_SENT = "TapsSent" -- TapGui test hooks for the computer-player (local attributes)
local HOOK_JUDGEMENT = "LastJudgement"
local TAP_SOUNDS: { [string]: string } = {
	[Judgements.Perfect] = "TapPerfect",
	[Judgements.Good] = "TapGood",
	[Judgements.Miss] = "TapOff",
}

local BeatInput = {}

local _tapGui: ScreenGui? = nil
local _dropGui: ScreenGui? = nil
local _queue: { number } = {}
local _lastSendAt = -math.huge
local _flushScheduled = false
local _lastTapTime = -math.huge
local _slotTrack = 0 -- the TrackStartTime of _lastSlot
local _lastSlot = -1 -- the last beat slot a tap was judged for
local _sent = 0
local _sink: ((number) -> ())? = nil
local _predictionFailed = false

local function none(t: number): Prediction
	return { judgement = Judgements.None, slot = -1, offset = 0, time = t, rest = false }
end

-- The server's judgement of a tap at time t, as far as this client can see it.
local function predict(t: number): Prediction
	local row = ClientState.trackRow()
	local bpm = ClientState.bpm()
	if row == nil or bpm <= 0 then
		return none(t)
	end
	local start = ClientState.trackStart()
	local adjusted = t - ClientState.audioOffsetSeconds()
	local slot = RhythmMath.slotOf(adjusted, start, bpm)
	if slot < 0 or slot >= ClientState.lengthBeats() then
		return none(t)
	end
	local offset = adjusted - RhythmMath.beatTime(start, bpm, slot)
	local rest = not RhythmMath.isTapBeat(row.pattern, slot)
	if rest and ClientState.tutorialStep() < Balance.Tutorial.DoneStep then
		return none(t) -- RhythmService ignores a rest tap until the first gear: no verdict, not sent
	end
	if start == _slotTrack and slot <= _lastSlot then
		return { judgement = Judgements.Extra, slot = slot, offset = offset, time = t, rest = rest }
	end
	_slotTrack = start
	_lastSlot = slot
	local judgement
	if rest then
		judgement = Judgements.Miss
	else
		local perfectWindow, goodWindow =
			RhythmMath.windowsFor(ClientState.difficulty(), bpm, ClientState.devSlot())
		judgement = RhythmMath.judge(math.abs(offset), perfectWindow, goodWindow)
	end
	return { judgement = judgement, slot = slot, offset = offset, time = t, rest = rest }
end

local function flush()
	if #_queue == 0 then
		return
	end
	local batch = _queue
	_queue = {}
	_lastSendAt = os.clock()
	ClientState.Remotes.Rhythm_TapBatch:FireServer(batch)
	_sent += #batch
	local tapGui = _tapGui
	if tapGui then
		ClientState.hookAttribute(tapGui, HOOK_SENT, _sent)
	end
end

local function scheduledFlush()
	_flushScheduled = false
	flush()
end

local function queueTap(t: number)
	if #_queue >= Rhythm.MaxTapsPerBatch then
		return -- the rest of this batch window is dropped
	end
	table.insert(_queue, t)
	local wait = _lastSendAt + Rhythm.BatchSeconds - os.clock()
	if wait <= 0 then
		flush()
	elseif not _flushScheduled then
		_flushScheduled = true
		task.delay(wait, scheduledFlush)
	end
end

local function onTap(rawTime: number)
	local t = rawTime
	if t <= _lastTapTime then
		t = _lastTapTime + MONOTONIC_STEP
	end
	_lastTapTime = t
	local sink = _sink
	if sink then
		local ok, err = pcall(sink, t)
		if not ok then
			warn("BeatInput: the calibration sink failed: " .. tostring(err))
		end
		return
	end
	-- No booth or no profile yet: the server would refuse the tap, so it is neither judged nor sent.
	local canAct = ClientState.canAct()
	local prediction = none(t)
	local predicted = true
	if canAct then
		local ok, result = pcall(predict, t)
		if ok then
			prediction = result
		else
			predicted = false
			if not _predictionFailed then
				_predictionFailed = true
				warn("BeatInput: prediction failed (the tap is still sent): " .. tostring(result))
			end
		end
	end
	local sound = TAP_SOUNDS[prediction.judgement]
	if sound then
		Sfx.play(sound)
	end
	ClientState.publishPrediction(prediction)
	local tapGui = _tapGui
	if tapGui then
		ClientState.hookAttribute(tapGui, HOOK_JUDGEMENT, prediction.judgement)
	end
	if canAct and (not predicted or prediction.judgement ~= Judgements.None) then
		queueTap(t)
	end
end

-- True when (x, y) lands on a visible object inside every clipping ancestor up to its ScreenGui.
local function hitTest(object: GuiObject, x: number, y: number): boolean
	local current: Instance? = object
	while current and current:IsA("GuiObject") do
		if not current.Visible then
			return false
		end
		if current == object or current.ClipsDescendants then
			local position = current.AbsolutePosition
			local size = current.AbsoluteSize
			if
				x < position.X
				or y < position.Y
				or x > position.X + size.X
				or y > position.Y + size.Y
			then
				return false
			end
		end
		current = current.Parent
	end
	return current ~= nil and current:IsA("ScreenGui") and current.Enabled
end

-- DropGui objects that can take a tap: every GuiButton (Active or not: Hud and Panels switch a
-- button's Active at run time) and every non-button GuiObject that is Active when it arrives (the
-- six panels). Kept as DropGui's descendants come and go (RowTemplate clones, toasts, icon
-- previews), so a tap tests these few dozen objects instead of DropGui's whole tree.
local _blockers: { [GuiObject]: boolean } = {}

local function trackBlocker(object: Instance)
	if object:IsA("GuiButton") or (object:IsA("GuiObject") and object.Active) then
		_blockers[object :: GuiObject] = true
	end
end

local function untrackBlocker(object: Instance)
	if object:IsA("GuiObject") then
		_blockers[object] = nil
	end
end

-- A tap at (x, y) lands on a visible, Active DropGui object (a button or an open panel).
local function onDropGui(x: number, y: number): boolean
	local dropGui = _dropGui
	if dropGui == nil or not dropGui.Enabled then
		return false
	end
	for object in _blockers do
		if object.Active and hitTest(object, x, y) then
			return true
		end
	end
	return false
end

local function onPointer(input: InputObject)
	local kind = input.UserInputType
	if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
		return
	end
	local t = workspace:GetServerTimeNow()
	if onDropGui(input.Position.X, input.Position.Y) then
		return
	end
	onTap(t)
end

local function onTapAction(
	_name: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if GuiService.SelectedObject ~= nil then
		return Enum.ContextActionResult.Pass -- gamepad UI navigation keeps ButtonA
	end
	if state == Enum.UserInputState.Begin then
		onTap(workspace:GetServerTimeNow())
	end
	return Enum.ContextActionResult.Sink
end

local function onGearAction(
	_name: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		ClientState.requestPanel(GEAR_PANEL)
	end
	return Enum.ContextActionResult.Sink
end

-- Panels: while sink is set, every tap goes to sink(t) (t = the tap's server time) instead of the
-- batch: the calibration flow (A:578-582). Pass nil to end it.
function BeatInput.setCalibrationSink(sink: ((number) -> ())?)
	_sink = sink
end

function BeatInput.calibrating(): boolean
	return _sink ~= nil
end

-- Taps sent to the server this session.
function BeatInput.tapsSent(): number
	return _sent
end

function BeatInput.init(context: ClientState.Context)
	_tapGui = context.tapGui
	_dropGui = context.dropGui
	local dropGui = context.dropGui
	if dropGui then
		for _, descendant in dropGui:GetDescendants() do
			trackBlocker(descendant)
		end
		dropGui.DescendantAdded:Connect(trackBlocker)
		dropGui.DescendantRemoving:Connect(untrackBlocker)
	end
	local tapZone = ClientState.find(context.tapGui, TAP_ZONE, "GuiButton")
	if tapZone then
		tapZone.InputBegan:Connect(onPointer)
	else
		warn("BeatInput: TapGui.TapZone is missing; Space and the gamepad still tap")
	end
	local calibratePanel = ClientState.find(context.dropGui, CALIBRATE_PANEL, "GuiObject")
	local pad = ClientState.find(calibratePanel, CALIBRATE_PAD, "GuiButton")
	if pad then
		pad.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if
				_sink
				and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch)
			then
				onTap(workspace:GetServerTimeNow())
			end
		end)
	end
	ContextActionService:BindActionAtPriority(
		ACTION_TAP,
		onTapAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.Space,
		Enum.KeyCode.ButtonA,
		Enum.KeyCode.ButtonR2
	)
	ContextActionService:BindActionAtPriority(
		ACTION_GEAR,
		onGearAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.G
	)
end

return BeatInput
