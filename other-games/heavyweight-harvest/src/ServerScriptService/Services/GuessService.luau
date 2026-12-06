--!strict
-- GuessService: Guess the Weight on the server (architecture-v2-drop5 A7, Scripts Detail
-- "GuessService", Data Flow; rebase 185 A7: the day's crop and no grower; report 226's INTERFACE
-- CONTRACT). It owns this server's mystery pumpkin of the day, the Fair_Guess handler, the
-- reveals and the guess attributes.
--
-- The pumpkin. Once per UTC day of the season clock (FairCardService.today()), while the fair is
-- open, this server draws its mystery pumpkin: the crop is FairRules.guessCropFor(day), the same
-- everywhere; the weight is a server-random whole step of Guess.StepLbs in Guess.MinLbs..MaxLbs,
-- never derived from the day, fixed before guessing opens. It stands as
-- Workspace.Runtime.Guess.Mystery on the cart's PumpkinMark, facing the GuessAnchor:
-- ServerStorage.Templates.Pumpkin without its weight tag and stem rosette (5 parts), plain in the
-- crop's palette, at PumpkinLook's diameter for the weight (size shows weight) times 1 + u, with u
-- server-random within Guess.SizeJitterShare, so its replicated size and scale never give the
-- weight back exactly (the blueprint's Risk Areas: about 3 %).
--
-- The true weight never reaches a client before its guesser's reveal: no attribute, model
-- property or remote argument carries it, and neither does the guess's lbs, which beside the
-- public lbs off (FairCardService's Best_guess and the sign's TodayLabel) would give it back. A
-- guess stores it in the profile (fair.guess.trueLbs), so a restart or a server hop judges the
-- guess against the pumpkin it was made on; the guesser alone gets it, in Ui_Notify GuessReveal.
--
-- Fair_Guess(notch), failing silently in v1's order: RateLimiter "Fair_Guess"; a whole notch
-- 0..Guess.MaxNotch; PatchIndex > 0; PlayerData.canWrite; FairCardService.isOpen(); not
-- isPaused(); guessing open (the day's pumpkin stands and the reveal a guess would wait for falls
-- before the next 00:00 UTC of the season clock); no guess today and none waiting for its reveal;
-- the HumanoidRootPart within the Content.FairGames guess row's reachStuds of the GuessAnchor.
-- Then ONE PlayerData.update: fair.guess = { day, lbs = FairRules.notchToLbs(notch), trueLbs,
-- revealAt }, where revealAt = FairRules.revealAt(os.time(), ContestEndsAt, the round's length
-- from ContestService's published ContestStartsAt and ContestEndsAt), on os.time()'s clock like
-- ContestService's rounds. Then GuessDay and GuessRevealAt, and analytics GuessMade.
--
-- The reveal. Every Fair.PassSeconds, and at a join (onJoin), a present player's guess whose
-- revealAt has passed is revealed: FairCardService.recordResult(player, "guess", { tier = the
-- band (FairRules.bandFor, 0..4), best = the lbs off, extra = revealAt 0 }), one update, then
-- GuessRevealAt 0 and Ui_Notify GuessReveal to the guesser alone (a guess lbs, b true lbs, c
-- band, d 1 when the reveal punched today's card: the Outcome's punched). A reveal that was not
-- recorded (the Outcome's recorded false) is tried again on the next pass. A guess revealed on a
-- later day than its own (its guesser was away at its reveal) pays its pennants and best with no
-- punch: FairCardService's step 2 reads fair.guess.day, which the extra leaves as it is.
--
-- Attributes (this module is their one writer, each written on change, none while the fair is
-- closed): ReplicatedStorage GuessCrop (a Crops id), GuessOpen (false during the finale's pause,
-- Drop 5.1) and GuessDayShown (the day of the pumpkin on show); each player's GuessDay and
-- GuessRevealAt only. The guess's lbs, the true weight and the band are never attributes (229c #6
-- dropped their names), because a Player's attributes replicate to every client.
--
-- The live switch (rebase 185): every path refuses unless FairCardService.isOpen(); while the
-- fair is closed no pumpkin stands and nothing is written. Studio only: dev("Guess", lbs) sets
-- this day's weight (a whole step in MinLbs..MaxLbs) and rebuilds the pumpkin; dev("Guess")
-- answers the stand's state as JSON.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local Analytics = require(script.Parent.Analytics)
local FairCardService = require(script.Parent.FairCardService)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)
local RateLimiter = require(script.Parent.RateLimiter)

type Profile = PlayerData.Profile
type FairGuess = PlayerSchema.FairGuess

-- This server's mystery pumpkin of one day.
type Draw = { day: number, cropId: string, lbs: number, scale: number }

-- A present player's guess as far as the reveal pass needs it.
type GuessState = { revealAt: number } -- the reveal it waits for; NO_REVEAL for none

local Attr = Content.Attributes
local Guess = Balance.Guess

local GAME_ID = "guess"
local REMOTE_GUESS = "Fair_Guess"
local REMOTE_NOTIFY = "Ui_Notify"
local MESSAGE_REVEAL = "GuessReveal"
local NO_DAY = 0
local NO_REVEAL = 0
local NO_LBS = 0
local NOT_PUNCHED = 0
local PUNCHED = 1
local MIN_FACING_STUDS = 0.01 -- the pumpkin faces the anchor unless they stand on one point
local DEV_GUESS = "Guess"
local NAME = table.freeze({
	Remotes = "Remotes",
	Map = "Map",
	FestivalField = "FestivalField",
	GuessStand = "GuessStand",
	PumpkinMark = "PumpkinMark",
	GuessAnchor = "GuessAnchor",
	Templates = "Templates",
	Pumpkin = "Pumpkin",
	Body = "Body",
	WeightTag = "WeightTag",
	Rosette = "Rosette",
	Runtime = "Runtime",
	GuessFolder = "Guess",
	Mystery = "Mystery",
	HumanoidRootPart = "HumanoidRootPart",
})

local GuessService = {}

local _initialized = false
local _ready = false
local _notifyRemote: RemoteEvent? = nil
local _template: Model? = nil
local _mark: Instance? = nil -- the cart's PumpkinMark
local _anchor: Instance? = nil -- the cart's GuessAnchor (tag GameStart, GameId "guess")
local _random = Random.new()
local _draw: Draw? = nil
local _model: Model? = nil
local _shown = false -- whether ReplicatedStorage carries the open stand's attributes
local _states: { [Player]: GuessState } = {}
local _accumulator = 0
local _passing = false
local _warned: { [string]: boolean } = {}

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("GuessService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function wholeInRange(value: unknown, low: number, high: number): number?
	if typeof(value) ~= "number" then
		return nil
	end
	local number = value :: number
	if number ~= number or number % 1 ~= 0 or number < low or number > high then
		return nil
	end
	return number
end

local function patchIndexOf(player: Player): number
	local value = player:GetAttribute(Attr.PatchIndex)
	if typeof(value) == "number" and value >= 1 and value % 1 == 0 then
		return value
	end
	return 0
end

-- An Attachment's or a part's world position; nil for anything else.
local function markPosition(mark: Instance): Vector3?
	if mark:IsA("Attachment") then
		return mark.WorldPosition
	elseif mark:IsA("BasePart") then
		return mark.Position
	end
	return nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild(NAME.HumanoidRootPart) else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function notify(player: Player, messageId: string, a: number, b: number, c: number, d: number)
	local remote = _notifyRemote
	local index = Content.MessageIndex[messageId]
	if remote == nil or index == nil or player.Parent ~= Players then
		return
	end
	remote:FireClient(player, index, a, b, c, d)
end

local function childFolder(parent: Instance, name: string): Instance
	local found = parent:FindFirstChild(name)
	if found then
		return found
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function isOpen(): boolean
	return _ready and FairCardService.isOpen()
end

-- The pumpkin -------------------------------------------------------------------------------------

-- Day's draw: the day's crop and a server-random weight (lbs given: dev), with the shown scale.
local function drawFor(day: number, lbs: number?): Draw?
	local cropId = FairRules.guessCropFor(day)
	if cropId == nil then
		return nil
	end
	local steps = (Guess.MaxLbs - Guess.MinLbs) // Guess.StepLbs
	local weight = lbs or Guess.MinLbs + Guess.StepLbs * _random:NextInteger(0, steps)
	local jitter = _random:NextNumber(-Guess.SizeJitterShare, Guess.SizeJitterShare)
	return {
		day = day,
		cropId = cropId,
		lbs = weight,
		scale = PumpkinLook.scaleFor(weight) * (1 + jitter),
	}
end

local function removeMystery()
	local model = _model
	_model = nil
	if model then
		model:Destroy()
	end
end

-- Workspace.Runtime.Guess.Mystery for draw, on the PumpkinMark, its face toward the GuessAnchor.
-- The Guess folder is made here, with the first pumpkin, when Main has not made it.
local function buildMystery(draw: Draw)
	removeMystery()
	local template, mark, anchor = _template, _mark, _anchor
	local crop = Content.CropById[draw.cropId]
	local base = if mark then markPosition(mark) else nil
	local toward = if anchor then markPosition(anchor) else nil
	if template == nil or crop == nil or base == nil or toward == nil then
		return
	end
	local folder = childFolder(childFolder(workspace, NAME.Runtime), NAME.GuessFolder)
	local model = template:Clone()
	model.Name = NAME.Mystery
	local body = model:FindFirstChild(NAME.Body)
	local tag = if body then body:FindFirstChild(NAME.WeightTag) else nil
	if tag then
		tag:Destroy()
	end
	local rosette = model:FindFirstChild(NAME.Rosette)
	if rosette then
		rosette:Destroy()
	end
	PumpkinLook.apply(model, crop, nil)
	model:ScaleTo(draw.scale)
	local facing = Vector3.new(toward.X, base.Y, toward.Z)
	model:PivotTo(
		if (facing - base).Magnitude >= MIN_FACING_STUDS
			then CFrame.lookAt(base, facing)
			else CFrame.new(base)
	)
	model.Parent = folder
	_model = model
end

-- The reveal a guess made at now waits for: the first weigh-off round's end MinRevealSeconds or
-- more later (os.time()'s clock); NO_REVEAL while ContestService publishes no round.
local function revealAtFor(now: number): number
	local endsAt = ReplicatedStorage:GetAttribute(Attr.ContestEndsAt)
	local startsAt = ReplicatedStorage:GetAttribute(Attr.ContestStartsAt)
	if typeof(endsAt) ~= "number" then
		return NO_REVEAL
	end
	local roundSeconds = Balance.Contest.RoundSeconds
	if typeof(startsAt) == "number" and endsAt > startsAt then
		roundSeconds = endsAt - startsAt -- this server's round (DevContestRoundSeconds in Studio)
	end
	return FairRules.revealAt(now, endsAt, roundSeconds)
end

-- Whether a guess made now is open on day today, with the reveal it would wait for: the day's
-- pumpkin stands and that reveal falls before the next 00:00 UTC of the season clock.
local function guessWindow(today: number): (boolean, number)
	local draw = _draw
	if _model == nil or draw == nil or draw.day ~= today then
		return false, NO_REVEAL
	end
	local now = os.time()
	local revealAt = revealAtFor(now)
	if revealAt == NO_REVEAL then
		return false, NO_REVEAL
	end
	local seasonRevealAt = revealAt + (FairCardService.now() - now)
	return seasonRevealAt < FairRules.dayStartsAt(today + 1), revealAt
end

-- GuessOpen: the guess window holds and the finale's pause is not on (232 #2, Drop 5.1's polish:
-- Fair_Guess refuses during the pause, so the stand reads shut then).
local function showStand(open: boolean)
	_shown = true
	local draw = _draw
	local standing = _model ~= nil and draw ~= nil
	setAttr(ReplicatedStorage, Attr.GuessCrop, if draw and standing then draw.cropId else "")
	setAttr(ReplicatedStorage, Attr.GuessDayShown, if draw and standing then draw.day else NO_DAY)
	setAttr(ReplicatedStorage, Attr.GuessOpen, open and not FairCardService.isPaused())
end

-- The closed fair: no pumpkin and none of the stand's or the players' guess attributes. The
-- players' states go too, so a reopening reads each profile afresh and publishes it again.
local function hideStand()
	removeMystery()
	if not _shown then
		return
	end
	_shown = false
	setAttr(ReplicatedStorage, Attr.GuessCrop, nil)
	setAttr(ReplicatedStorage, Attr.GuessDayShown, nil)
	setAttr(ReplicatedStorage, Attr.GuessOpen, nil)
	for player in _states do
		setAttr(player, Attr.GuessDay, nil)
		setAttr(player, Attr.GuessRevealAt, nil)
	end
	table.clear(_states)
end

-- Players -----------------------------------------------------------------------------------------

-- A player's guess attributes: its day and the reveal it waits for, nothing more. A Player's
-- attributes replicate to every client, so the guess's lbs, the true weight and the band go to the
-- guesser alone, in Ui_Notify GuessReveal (row 35): the lbs beside the public lbs off (Best_guess,
-- the sign's TodayLabel) would give the day's weight back to everyone.
local function publishGuess(player: Player, guess: FairGuess)
	setAttr(player, Attr.GuessDay, guess.day)
	setAttr(player, Attr.GuessRevealAt, guess.revealAt)
end

-- A present, writable player's state, read once from the profile (and published then).
local function stateOf(player: Player): GuessState?
	local known = _states[player]
	if known then
		return known
	end
	if player.Parent ~= Players or not PlayerData.canWrite(player) then
		return nil
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return nil
	end
	local state: GuessState = { revealAt = profile.fair.guess.revealAt }
	_states[player] = state
	publishGuess(player, profile.fair.guess)
	return state
end

-- Reveals the player's guess once its revealAt has passed: one recordResult, then the notice.
local function revealDue(player: Player)
	local state = stateOf(player)
	if state == nil or not isOpen() or not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return
	end
	local guess = profile.fair.guess
	if guess.day == NO_DAY or guess.revealAt == NO_REVEAL then
		state.revealAt = NO_REVEAL
		return
	elseif os.time() < guess.revealAt then
		state.revealAt = guess.revealAt
		return
	end
	local band = FairRules.bandFor(guess.lbs, guess.trueLbs)
	local day, revealAt = guess.day, guess.revealAt
	local ok, outcome = pcall(FairCardService.recordResult, player, GAME_ID, {
		tier = band,
		best = math.abs(guess.lbs - guess.trueLbs),
		extra = function(draft: Profile)
			local block = draft.fair.guess
			if block.day == day and block.revealAt == revealAt then
				block.revealAt = NO_REVEAL
			end
		end,
	})
	if not ok then
		warnOnce("recordResult", "FairCardService.recordResult failed: " .. tostring(outcome))
		return
	elseif not outcome.recorded then
		return -- nothing written: the next pass tries again
	end
	state.revealAt = NO_REVEAL
	publishGuess(
		player,
		{ day = day, lbs = guess.lbs, trueLbs = guess.trueLbs, revealAt = NO_REVEAL }
	)
	notify(
		player,
		MESSAGE_REVEAL,
		guess.lbs,
		guess.trueLbs,
		band,
		if outcome.punched then PUNCHED else NOT_PUNCHED
	)
end

local function withinReach(player: Player): boolean
	local anchor = _anchor
	local row = Content.FairGames[FairRules.gameIndex(GAME_ID)]
	local root = rootOf(player)
	local at = if anchor then markPosition(anchor) else nil
	return row ~= nil
		and root ~= nil
		and at ~= nil
		and (root.Position - at).Magnitude <= row.reachStuds
end

-- Fair_Guess: the client sends a notch on the steelyard, nothing else.
local function onGuess(player: Player, notch: unknown)
	if not RateLimiter.allow(player, REMOTE_GUESS) then
		return
	end
	local wholeNotch = wholeInRange(notch, 0, Guess.MaxNotch)
	if wholeNotch == nil or patchIndexOf(player) == 0 or not PlayerData.canWrite(player) then
		return
	end
	if not isOpen() or FairCardService.isPaused() then
		return
	end
	local today = FairCardService.today()
	local open, revealAt = guessWindow(today)
	local draw = _draw
	if not open or draw == nil then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return
	end
	local kept = profile.fair.guess
	if kept.day == today or kept.revealAt ~= NO_REVEAL or not withinReach(player) then
		return
	end
	local lbs = FairRules.notchToLbs(wholeNotch)
	local trueLbs = draw.lbs
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		local block = draft.fair.guess
		if block.day == today or block.revealAt ~= NO_REVEAL then
			return
		end
		block.day = today
		block.lbs = lbs
		block.trueLbs = trueLbs
		block.revealAt = revealAt
		applied = true
	end)
	if not ok or not applied then
		return
	end
	local after = PlayerData.get(player)
	if after then
		_states[player] = { revealAt = after.fair.guess.revealAt }
		publishGuess(player, after.fair.guess)
	end
	Analytics.custom(player, Analytics.Custom.GuessMade)
end

-- The pass ----------------------------------------------------------------------------------------

local function pass()
	if not isOpen() then
		hideStand()
		return
	end
	local today = FairCardService.today()
	local draw = _draw
	if draw == nil or draw.day ~= today then
		removeMystery()
		draw = drawFor(today, nil)
		_draw = draw
	end
	local model = _model
	if draw and (model == nil or model.Parent == nil) then
		buildMystery(draw)
	end
	showStand((guessWindow(today)))
	local now = os.time()
	for _, player in Players:GetPlayers() do
		local state = stateOf(player)
		if state and state.revealAt ~= NO_REVEAL and now >= state.revealAt then
			revealDue(player)
		end
	end
	for player in _states do
		if player.Parent ~= Players then
			_states[player] = nil
		end
	end
end

local function onHeartbeat(dt: number)
	if not _ready then
		return
	end
	_accumulator += dt
	if _accumulator < Balance.Fair.PassSeconds then
		return
	end
	_accumulator %= Balance.Fair.PassSeconds
	if _passing then
		return -- a pass that yielded in another service is still running: never two at once
	end
	_passing = true
	local ok, err = pcall(pass)
	_passing = false
	if not ok then
		warnOnce("pass", "the pass failed: " .. tostring(err))
	end
end

-- Joins and leaves ----------------------------------------------------------------------------

-- After the profile loads: the guess attributes, and a reveal that came due while away.
function GuessService.onJoin(player: Player)
	_states[player] = nil
	if not isOpen() then
		return
	end
	local state = stateOf(player)
	if state and state.revealAt ~= NO_REVEAL then
		revealDue(player)
	end
end

function GuessService.clear(player: Player)
	_states[player] = nil
end

-- Studio ------------------------------------------------------------------------------------------

-- Studio only; only Main's DevHooks reaches it. Guess <lbs>: this day's weight (a whole step in
-- MinLbs..MaxLbs), the pumpkin rebuilt; Guess alone: the stand's state as JSON.
function GuessService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("GuessService.dev is Studio only")
	end
	if op ~= DEV_GUESS then
		return "unknown op"
	end
	if first == nil then
		local draw = _draw
		return HttpService:JSONEncode({
			ready = _ready,
			open = isOpen(),
			day = if draw then draw.day else NO_DAY,
			cropId = if draw then draw.cropId else "",
			lbs = if draw then draw.lbs else NO_LBS,
			scale = if draw then draw.scale else 0,
			standing = _model ~= nil,
			guessOpen = ReplicatedStorage:GetAttribute(Attr.GuessOpen),
		})
	end
	local lbs = wholeInRange(first, Guess.MinLbs, Guess.MaxLbs)
	if lbs == nil or lbs % Guess.StepLbs ~= 0 then
		return "bad arguments"
	elseif not isOpen() then
		return "closed"
	end
	local today = FairCardService.today()
	local draw = drawFor(today, lbs)
	if draw == nil then
		return "no crop today"
	end
	_draw = draw
	buildMystery(draw)
	showStand((guessWindow(today)))
	return string.format("guess %d lbs %s day %d", lbs, draw.cropId, today)
end

-- Init --------------------------------------------------------------------------------------------

-- The keys this module reads, against their rules; empty when they hold.
local function configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	local passSeconds = Balance.Fair.PassSeconds
	local jitter = Guess.SizeJitterShare
	check(type(passSeconds) == "number" and passSeconds > 0, "Fair.PassSeconds must be above 0")
	check(
		type(jitter) == "number" and jitter > 0 and jitter < 1,
		"Guess.SizeJitterShare must lie in (0, 1)"
	)
	check(
		Guess.StepLbs > 0 and Guess.MinLbs % Guess.StepLbs == 0 and Guess.MaxLbs > Guess.MinLbs,
		"Guess.MinLbs, MaxLbs and StepLbs"
	)
	check(
		FairRules.isEnabled(FairRules.gameIndex(GAME_ID)),
		"the guess's FairGames row is not enabled"
	)
	return problems
end

-- Resolves the remotes, the template and the stand's marks, binds Fair_Guess and starts the
-- pass. A missing piece or a bad key keeps the stand shut (one warning); init never throws.
function GuessService.init()
	if _initialized then
		return
	end
	_initialized = true
	local problems = configProblems()
	local remotes = ReplicatedStorage:FindFirstChild(NAME.Remotes)
	local guessRemote = if remotes then remotes:FindFirstChild(REMOTE_GUESS) else nil
	local notifyRemote = if remotes then remotes:FindFirstChild(REMOTE_NOTIFY) else nil
	if notifyRemote and notifyRemote:IsA("RemoteEvent") then
		_notifyRemote = notifyRemote
	else
		table.insert(problems, "ReplicatedStorage.Remotes.Ui_Notify is missing")
	end
	local templates = ServerStorage:FindFirstChild(NAME.Templates)
	local template = if templates then templates:FindFirstChild(NAME.Pumpkin) else nil
	if template and template:IsA("Model") then
		_template = template
	else
		table.insert(problems, "ServerStorage.Templates.Pumpkin is missing")
	end
	local map = workspace:FindFirstChild(NAME.Map)
	local field = if map then map:FindFirstChild(NAME.FestivalField) else nil
	local stand = if field then field:FindFirstChild(NAME.GuessStand) else nil
	local mark = if stand then stand:FindFirstChild(NAME.PumpkinMark, true) else nil
	local anchor = if stand then stand:FindFirstChild(NAME.GuessAnchor, true) else nil
	if mark == nil or markPosition(mark) == nil or anchor == nil or markPosition(anchor) == nil then
		table.insert(problems, "the GuessStand's PumpkinMark or GuessAnchor is missing")
	end
	_mark = mark
	_anchor = anchor
	if guessRemote and guessRemote:IsA("RemoteEvent") then
		local Remotes = { Fair_Guess = guessRemote } -- by name, so remote-audit pairs it with its caller
		Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)
	else
		table.insert(problems, "ReplicatedStorage.Remotes.Fair_Guess is missing")
	end
	_ready = #problems == 0
	if not _ready then
		warnOnce("init", "the stand stays shut: " .. table.concat(problems, "; "))
	end
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(GuessService)
