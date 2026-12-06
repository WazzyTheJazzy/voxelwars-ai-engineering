--!strict
-- GuessStand: Guess the Weight on this client (architecture-v2-drop5 A7, Scripts Detail
-- "Client.GuessStand"; rebase 185 A7: the question names the crop, never a grower; experience
-- handoff 228b sections 2.3, 2.6, 8 and 11; report 231a's SHELL API; GuessService as reports 229b
-- and 229c left it). It decides nothing: the server owns the day's pumpkin and its weight, takes
-- or refuses every guess, and reveals it with its band.
-- - FairPlay's Local game "guess": the bubble offers Guess at the cart's GuessAnchor only while a
--   guess can be made now (GuessOpen, not paused, no guess today and none waiting: rebase 185, no
--   offer that cannot start). The mode shows GameGui.Panel.Guess: the question names the day's crop
--   (GuessCrop), the hint the player's heaviest weighed pumpkin (RibbonsHeaviest, hidden until one
--   is weighed), the steelyard's brass weight in Guess.StepLbs notches 0..Guess.MaxNotch from
--   Guess.StartNotch (drag along the beam, A/D or Left/Right, the D-pad or the left stick;
--   -10 and +10 held repeat after Guess.RepeatDelaySeconds every Guess.RepeatEverySeconds), the
--   lbs (a bump on each change, UiTap every Guess.TickEveryLbs crossed), Guess (Enter or ButtonA
--   too: A3's input map) and the how-to line.
-- - Guess sends the one literal site Remotes.Fair_Guess:FireServer(notch), the remote found
--   without waiting (while Main has not made it, no guess is offered), with Buy; the button reads
--   GuessSent, dimmed. When the server takes it (GuessDay turns to today with a GuessRevealAt), the
--   result card shows the lbs and LineGuessed (FairPlay.showResult, kind Guessed, no Again),
--   rewritten each second, and Done ends the mode. A guess the server refuses (out of reach, the
--   window shut, already made) is not taken within Fair.StartWaitSeconds: the button comes back
--   and wiggles.
-- - The reveal (Ui_Notify row 35 GuessReveal through Notify.register: a the guess's lbs, b the
--   true lbs, c the band 0..#GuessBands, d 1 when it punched today's card) plays once no moment
--   runs: its words on Notify's calm notice card (this player's alone; A7), and, when it is the
--   guess this session sent on the pumpkin on show, within Guess.FlipWithinStuds of the stake
--   its "?" folds and the true weight unfolds, counting up with WeighTick; then PennantFlap and
--   PennantBell for a pennant's band, or GoalDone for a punch.
-- - The stake: Assets.Ui.StakeGui is cloned onto Map.FestivalField.GuessStand.Stake at init,
--   Enabled for the guesser only: the "?" while the own guess on the pumpkin on show waits, the
--   true weight once it was revealed here, and nothing otherwise or while the fair is closed.
-- The true weight reaches this client only in row 35 (GuessService never publishes it), so a
-- rejoin after a reveal shows no weight on the stake. Hooks: StakeState ("", "Waiting",
-- "Revealed") on the stake's StakeGui clone.
-- Drop 5.1 (review 234b #11, #12; report 232 #2; report 239 4.3):
-- - a reveal that punches shows its words first: revealShownAt() is the os.clock() the last
--   reveal's notice showed (FairCard.setRevealClock), and FairCard holds the guess's punch (row 31
--   comes just before row 35) until then plus FairCard.GuessPunchAfterSeconds;
-- - the pennant's flag and bell ring only when the reveal of the guess this session sent raised
--   Pennant_guess above the tier it had when the guess went out (a pennant pays once, A2);
-- - GuessOpen stays true through the finale's pause (the server's window), so the offer reads
--   FairPaused beside it, as FairPlay's offers and the card's tiles do.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local ClientState = require(script.Parent.ClientState)
local FairCard = require(script.Parent.FairCard)
local FairPlay = require(script.Parent.FairPlay)
local Fx = require(script.Parent.Fx)
local Notify = require(script.Parent.Notify)
local Sfx = require(script.Parent.Sfx)

type Round = FairPlay.Round

-- The guess's one remote, found without waiting.
type GuessRemotes = { Fair_Guess: RemoteEvent }

-- Row 35, kept until no moment runs (raised: it raised the pennant this session's guess left).
type Reveal = {
	guess: number,
	actual: number,
	band: number,
	punched: boolean,
	day: number,
	raised: boolean,
}

-- The stake's fold, unfold and count (every frame while it runs).
type Flip = {
	startAt: number,
	actual: number,
	seconds: number,
	unfolded: boolean,
	shown: string,
	tickAt: number,
	reveal: Reveal,
}

-- A held step: -10 or +10 (a button, A or D, the D-pad or the stick), repeating.
type Hold = { direction: number, nextAt: number, source: string }

local Attr = Content.Attributes
local Guess = Balance.Guess
local Fair = Balance.Fair
local Motion = Balance.Motion

local GAME_ID = "guess"
local LAYOUT = "Guess" -- GameGui.Panel.Guess (FairPlay applies its Panel* layout)
local RESULT_KIND = "Guessed" -- the Result's ResultKind hook for the guess
local REMOTE_GUESS = "Fair_Guess"
local STAKE_PATH = { "FestivalField", "GuessStand", "Stake" }
local STAKE_TEMPLATE = "StakeGui" -- Assets.Ui.StakeGui; the clone keeps the name
local STATE_HOOK = "StakeState"
local STATE_NONE, STATE_WAITING, STATE_REVEALED = "", "Waiting", "Revealed"
local STEP_ACTION = "GuessStand_Step"
local GUESS_ACTION = "GuessStand_Guess" -- Enter and ButtonA guess (A3's input map)
local STICK_SOURCE = "stick"
local LBS_BUMP = 1.08 -- handoff 2.3: the lbs label's bump on each change
local WIGGLE_DEGREES = 6 -- a refused guess wiggles its button (FairPlay's refusal)
local SENT_DIM = 0.3 -- handoff 2.3: the Guess button's Face once sent
local TICK_MIN_GAP = 0.05 -- UiTap at most this often while dragging
local MIN_TRAVEL = 0.01 -- a steelyard whose TravelTo is not past TravelFrom still divides safely
local GUESS_INDEX = FairRules.gameIndex(GAME_ID)
local GUESS_PORTRAIT = Content.FairGames[GUESS_INDEX].portrait -- the notice's

local localPlayer = Players.LocalPlayer

local GuessStand = {}

local _question: TextLabel? = nil
local _hint: TextLabel? = nil
local _steelyard: GuiObject? = nil
local _weight: GuiObject? = nil
local _lbsLabel: TextLabel? = nil
local _guessButton: GuiButton? = nil
local _guessLabel: TextLabel? = nil
local _guessFace: GuiObject? = nil
local _guessFaceRest = 0
local _status: TextLabel? = nil
local _travelFrom, _travelTo = 0, 1
local _stakeGui: SurfaceGui? = nil
local _stakeQuestion: TextLabel? = nil
local _stakeReveal: TextLabel? = nil
local _questionSize = UDim2.new()
local _revealSize = UDim2.new()
local _notch = Guess.StartNotch
local _live = false -- the guess's mode is showing its panel
local _sentAt = 0 -- os.clock() the guess went out (0 = not sent)
local _sentNotch = 0
-- The last guess this session sent, its FairDay and lbs (no mode resets them): a reveal turns the
-- stake over only for that guess, so the card never shows another pumpkin's weight (review 234b).
local _sentDay = 0
local _sentLbs = -1
local _sentTier = 0 -- Drop 5.1 (234b #12): Pennant_guess when that guess went out
local _revealShownAt = 0 -- Drop 5.1 (234b #11): os.clock() the last reveal's notice showed
local _accepted = false
local _dragging = false
local _dragInput: InputObject? = nil
local _hold: Hold? = nil
local _pending: Reveal? = nil
local _flip: Flip? = nil
local _revealed: Reveal? = nil -- the last reveal shown here (the stake keeps its weight)
local _warned: { [string]: boolean } = {}

-- Small helpers -----------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn("GuessStand: " .. message)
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

local function isPress(input: InputObject): boolean
	local kind = input.UserInputType
	return kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch
end

-- The guess's remote once Main has made it, found without waiting (nil before).
local function guessRemotes(): GuessRemotes?
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote: RemoteEvent? = ClientState.find(folder, REMOTE_GUESS, "RemoteEvent")
	return if remote then { Fair_Guess = remote } else nil
end

local function shownDay(): number
	return ClientState.whole(ReplicatedStorage:GetAttribute(Attr.GuessDayShown), 0, math.huge) or 0
end

-- A guess can be made now: the fair open and not paused, the stand open, no guess today and none
-- waiting for its reveal, and the remote there (the server checks all of it again, and the reach).
-- GuessOpen is the day's window alone and stays true through the finale's pause (report 232 #2),
-- so FairPaused is read beside it: no client reads GuessOpen without the pause.
local function canGuessNow(): boolean
	local shared = ClientState.fairShared()
	if not shared.open or shared.paused or shared.day == 0 then
		return false
	end
	if ReplicatedStorage:GetAttribute(Attr.GuessOpen) ~= true then
		return false
	end
	local guess = ClientState.guess()
	return guess.day ~= shared.day and guess.revealAt <= 0 and guessRemotes() ~= nil
end

-- "Revealed at the weigh-off in 6:10" for the own waiting guess, else "".
local function waitingLine(): string
	local guess = ClientState.guess()
	if guess.revealAt <= 0 then
		return ""
	end
	local left = guess.revealAt - ClientState.serverNow()
	return ClientState.copy("LineGuessed", { time = ClientState.formatClock(left) })
end

local function lbsWords(lbs: number): string
	return ClientState.copy("GuessLbs", { lbs = lbs })
end

-- The steelyard -----------------------------------------------------------------------------------

local function renderWeight()
	local weight = _weight
	if weight then
		local share = FairRules.notchToLbs(_notch) / (Guess.MaxNotch * Guess.StepLbs)
		local x = _travelFrom + (_travelTo - _travelFrom) * share
		local at = weight.Position
		local position = UDim2.new(x, at.X.Offset, at.Y.Scale, at.Y.Offset)
		if at ~= position then
			weight.Position = position
		end
	end
	setText(_lbsLabel, lbsWords(FairRules.notchToLbs(_notch)))
end

local function canAdjust(): boolean
	return _live and _sentAt == 0
end

local function setNotch(notch: number)
	local clamped = math.clamp(math.round(notch), 0, Guess.MaxNotch)
	if clamped == _notch then
		return
	end
	local before, after = FairRules.notchToLbs(_notch), FairRules.notchToLbs(clamped)
	_notch = clamped
	renderWeight()
	Fx.bump(ClientState.find(_lbsLabel, "PopScale", "UIScale"), LBS_BUMP)
	if before // Guess.TickEveryLbs ~= after // Guess.TickEveryLbs then
		Sfx.play("UiTap", { minGap = TICK_MIN_GAP })
	end
end

local function step(direction: number)
	if canAdjust() then
		setNotch(_notch + direction)
	end
end

local function startHold(direction: number, source: string)
	if not canAdjust() then
		return
	end
	local hold = _hold
	if hold and hold.direction == direction and hold.source == source then
		return
	end
	step(direction)
	_hold =
		{ direction = direction, nextAt = os.clock() + Guess.RepeatDelaySeconds, source = source }
end

local function stopHold(source: string?)
	local hold = _hold
	if hold and (source == nil or hold.source == source) then
		_hold = nil
	end
end

-- The notch under a pointer's x on the beam (the weight's travel, snapped to Guess.StepLbs).
local function pointerNotch(x: number): number
	local yard = _steelyard
	if yard == nil or yard.AbsoluteSize.X <= 0 then
		return _notch
	end
	local share = (x - yard.AbsolutePosition.X) / yard.AbsoluteSize.X
	local travel = (share - _travelFrom) / math.max(_travelTo - _travelFrom, MIN_TRAVEL)
	return math.round(math.clamp(travel, 0, 1) * Guess.MaxNotch)
end

local function beginDrag(input: InputObject)
	if not canAdjust() or not isPress(input) then
		return
	end
	_dragging = true
	_dragInput = if input.UserInputType == Enum.UserInputType.Touch then input else nil
	setNotch(pointerNotch(input.Position.X))
end

-- A/D, Left/Right, the D-pad and the left stick (bound only while the panel shows, sunk at high
-- priority).
local function onStepAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	local key = input.KeyCode
	if key == Enum.KeyCode.Thumbstick1 then
		local x = input.Position.X
		if math.abs(x) >= Guess.StickDeadzone and state ~= Enum.UserInputState.End then
			startHold(if x > 0 then 1 else -1, STICK_SOURCE)
		else
			stopHold(STICK_SOURCE)
		end
		return Enum.ContextActionResult.Sink
	end
	local left = key == Enum.KeyCode.A or key == Enum.KeyCode.Left or key == Enum.KeyCode.DPadLeft
	local direction = if left then -1 else 1
	if state == Enum.UserInputState.Begin then
		startHold(direction, key.Name)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		stopHold(key.Name)
	end
	return Enum.ContextActionResult.Sink
end

local function bindSteps()
	ContextActionService:BindActionAtPriority(
		STEP_ACTION,
		onStepAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.A,
		Enum.KeyCode.D,
		Enum.KeyCode.Left,
		Enum.KeyCode.Right,
		Enum.KeyCode.DPadLeft,
		Enum.KeyCode.DPadRight,
		Enum.KeyCode.Thumbstick1
	)
end

-- The Guess button ----------------------------------------------------------------------------------

local function setGuessButton(sent: boolean)
	setText(_guessLabel, ClientState.copy(if sent then "GuessSent" else "ButtonGuess"))
	local face = _guessFace
	local transparency = if sent then SENT_DIM else _guessFaceRest
	if face and face.BackgroundTransparency ~= transparency then
		face.BackgroundTransparency = transparency
	end
end

local function refuse()
	local button = _guessButton
	if button then
		Fx.wiggle(button, WIGGLE_DEGREES)
	end
end

-- Guess: the notch, nothing else (the server takes the lbs from it, the reach and the day).
local function sendGuess()
	if not _live then
		return
	end
	if _sentAt > 0 or not canGuessNow() then
		refuse()
		return
	end
	local Remotes = guessRemotes()
	if Remotes == nil then
		refuse()
		return
	end
	local notch = _notch
	Remotes.Fair_Guess:FireServer(notch)
	_sentAt = os.clock()
	_sentNotch = notch
	_sentDay = ClientState.fairShared().day
	_sentLbs = FairRules.notchToLbs(notch)
	_sentTier = ClientState.pennant(GAME_ID)
	_accepted = false
	_dragging = false
	stopHold()
	Sfx.play("Buy")
	setGuessButton(true)
end

-- Enter and ButtonA guess (A3's input map), bound only while the panel shows. A pad that is on
-- one of the panel's buttons (GuiService selection) keeps ButtonA for that button.
local function onGuessAction(
	_name: string,
	state: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	if input.KeyCode == Enum.KeyCode.ButtonA and GuiService.SelectedObject ~= nil then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Begin then
		sendGuess()
	end
	return Enum.ContextActionResult.Sink
end

-- The result card once the server took the guess (its words rewritten each second).
local function showGuessed()
	FairPlay.showResult({
		kind = RESULT_KIND,
		mark = lbsWords(FairRules.notchToLbs(_sentNotch)),
		best = waitingLine(),
		again = false,
	})
end

-- The server took it (GuessDay is today and a reveal waits), or not within the start's wait.
local function checkSent()
	if not _live or _sentAt == 0 then
		return
	end
	local guess = ClientState.guess()
	local today = ClientState.fairShared().day
	if not _accepted and guess.day == today and today ~= 0 and guess.revealAt > 0 then
		_accepted = true
		setText(_status, waitingLine())
		showGuessed()
	elseif not _accepted and os.clock() - _sentAt > Fair.StartWaitSeconds then
		_sentAt = 0
		setGuessButton(false)
		refuse()
	end
end

-- The mode (FairPlay's Local game) ----------------------------------------------------------------

local function renderPanel()
	local crop = ReplicatedStorage:GetAttribute(Attr.GuessCrop)
	local cropId = if typeof(crop) == "string" then crop else ""
	setText(_question, ClientState.copy("GuessQuestion", { crop = ClientState.cropName(cropId) }))
	local heaviest = ClientState.pnum(Attr.Heaviest)
	local heaviestCrop = localPlayer:GetAttribute(Attr.HeaviestCrop)
	local hint = ""
	if heaviest > 0 and typeof(heaviestCrop) == "string" and heaviestCrop ~= "" then
		hint = ClientState.copy(
			"RibbonsHeaviest",
			{ lbs = heaviest, crop = ClientState.cropName(heaviestCrop) }
		)
	end
	setText(_hint, hint)
	setVisible(_hint, hint ~= "")
	setText(_status, if _accepted then waitingLine() else ClientState.copy("GuessHowTo"))
	renderWeight()
end

local function begin(_round: Round)
	_live = true
	_sentAt, _sentNotch, _accepted = 0, 0, false
	_dragging, _dragInput, _hold = false, nil, nil
	setGuessButton(false)
	renderPanel()
	bindSteps()
	ContextActionService:BindActionAtPriority(
		GUESS_ACTION,
		onGuessAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.Return,
		Enum.KeyCode.KeypadEnter,
		Enum.KeyCode.ButtonA
	)
end

local function finish(_round: Round)
	_live = false
	_sentAt, _accepted = 0, false
	_dragging, _dragInput, _hold = false, nil, nil
	ContextActionService:UnbindAction(STEP_ACTION)
	ContextActionService:UnbindAction(GUESS_ACTION)
end

-- The stake ---------------------------------------------------------------------------------------

local function stakePart(): BasePart?
	return ClientState.mapPart(STAKE_PATH)
end

local function stakeState(): string
	if not ClientState.fairOpen() then
		return STATE_NONE
	end
	local day = shownDay()
	local revealed = _revealed
	if day > 0 and revealed and revealed.day == day then
		return STATE_REVEALED
	end
	local guess = ClientState.guess()
	if day > 0 and guess.revealAt > 0 and guess.day == day then
		return STATE_WAITING
	end
	return STATE_NONE
end

local function renderStake()
	local gui = _stakeGui
	if gui == nil or _flip ~= nil then
		return
	end
	local state = stakeState()
	local enabled = state ~= STATE_NONE
	if gui.Enabled ~= enabled then
		gui.Enabled = enabled
	end
	ClientState.setHook(gui, STATE_HOOK, state)
	local question, reveal = _stakeQuestion, _stakeReveal
	if question then
		question.Size = _questionSize
	end
	if reveal then
		reveal.Size = _revealSize
	end
	setVisible(question, state == STATE_WAITING)
	setVisible(reveal, state == STATE_REVEALED)
	local revealed = _revealed
	if state == STATE_REVEALED and revealed then
		setText(reveal, ClientState.copy("StakeLbs", { lbs = revealed.actual }))
	end
end

-- The reveal --------------------------------------------------------------------------------------

local function revealWords(reveal: Reveal): string
	if reveal.guess == reveal.actual then
		return ClientState.copy("GuessRevealExact", { actual = reveal.actual })
	end
	local band = Content.GuessBands[reveal.band]
	local words = ClientState.copy("GuessReveal", {
		actual = reveal.actual,
		guess = reveal.guess,
		off = math.abs(reveal.guess - reveal.actual),
		band = if band then band.displayName else "",
	})
	return (string.gsub(words, "%s+$", ""))
end

-- The end of the reveal: a new pennant rings its flag and bell (234b #12: only one this guess
-- raised), a punch GoalDone.
local function revealSounds(reveal: Reveal)
	if reveal.punched then
		Sfx.play("GoalDone")
	elseif reveal.raised then
		Sfx.play("PennantFlap")
		task.delay(Fair.BellAfterFlapSeconds, Sfx.play, "PennantBell")
	end
end

local function playReveal(reveal: Reveal)
	_revealed = reveal
	local stake = stakePart()
	local gui = _stakeGui
	local near = stake ~= nil and ClientState.flatDistance(stake.Position) <= Guess.FlipWithinStuds
	local flips = gui ~= nil and near and reveal.day == shownDay()
	-- A7: the calm notice card for this player alone, queued as Notify's own notices are (one card
	-- at a time, never during a moment or over the weigh-off result card); with no flip to end on,
	-- the reveal's sounds play as the card shows (review 234b). Drop 5.1 (234b #11): the card's
	-- showing is the clock FairCard holds the guess's punch on.
	local function onShow(_portrait: GuiObject?)
		_revealShownAt = os.clock()
		if not flips then
			revealSounds(reveal)
		end
	end
	Notify.notice(revealWords(reveal), ClientState.itemImage(GUESS_PORTRAIT), onShow)
	if gui == nil or not flips then
		renderStake()
		return
	end
	gui.Enabled = true
	ClientState.setHook(gui, STATE_HOOK, STATE_REVEALED)
	local question, label = _stakeQuestion, _stakeReveal
	if question then
		question.Visible = true
		Fx.tween(question, "leave", {
			Size = UDim2.new(0, 0, _questionSize.Y.Scale, _questionSize.Y.Offset),
		})
	end
	if label then
		label.Visible = false
		label.Size = UDim2.new(0, 0, _revealSize.Y.Scale, _revealSize.Y.Offset)
	end
	local share = math.clamp(reveal.actual / Guess.MaxLbs, 0, 1)
	_flip = {
		startAt = os.clock(),
		actual = reveal.actual,
		seconds = Motion.CountMinSeconds
			+ (Motion.CountMaxSeconds - Motion.CountMinSeconds) * share,
		unfolded = false,
		shown = "",
		tickAt = 0,
		reveal = reveal,
	}
end

-- Every frame while the stake flips: the fold, then the unfold and the count with WeighTick.
local function renderFlip(now: number)
	local flip = _flip
	if flip == nil then
		return
	end
	local elapsed = now - flip.startAt
	if elapsed < Motion.LeaveSeconds then
		return
	end
	local label = _stakeReveal
	if not flip.unfolded then
		flip.unfolded = true
		setVisible(_stakeQuestion, false)
		if label then
			label.Visible = true
			Fx.tween(label, "pop", { Size = _revealSize })
		end
	end
	local share = math.clamp((elapsed - Motion.LeaveSeconds) / flip.seconds, 0, 1)
	local eased = 1 - (1 - share) * (1 - share)
	local text = ClientState.copy("StakeLbs", { lbs = math.floor(flip.actual * eased) })
	if text ~= flip.shown then
		flip.shown = text
		setText(label, text)
		if now - flip.tickAt >= Fair.ResultTickSeconds then
			flip.tickAt = now
			Sfx.play("WeighTick")
		end
	end
	if share >= 1 then
		_flip = nil
		revealSounds(flip.reveal)
		renderStake()
	end
end

-- Row 35, kept until no moment runs (Notify hands it over as it arrives). Its day is the pumpkin's
-- only when it reveals the guess this session sent (that FairDay and lbs, with GuessDay, which a
-- reveal leaves as it was); a guess from another day or server is revealed in words alone, so the
-- stake never shows another pumpkin's weight (review 234b).
local function onReveal(a: number?, b: number?, c: number?, d: number?)
	local guessLbs = ClientState.whole(a, 0, FairRules.notchToLbs(Guess.MaxNotch))
	local actual = ClientState.whole(b, 0, Guess.MaxLbs)
	if guessLbs == nil or actual == nil then
		return
	end
	local ours = _sentDay > 0 and ClientState.guess().day == _sentDay and guessLbs == _sentLbs
	local band = ClientState.whole(c, 0, #Content.GuessBands) or 0
	_pending = {
		guess = guessLbs,
		actual = actual,
		band = band,
		punched = d == 1,
		day = if ours then _sentDay else 0,
		raised = ours and FairRules.tiersFor(GUESS_INDEX, band) > _sentTier,
	}
end

-- Drop 5.1 (234b #11; report 239 4.3): os.clock() the last reveal's notice showed, 0 for none
-- (FairCard holds the guess's punch on it).
function GuessStand.revealShownAt(): number
	return _revealShownAt
end

-- Steps -------------------------------------------------------------------------------------------

-- Every frame (FairClient's render steps): the held step's repeat and the stake's flip.
function GuessStand.onRender(_dt: number)
	local now = os.clock()
	local hold = _hold
	if hold and canAdjust() and now >= hold.nextAt then
		hold.nextAt = now + Guess.RepeatEverySeconds
		step(hold.direction)
	elseif hold and not canAdjust() then
		_hold = nil
	end
	renderFlip(now)
end

-- Once per server second: the sent guess, the result card's and the how-to's words, the stake and
-- a reveal that waited for the moment lock.
function GuessStand.onSecond(_dt: number)
	checkSent()
	if _live and _accepted then
		setText(_status, waitingLine())
		local round = FairPlay.round()
		if round and round.gameId == GAME_ID then
			showGuessed()
		end
	end
	local pending = _pending
	if pending and not ClientState.busy() and _flip == nil then
		_pending = nil
		playReveal(pending)
	end
	renderStake()
end

function GuessStand.init(_games: Folder)
	local guiPanel = FairPlay.panel()
	local panel: Frame? = ClientState.find(guiPanel, LAYOUT, "Frame")
	if panel == nil then
		warnOnce("panel", "GameGui.Panel." .. LAYOUT .. " is missing; the guess stays off")
		return
	end
	_question = ClientState.find(panel, "Question", "TextLabel")
	_hint = ClientState.find(panel, "HintLabel", "TextLabel")
	local steelyard: GuiObject = ClientState.need(panel, "Steelyard", "GuiObject")
	_steelyard = steelyard
	_travelFrom = ClientState.finite(steelyard:GetAttribute("TravelFrom")) or 0
	_travelTo = ClientState.finite(steelyard:GetAttribute("TravelTo")) or 1
	local weight: GuiObject = ClientState.need(steelyard, "Weight", "GuiObject")
	_weight = weight
	_lbsLabel = ClientState.find(panel, "LbsLabel", "TextLabel")
	local guessButton: GuiButton = ClientState.need(panel, "GuessButton", "GuiButton")
	_guessButton = guessButton
	_guessLabel = ClientState.find(guessButton, "Label", "TextLabel")
	local face: GuiObject? = ClientState.find(guessButton, "Face", "GuiObject")
	_guessFace = face
	_guessFaceRest = if face then face.BackgroundTransparency else 0
	_status = ClientState.find(panel, "StatusLabel", "TextLabel")
	local minus: GuiButton? = ClientState.find(panel, "MinusButton", "GuiButton")
	local plus: GuiButton? = ClientState.find(panel, "PlusButton", "GuiButton")
	for _, pair in { { minus, -1 }, { plus, 1 } } :: { { any } } do
		local button: GuiButton? = pair[1]
		local direction: number = pair[2]
		if button then
			local source = button.Name
			button.InputBegan:Connect(function(input: InputObject)
				if isPress(input) then
					startHold(direction, source)
				end
			end)
			button.InputEnded:Connect(function(input: InputObject)
				if isPress(input) then
					stopHold(source)
				end
			end)
		end
	end
	weight.InputBegan:Connect(beginDrag)
	steelyard.InputBegan:Connect(beginDrag)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if not _dragging or not canAdjust() then
			return
		end
		local kind = input.UserInputType
		if
			kind == Enum.UserInputType.MouseMovement
			or (kind == Enum.UserInputType.Touch and input == _dragInput)
		then
			setNotch(pointerNotch(input.Position.X))
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if isPress(input) then
			_dragging = false
			_dragInput = nil
			if _hold and _hold.source ~= STICK_SOURCE then
				_hold = nil
			end
		end
	end)
	guessButton.Activated:Connect(sendGuess)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template: SurfaceGui? =
		ClientState.find(ClientState.find(assets, "Ui", "Folder"), STAKE_TEMPLATE, "SurfaceGui")
	local stake = stakePart()
	if template and stake then
		local gui = template:Clone()
		gui.Name = STAKE_TEMPLATE
		gui.Enabled = false
		_stakeQuestion = ClientState.find(gui, "Question", "TextLabel")
		_stakeReveal = ClientState.find(gui, "RevealLabel", "TextLabel")
		_questionSize = if _stakeQuestion then _stakeQuestion.Size else UDim2.new()
		_revealSize = if _stakeReveal then _stakeReveal.Size else UDim2.new()
		gui.Parent = stake
		_stakeGui = gui
	else
		warnOnce(
			"stake",
			"the stake or Assets.Ui." .. STAKE_TEMPLATE .. " is missing; no card flips"
		)
	end
	_notch = math.clamp(Guess.StartNotch, 0, Guess.MaxNotch)
	FairPlay.register(GAME_ID, {
		kind = "Local",
		button = "ButtonGuess",
		layout = LAYOUT,
		offerable = canGuessNow,
		canStart = canGuessNow,
		begin = begin,
		finish = finish,
	})
	Notify.register("GuessReveal", onReveal)
	FairCard.setRevealClock(GuessStand.revealShownAt)
	local Section = ClientState.Section
	ClientState.on(Section.Fair, checkSent)
	ClientState.on(Section.FairShared, renderStake)
	renderStake()
end

return GuessStand
